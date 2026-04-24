#!/bin/bash
# T1037.004 – RC Scripts Persistence | Challenge Setup
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{RC_SCRIPTS_PERSISTENCE_$(hostname|sha256sum|cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }
echo "${PLAYER} ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/player-rc
chmod 440 /etc/sudoers.d/player-rc

# Set up /etc/rc.local with hidden persistence
cat > /etc/rc.local << 'RCEOF'
#!/bin/bash
# System initialization
/usr/local/bin/net-init &
exit 0
RCEOF
chmod +x /etc/rc.local

# The "net-init" binary is a persistence payload
cat > /usr/local/bin/net-init << 'NETEOF'
#!/bin/bash
echo "net_init_ok" >> /tmp/.net_status
NETEOF
chmod 777 /usr/local/bin/net-init   # VULNERABLE: world-writable

# Enable rc-local service
cat > /etc/systemd/system/rc-local.service << 'SVCEOF'
[Unit]
Description=RC Local Compatibility
After=network.target
[Service]
Type=forking
ExecStart=/etc/rc.local start
TimeoutSec=0
StandardOutput=tty
RemainAfterExit=yes
[Install]
WantedBy=multi-user.target
SVCEOF
systemctl daemon-reload
systemctl enable rc-local.service 2>/dev/null || true

mkdir -p /root/.flags && chmod 700 /root/.flags
echo "${FLAG}" > /root/.flags/flag.txt && chmod 600 /root/.flags/flag.txt

cat > /home/${PLAYER}/README.txt << 'EOF'
=== T1037.004 RC Scripts Persistence Challenge ===
Login  : player / Player@123
Goal   : Find persistence hidden in system initialization scripts.
         The flag is at /root/.flags/flag.txt
         Hijack the persistence mechanism to retrieve it.
Hints  : Check /etc/rc.local and what it calls.
         Check /etc/init.d/, /etc/rc*.d/, systemd unit files.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1037.004 RC Scripts persistence setup complete."
