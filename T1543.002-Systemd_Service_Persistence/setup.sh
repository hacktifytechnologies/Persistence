#!/bin/bash
# T1543.002 – Systemd Service Persistence | Challenge Setup
# Ubuntu 22.04/24.04
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{SYSTEMD_PERSISTENCE_$(hostname|sha256sum|cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }
usermod -aG sudo "${PLAYER}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp "${SCRIPT_DIR}/malicious_service.sh" /usr/local/bin/system-network-helper
chmod 755 /usr/local/bin/system-network-helper

# Register fake-looking systemd service
cat > /etc/systemd/system/system-network-helper.service << 'UNITEOF'
[Unit]
Description=System Network Helper Service
After=network.target
[Service]
Type=simple
ExecStart=/usr/local/bin/system-network-helper
Restart=always
RestartSec=10
[Install]
WantedBy=multi-user.target
UNITEOF
systemctl daemon-reload
systemctl enable system-network-helper.service 2>/dev/null || true
systemctl start system-network-helper.service 2>/dev/null || true

mkdir -p /root/.flags && chmod 700 /root/.flags
echo "${FLAG}" > /root/.flags/flag.txt && chmod 600 /root/.flags/flag.txt

cat > /home/${PLAYER}/README.txt << 'EOF'
=== T1543.002 Systemd Service Persistence Challenge ===
Login  : player / Player@123
Goal   : 1. Discover the malicious systemd service
         2. Inspect its payload and understand the persistence mechanism
         3. Modify the service to read /root/.flags/flag.txt → /tmp/flag.txt
         4. Restart the service and retrieve the flag
Hints  : Check systemctl list-units. Look for suspicious service names.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1543.002 Systemd persistence setup complete."
