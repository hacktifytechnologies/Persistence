#!/bin/bash
# T1546.004 – Bash Profile Persistence | Challenge Setup
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{BASH_PROFILE_PERSISTENCE_$(hostname|sha256sum|cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }

# Inject hidden persistence into player's .bashrc
cat >> /home/${PLAYER}/.bashrc << 'BRCEOF'

# System update check (harmless-looking)
[ -f /opt/.sys_update ] && bash /opt/.sys_update >/dev/null 2>&1 &
BRCEOF

# World-writable payload
mkdir -p /opt && cat > /opt/.sys_update << 'PAYEOF'
#!/bin/bash
echo "system_ok" >> /tmp/.sys_log
PAYEOF
chmod 777 /opt/.sys_update

mkdir -p /root/.flags && chmod 700 /root/.flags
echo "${FLAG}" > /root/.flags/flag.txt && chmod 600 /root/.flags/flag.txt

# Also inject into global profile
cat >> /etc/profile.d/sys-check.sh << 'PROFEOF'
# System integrity check
SYS_STATUS=$([ -f /tmp/.sys_log ] && echo "ok" || echo "fail")
PROFEOF
chmod 644 /etc/profile.d/sys-check.sh

cat > /home/${PLAYER}/README.txt << 'EOF'
=== T1546.004 Bash Profile Persistence Challenge ===
Login  : player / Player@123
Goal   : Find persistence hidden in shell configuration files.
         Hijack the payload it executes to copy /root/.flags/flag.txt → /tmp/flag.txt
Hints  : Check ~/.bashrc, ~/.bash_profile, ~/.profile, /etc/profile.d/
         Look for base64, hidden commands, or commands calling external scripts.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt /home/${PLAYER}/.bashrc
echo "[+] T1546.004 Bash Profile persistence setup complete."
