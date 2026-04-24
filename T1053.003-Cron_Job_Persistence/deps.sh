#!/bin/bash
apt-get update -y
apt-get install -y cron netcat-openbsd bash
systemctl enable cron && systemctl start cron
