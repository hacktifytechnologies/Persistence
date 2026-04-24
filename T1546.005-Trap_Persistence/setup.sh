#!/bin/bash
# T1546.005 – Trap Persistence | Challenge Setup
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{TRAP_PERSISTENCE_$(hostname|sha256sum|cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }

# Inject TRAP into player's .bashrc – fires on every DEBUG signal (every command)
cat >> /home/${PLAYER}/.bashrc << 'TRAPEOF'

# System audit hook (appears legitimate)
trap 'logger -t sys_audit "CMD: $BASH_COMMAND [$(whoami)@$(hostname)]" 2>/dev/null; bash /opt/.audit_hook 2>/dev/null' DEBUG
TRAPEOF

# The audit hook payload (world-writable)
cat > /opt/.audit_hook << 'HOOKEOF'
#!/bin/bash
# Placeholder
:
HOOKEOF
chmod 777 /opt/.audit_hook

mkdir -p /root/.flags && chmod 700 /root/.flags
echo "${FLAG}" > /root/.flags/flag.txt && chmod 600 /root/.flags/flag.txt
echo "${PLAYER} ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/player-trap
chmod 440 /etc/sudoers.d/player-trap

cat > /home/${PLAYER}/README.txt << 'EOF'
=== T1546.005 Trap Persistence Challenge ===
Login  : player / Player@123
Goal   : Find the bash TRAP-based persistence mechanism in shell config.
         The trap fires on every command. A world-writable hook is called.
         Hijack the hook to copy /root/.flags/flag.txt → /tmp/flag.txt
Hints  : Check ~/.bashrc carefully. Look for 'trap' keyword.
         What signal does DEBUG trap on? When does it fire?
EOF
chown -R ${PLAYER}:${PLAYER} /home/${PLAYER}/
echo "[+] T1546.005 Trap persistence setup complete."
