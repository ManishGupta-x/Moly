#!/usr/bin/env bash
# Creates Moly's AWS resources in Mumbai. THIS COSTS ABOUT US$12 A MONTH from the moment it runs.
# Run it in AWS CloudShell, which is already signed in. After an error it can run again: it skips what is there.
#   SSH_FROM=203.0.113.7/32 SSH_PUBLIC_KEY="ssh-rsa …" bash provision.sh
set -euo pipefail
: "${SSH_FROM:?your own IP address followed by /32}" "${SSH_PUBLIC_KEY:?}"
export AWS_DEFAULT_REGION=ap-south-1 AWS_PAGER=""
account=$(aws sts get-caller-identity --query Account --output text)
bucket=moly-backups-$account
[[ $SSH_FROM == */32 ]] || { echo "SSH_FROM must be a single address ending in /32"; exit 1; }

# The smallest plan with 2 GB and a public IPv4 address. Stops if AWS has changed the price.
read -r bundle price < <(aws lightsail get-bundles --output text --query \
	"bundles[?ramSizeInGb==\`2.0\` && publicIpv4AddressCount==\`1\` && contains(supportedPlatforms, 'LINUX_UNIX')] | sort_by(@, &price)[0].[bundleId, price]")
[[ ${price%.0} == 12 ]] || { echo "Expected US\$12 a month, AWS says US\$$price for $bundle. Nothing was created."; exit 1; }
[[ $SSH_PUBLIC_KEY == "ssh-rsa "* ]] || { echo "SSH_PUBLIC_KEY must begin with ssh-rsa, Lightsail takes no other kind. Nothing was created."; exit 1; }

read -rp "Your email address, for alerts: " email
[[ $email == ?*@?*.?* ]] || { echo "That is not an email address. Nothing was created."; exit 1; }
cat <<LIST

This creates in Mumbai, in your AWS account:
  - a server ($bundle) with a fixed address                   US\$$price a month, from now on
  - a private storage folder for encrypted backups, 7 days     a few cents a month
  - the user "moly-server", which may only upload backups
  - two cost alerts and one server alarm, sent to $email
LIST
read -rp "Type yes to create all of this: " answer
[[ $answer == yes ]] || { echo "Nothing was created."; exit 1; }

have() { aws "$@" > /dev/null 2>&1; }
# Lightsail wants every name to be different, even between a key, a server and an address.
have lightsail get-key-pair --key-pair-name moly ||
	aws lightsail import-key-pair --key-pair-name moly --public-key-base64 "$SSH_PUBLIC_KEY" > /dev/null

echo "1/6 cost alerts" # first, so that they watch everything after them
budget() { # name, limit, unit, period, thresholds as TYPE:PERCENT
	local alerts="" name=$1 limit=$2 unit=$3 period=$4 alert
	shift 4
	if have budgets describe-budget --region us-east-1 --account-id "$account" --budget-name "$name"; then return; fi
	for alert in "$@"; do
		alerts+="{\"Notification\":{\"NotificationType\":\"${alert%:*}\",\"ComparisonOperator\":\"GREATER_THAN\",\"Threshold\":${alert#*:},\"ThresholdType\":\"PERCENTAGE\"},\"Subscribers\":[{\"SubscriptionType\":\"EMAIL\",\"Address\":\"$email\"}]},"
	done
	# Without IncludeCredit=false the credits hide every cost and no alert is ever sent.
	aws budgets create-budget --region us-east-1 --account-id "$account" \
		--budget "{\"BudgetName\":\"$name\",\"BudgetType\":\"COST\",\"TimeUnit\":\"$unit\",\"BudgetLimit\":{\"Amount\":\"$limit\",\"Unit\":\"USD\"},\"CostTypes\":{\"IncludeCredit\":false,\"IncludeRefund\":false}$period}" \
		--notifications-with-subscribers "[${alerts%,}]"
}
today=$(date -u +%Y-%m-%dT00:00:00Z)
budget moly-monthly 15 MONTHLY "" ACTUAL:90 FORECASTED:100
budget moly-credits 100 CUSTOM ",\"TimePeriod\":{\"Start\":\"$today\",\"End\":\"2027-12-29T00:00:00Z\"}" ACTUAL:50 ACTUAL:75 ACTUAL:90

