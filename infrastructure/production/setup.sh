#!/usr/bin/env bash
# Prepares a fresh Ubuntu 24.04 server. Run as root from the copied folder. Safe to run again.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
home=/opt/moly

export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -qy docker.io docker-compose-v2 age curl unattended-upgrades

# 2 GB of memory is enough, but only just. Swap absorbs short peaks.
if [[ ! -f /swapfile ]]; then
	fallocate -l 2G /swapfile
	chmod 600 /swapfile
	mkswap /swapfile
	echo '/swapfile none swap sw 0 0' >> /etc/fstab
	swapon /swapfile
fi
echo 'vm.swappiness=10' > /etc/sysctl.d/90-moly.conf
sysctl -q -p /etc/sysctl.d/90-moly.conf

# Security updates install themselves, restarting at 03:30 Indian time when one needs it.
cat > /etc/apt/apt.conf.d/52moly <<'APT'
Unattended-Upgrade::Automatic-Reboot "true";
Unattended-Upgrade::Automatic-Reboot-Time "22:00";
APT
echo 'PasswordAuthentication no' > /etc/ssh/sshd_config.d/10-moly.conf

install -d -m 700 $home $home/secrets $home/backups
install -m 600 "$here"/compose.yaml "$here"/Caddyfile $home/
install -m 700 "$here"/backup.sh "$here"/restore.sh $home/
[[ -f $home/.env ]] || install -m 600 "$here"/.env.example $home/.env

# The files are readable inside the containers that get them. The folder keeps everyone else out.
secret() { # name, value
	printf '%s' "$2" > "$home/secrets/$1"
	chmod 444 "$home/secrets/$1"
}
ask() { # question; the answer isn't shown
	local answer
	read -rsp "$1 (empty: keep or skip): " answer
	echo >&2
	printf '%s' "$answer"
}
for name in MOLY_DB_PASSWORD MOLY_SECRET; do
	[[ -s $home/secrets/$name ]] || secret $name "$(openssl rand -hex 32)"
done
mail=$(ask "SMTP password")
[[ -z $mail ]] || secret MOLY_MAIL_PASSWORD "$mail"
key=$(ask "Backup access key ID")
if [[ -n $key ]]; then
	printf 'user = "%s:%s"\n' "$key" "$(ask 'Backup secret access key')" > $home/secrets/backup.curl
	chmod 600 $home/secrets/backup.curl
fi

cat > /etc/systemd/system/moly-backup.service <<UNIT
[Unit]
Description=Encrypted backup of the Moly database
After=docker.service network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=$home/backup.sh
UNIT
cat > /etc/systemd/system/moly-backup.timer <<'UNIT'
[Unit]
Description=Hourly Moly backup

[Timer]
OnCalendar=hourly
RandomizedDelaySec=5min
Persistent=true

[Install]
WantedBy=timers.target
UNIT
systemctl daemon-reload
systemctl enable --now docker moly-backup.timer
echo "Ready. Fill in $home/.env, then run deploy.sh from the development computer."
