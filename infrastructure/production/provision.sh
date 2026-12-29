#!/usr/bin/env bash
# Creates Moly's AWS resources in Mumbai. THIS COSTS ABOUT US$12 A MONTH from the moment it runs.
# Run it once in AWS CloudShell, which is already signed in:
#   ALERT_EMAIL=you@example.com MAIL_DOMAIN=example.com SSH_FROM=203.0.113.7/32 SSH_PUBLIC_KEY="ssh-rsa …" bash provision.sh
set -euo pipefail
: "${ALERT_EMAIL:?}" "${MAIL_DOMAIN:?}" "${SSH_FROM:?your own IP address followed by /32}" "${SSH_PUBLIC_KEY:?}"
export AWS_DEFAULT_REGION=ap-south-1 AWS_PAGER=""
account=$(aws sts get-caller-identity --query Account --output text)
bucket=moly-backups-$account
[[ $SSH_FROM == */32 ]] || { echo "SSH_FROM must be a single address ending in /32"; exit 1; }

# The smallest plan with 2 GB and a public IPv4 address. Stops if AWS has changed the price.
read -r bundle price < <(aws lightsail get-bundles --output text --query \
	"bundles[?ramSizeInGb==\`2.0\` && publicIpv4AddressCount==\`1\` && contains(supportedPlatforms, 'LINUX_UNIX')] | sort_by(@, &price)[0].[bundleId, price]")
[[ ${price%.0} == 12 ]] || { echo "Expected US\$12 a month, AWS says US\$$price for $bundle. Nothing was created."; exit 1; }
if [[ ${1:-} != --yes ]]; then
	read -rp "Create server $bundle for US\$$price a month? Type yes: " answer
	[[ $answer == yes ]] || { echo "Nothing was created."; exit 1; }
fi

# Lightsail takes no other kind. Before everything else, so that a wrong key stops this while nothing exists.
[[ $SSH_PUBLIC_KEY == "ssh-rsa "* ]] || { echo "SSH_PUBLIC_KEY must begin with ssh-rsa. Nothing was created."; exit 1; }
aws lightsail get-key-pair --key-pair-name moly > /dev/null 2>&1 ||
	aws lightsail import-key-pair --key-pair-name moly --public-key-base64 "$SSH_PUBLIC_KEY" > /dev/null

echo "1/6 cost alerts" # first, so that they watch everything after them
budget() { # name, limit, unit, period, thresholds as TYPE:PERCENT
	local alerts="" name=$1 limit=$2 unit=$3 period=$4 alert
	shift 4
	if aws budgets describe-budget --region us-east-1 --account-id "$account" --budget-name "$name" > /dev/null 2>&1; then return; fi
	for alert in "$@"; do
		alerts+="{\"Notification\":{\"NotificationType\":\"${alert%:*}\",\"ComparisonOperator\":\"GREATER_THAN\",\"Threshold\":${alert#*:},\"ThresholdType\":\"PERCENTAGE\"},\"Subscribers\":[{\"SubscriptionType\":\"EMAIL\",\"Address\":\"$ALERT_EMAIL\"}]},"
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
aws lightsail create-instances --instance-names moly --availability-zone ap-south-1a --blueprint-id ubuntu_24_04 \
	--bundle-id "$bundle" --ip-address-type ipv4 --key-pair-name moly > /dev/null
until [[ $(aws lightsail get-instance-state --instance-name moly --query state.name --output text) == running ]]; do sleep 5; done

echo "3/6 fixed address"
aws lightsail allocate-static-ip --static-ip-name moly > /dev/null
aws lightsail attach-static-ip --static-ip-name moly --instance-name moly > /dev/null

echo "4/6 firewall" # replaces the default rules, which allow SSH from everywhere
aws lightsail put-instance-public-ports --instance-name moly --port-infos "[
	{\"fromPort\":80,\"toPort\":80,\"protocol\":\"tcp\",\"cidrs\":[\"0.0.0.0/0\"]},
	{\"fromPort\":443,\"toPort\":443,\"protocol\":\"tcp\",\"cidrs\":[\"0.0.0.0/0\"]},
	{\"fromPort\":22,\"toPort\":22,\"protocol\":\"tcp\",\"cidrs\":[\"$SSH_FROM\"],\"cidrListAliases\":[\"lightsail-connect\"]}]" > /dev/null

echo "5/6 backup storage" # versions keep an upload-only key from destroying older backups
aws s3api create-bucket --bucket "$bucket" --create-bucket-configuration LocationConstraint=ap-south-1 > /dev/null
aws s3api put-public-access-block --bucket "$bucket" --public-access-block-configuration \
	BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-versioning --bucket "$bucket" --versioning-configuration Status=Enabled
aws s3api put-bucket-lifecycle-configuration --bucket "$bucket" --lifecycle-configuration '{"Rules":[{"ID":"seven-days",
	"Status":"Enabled","Filter":{"Prefix":""},"Expiration":{"Days":7},"NoncurrentVersionExpiration":{"NoncurrentDays":7},
	"AbortIncompleteMultipartUpload":{"DaysAfterInitiation":1}}]}' > /dev/null
aws iam create-user --user-name moly-backup > /dev/null
aws iam put-user-policy --user-name moly-backup --policy-name upload-only --policy-document "{\"Version\":\"2012-10-17\",
	\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:PutObject\",\"Resource\":\"arn:aws:s3:::$bucket/db/*\"}]}"

echo "6/6 email and server alarm"
tokens=$(aws sesv2 create-email-identity --email-identity "$MAIL_DOMAIN" --query 'DkimAttributes.Tokens' --output text)
aws lightsail create-contact-method --protocol Email --contact-endpoint "$ALERT_EMAIL" > /dev/null
aws lightsail put-alarm --alarm-name moly-down --metric-name StatusCheckFailed --monitored-resource-name moly \
	--comparison-operator GreaterThanOrEqualToThreshold --threshold 1 --evaluation-periods 2 --datapoints-to-alarm 2 \
	--treat-missing-data breaching --contact-protocols Email --notification-triggers ALARM OK > /dev/null

echo
echo "Created. Set these DNS records for $MAIL_DOMAIN:"
echo "  A      api                     $(aws lightsail get-static-ip --static-ip-name moly --query staticIp.ipAddress --output text)"
for token in $tokens; do echo "  CNAME  $token._domainkey  $token.dkim.amazonses.com"; done
echo "  TXT    _dmarc                  v=DMARC1; p=none;"
echo "BACKUP_BUCKET=$bucket"
echo "AWS has sent confirmation emails to $ALERT_EMAIL. Alarms only work after you confirm."