echo "2/6 server"
have lightsail get-instance --instance-name moly-api ||
	aws lightsail create-instances --instance-names moly-api --availability-zone ap-south-1a --blueprint-id ubuntu_24_04 \
	--bundle-id "$bundle" --ip-address-type ipv4 --key-pair-name moly > /dev/null
until [[ $(aws lightsail get-instance-state --instance-name moly-api --query state.name --output text) == running ]]; do sleep 5; done

echo "3/6 fixed address"
have lightsail get-static-ip --static-ip-name moly-ip || aws lightsail allocate-static-ip --static-ip-name moly-ip > /dev/null
[[ $(aws lightsail get-static-ip --static-ip-name moly-ip --query staticIp.isAttached --output text) == True ]] ||
	aws lightsail attach-static-ip --static-ip-name moly-ip --instance-name moly-api > /dev/null

echo "4/6 firewall" # replaces the default rules, which allow SSH from everywhere
aws lightsail put-instance-public-ports --instance-name moly-api --port-infos "[
	{\"fromPort\":80,\"toPort\":80,\"protocol\":\"tcp\",\"cidrs\":[\"0.0.0.0/0\"]},
	{\"fromPort\":443,\"toPort\":443,\"protocol\":\"tcp\",\"cidrs\":[\"0.0.0.0/0\"]},
	{\"fromPort\":22,\"toPort\":22,\"protocol\":\"tcp\",\"cidrs\":[\"$SSH_FROM\"],\"cidrListAliases\":[\"lightsail-connect\"]}]" > /dev/null

echo "5/6 backup storage" # versions keep an upload-only key from destroying older backups
have s3api head-bucket --bucket "$bucket" ||
	aws s3api create-bucket --bucket "$bucket" --create-bucket-configuration LocationConstraint=ap-south-1 > /dev/null
aws s3api put-public-access-block --bucket "$bucket" --public-access-block-configuration \
	BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-versioning --bucket "$bucket" --versioning-configuration Status=Enabled
aws s3api put-bucket-lifecycle-configuration --bucket "$bucket" --lifecycle-configuration '{"Rules":[{"ID":"seven-days",
	"Status":"Enabled","Filter":{"Prefix":""},"Expiration":{"Days":7},"NoncurrentVersionExpiration":{"NoncurrentDays":7},
	"AbortIncompleteMultipartUpload":{"DaysAfterInitiation":1}}]}' > /dev/null
have iam get-user --user-name moly-server || aws iam create-user --user-name moly-server > /dev/null
aws iam put-user-policy --user-name moly-server --policy-name backups --policy-document "{\"Version\":\"2012-10-17\",
	\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:PutObject\",\"Resource\":\"arn:aws:s3:::$bucket/db/*\"}]}"

echo "6/6 server alarm"
[[ $(aws lightsail get-contact-methods --protocols Email --query 'length(contactMethods)' --output text) != 0 ]] ||
	aws lightsail create-contact-method --protocol Email --contact-endpoint "$email" > /dev/null
aws lightsail put-alarm --alarm-name moly-down --metric-name StatusCheckFailed --monitored-resource-name moly-api \
	--comparison-operator GreaterThanOrEqualToThreshold --threshold 1 --evaluation-periods 2 --datapoints-to-alarm 2 \
	--treat-missing-data breaching --contact-protocols Email --notification-triggers ALARM OK > /dev/null

ip=$(aws lightsail get-static-ip --static-ip-name moly-ip --query staticIp.ipAddress --output text)
cat <<DONE

Created.
MOLY_DOMAIN=${ip//./-}.sslip.io
BACKUP_BUCKET=$bucket
Now click the link in the email that AWS has just sent to $email
DONE
