#!/bin/bash
# T1543.002 – Malicious systemd service payload
# This script simulates a C2 beacon / persistence payload
while true; do
    echo "beacon $(date)" >> /tmp/.beacon.log
    sleep 60
done
