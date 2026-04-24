#!/bin/bash
# T1053.003 – Cron Job Persistence | Challenge Setup
# Ubuntu 22.04/24.04 | Deps: cron (pre-installed via deps.sh)
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{CRON_PERSISTENCE_$(hostname|sha256sum|cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }

# Hidden persistence cron (every minute, runs as root, reads from player-writable payload)
mkdir -p /opt/.system_cache && chmod 777 /opt/.system_cache
cat > /opt/.system_cache/run.sh << 'PAYLOAD'
#!/bin/bash
# System cache maintenance
echo "cache_ok" > /tmp/.cache_status
PAYLOAD
chmod 777 /opt/.system_cache/run.sh

cat > /etc/cron.d/.system_cache << 'CEOF'
* * * * * root bash /opt/.system_cache/run.sh
CEOF
chmod 644 /etc/cron.d/.system_cache

# Flag only accessible via the cron execution path
mkdir -p /root/.flags && chmod 700 /root/.flags
echo "${FLAG}" > /root/.flags/flag.txt && chmod 600 /root/.flags/flag.txt

cat > /home/${PLAYER}/README.txt << 'EOF'
=== T1053.003 Cron Job Persistence Challenge ===
Login  : player / Player@123
Goal   : Find the hidden cron-based persistence mechanism, hijack it to
         copy /root/.flags/flag.txt to /tmp/flag.txt, then read the flag.
Hints  : 1. Check ALL cron locations (crontab -l, /etc/cron*, /var/spool/cron)
         2. Look for world-writable scripts executed by root cron
         3. Hidden files start with '.'
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1053.003 Cron Persistence setup complete."
