#!/usr/bin/env bash
# Encrypts the database on this server and uploads it. Runs every hour (moly-backup.timer).
# This server can't decrypt its backups, and its key can only upload. The bucket deletes them after 7 days.
set -euo pipefail
umask 077
cd "$(dirname "$0")"
set -a; . ./.env; set +a

# Moments, sign-ins and invites are short-lived and private, so they stay out. After a restore everyone signs in again.
skip=(current_status interactions events outbox requests login_codes rate_limits invites confirmations sessions tokens devices)
file=moly-$(date -u +%Y%m%dT%H%M%SZ).dump.age

trap 'rm -f "backups/$file.part"' EXIT
docker compose exec -T db pg_dump -U moly -Fc "${skip[@]/#/--exclude-table-data=}" moly \
	| age -r "${BACKUP_PUBLIC_KEY:?set it in .env}" > "backups/$file.part"
mv "backups/$file.part" "backups/$file"

endpoint=${BACKUP_ENDPOINT:-https://${BACKUP_BUCKET:?set it in .env}.s3.$BACKUP_REGION.amazonaws.com}
curl --config secrets/backup.curl --aws-sigv4 "aws:amz:$BACKUP_REGION:s3" \
	--fail --silent --show-error --retry 3 --max-time 300 -T "backups/$file" "$endpoint/db/$file"

find backups -name '*.age' -mmin +1440 -delete # one day stays here for quick repairs
[[ -z ${BACKUP_PING_URL:-} ]] || curl -fsS --max-time 10 "$BACKUP_PING_URL" > /dev/null
echo "saved $file"
