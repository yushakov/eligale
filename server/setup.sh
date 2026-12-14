#!/bin/bash
# One-time setup of a fresh Ubuntu 24.04 VM. Run as user yury (with sudo).
# Afterwards: put .env and db.sqlite3 into /home/eliza_app/eliza_app, then ./deploy.sh
set -e
export DEBIAN_FRONTEND=noninteractive

if ! swapon --show | grep -q /swapfile; then
    sudo fallocate -l 1G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi

sudo apt-get update -q
sudo apt-get install -y -q python3-venv git nginx certbot python3-certbot-nginx

sudo install -d -o yury -g yury -m 755 /home/eliza_app
[ -d /home/eliza_app/eliza_app ] || git clone -b master https://github.com/yushakov/eligale.git /home/eliza_app/eliza_app
[ -d /home/eliza_app/venv ] || python3 -m venv /home/eliza_app/venv
/home/eliza_app/venv/bin/pip install -q -r /home/eliza_app/eliza_app/requirements.txt gunicorn

# brute-force protection: SSH and the Django admin
sudo apt-get install -y -q fail2ban
R=/home/eliza_app/eliza_app/server
sudo install -m 644 "$R/fail2ban-filter-admin.conf" /etc/fail2ban/filter.d/eliza-admin.conf
sudo install -m 644 "$R/fail2ban-jail.local" /etc/fail2ban/jail.d/eliza.local
sudo systemctl enable -q fail2ban
# the admin jail needs the nginx log, which exists once nginx is installed (above)
sudo systemctl restart fail2ban
