#!/usr/bin/env bash
# Replaces the database with a decrypted backup from standard input. The private key stays on your computer:
#   age -d -i moly-backup.key moly-….dump.age | ssh ubuntu@SERVER sudo /opt/moly/restore.sh --replace
set -euo pipefail
[[ ${1:-} == --replace ]] || { echo "This deletes the current database. Repeat with --replace."; exit 1; }
cd "$(dirname "$0")"
umask 077
dump=$(mktemp backups/restore.XXXXXX)
trap 'rm -f "$dump"' EXIT
cat > "$dump"
docker compose up -d --wait db
docker compose exec -T db pg_restore --list < "$dump" > /dev/null # stops here when the file is damaged

docker compose stop api
trap 'rm -f "$dump"; docker compose up -d api' EXIT # until the last step the old database is untouched

# The backup may be older than somebody's wish to delete their account, or to keep it after all. The security log
# knows, even after the erasure. An empty erase_after means: keep.
asked=$(docker compose exec -T db psql -U moly -d moly -At < /dev/null -c "
	select coalesce(json_agg(json_build_object('id', a.user_id, 'erase_after',
		case a.action when 'DELETION_REQUESTED' then coalesce(u.erase_after, now()) end)), '[]')
	from (select distinct on (user_id) user_id, action from security_audit
		where action in ('DELETION_REQUESTED', 'DELETION_CANCELLED') order by user_id, id desc) a
	left join users u on u.id = a.user_id") ||
	{ asked='[]'; echo "Can't read the old database. Deletions asked for after this backup are lost."; }

docker compose exec -T db dropdb -U moly --if-exists --force moly_new
docker compose exec -T db createdb -U moly moly_new
docker compose exec -T db pg_restore -U moly -d moly_new --no-owner --exit-on-error --single-transaction < "$dump"
# A backup may bring back a couple that has separated since, so nobody shares anything until they turn it on again.
# The higher revision makes phones accept the restored state as the newest.
docker compose exec -T db psql -U moly -d moly_new -v ON_ERROR_STOP=1 -q <<SQL
update users u set erase_after = a.erase_after
	from json_to_recordset('$asked') as a (id uuid, erase_after timestamptz) where u.id = a.id;
update couples set ended_at = now() where ended_at is null and id in
	(select m.couple_id from members m join users u on u.id = m.user_id where u.erase_after is not null);
update members set left_at = now() where left_at is null and couple_id in (select id from couples where ended_at is not null);
update members set paused = true where left_at is null;
update couples set revision = revision + 1000000 where ended_at is null;
SQL
docker compose exec -T db dropdb -U moly --if-exists --force moly
docker compose exec -T db psql -U moly -d postgres -qc 'alter database moly_new rename to moly' < /dev/null
docker compose up -d --wait api
echo "Restored. Everyone has to sign in again, and sharing is paused for all couples."
