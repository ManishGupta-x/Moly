#!/usr/bin/env bash
# Builds Moly here and starts it on the server. The 2 GB server is too small to build on.
#   deploy.sh ubuntu@SERVER              build and start a new version
#   deploy.sh ubuntu@SERVER VERSION      go back to a version that is still on the server (not across a database change)
set -euo pipefail
server=${1:?usage: deploy.sh ubuntu@SERVER [VERSION]}
version=${2:-}
cd "$(dirname "$0")"

if [[ -z $version ]]; then
	version=$(date -u +%Y%m%d-%H%M%S)
	docker build --platform linux/amd64 -t "moly-api:$version" ../../backend
	docker save "moly-api:$version" | gzip -1 | ssh "$server" 'gunzip | sudo docker load'
	tar -c --mode=700 compose.yaml Caddyfile backup.sh restore.sh | ssh "$server" 'sudo tar -x --no-same-owner -C /opt/moly'
fi

ssh "$server" "sudo bash -s $version" <<'REMOTE'
set -euo pipefail
cd /opt/moly
old=$(sed -n 's/^MOLY_VERSION=//p' .env)
use() { sed -i "s/^MOLY_VERSION=.*/MOLY_VERSION=$1/" .env; docker compose up -d --wait --wait-timeout 180 < /dev/null; }
if [[ -n $(docker compose ps -q db) ]]; then
	./backup.sh < /dev/null
fi
for key in MOLY_APNS_KEY MOLY_FCM_KEY MOLY_REVENUECAT_KEY; do
	[[ -e secrets/$key ]] || install -m 444 /dev/null secrets/$key # empty: no pushes and no shop yet
done
if [[ ! -s secrets/MOLY_REVENUECAT_HOOK ]]; then
	openssl rand -hex 32 > secrets/MOLY_REVENUECAT_HOOK && chmod 444 secrets/MOLY_REVENUECAT_HOOK
fi
if ! use "$1"; then
	docker compose logs --tail 40 api < /dev/null
	echo "Version $1 didn't start."
	if [[ $old != none ]]; then echo "Going back to $old."; use "$old"; fi
	exit 1
fi
# Keeps this version and the one before.
docker images moly-api --format '{{.Tag}}' | { grep -vxF -e "$1" -e "$old" || true; } | sed 's/^/moly-api:/' | xargs -r docker rmi
echo "Running $1."
REMOTE
