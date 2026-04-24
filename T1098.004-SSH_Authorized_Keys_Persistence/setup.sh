#!/bin/bash
# T1098.004 – SSH Authorized Keys Persistence | Challenge Setup
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{SSH_AUTHKEYS_PERSISTENCE_$(hostname|sha256sum|cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }

# Pre-plant an attacker's public key in root's authorized_keys (simulating compromise)
mkdir -p /root/.ssh && chmod 700 /root/.ssh
# Fake attacker key (for educational purposes - not a real key)
cat >> /root/.ssh/authorized_keys << 'KEYEOF'
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC7fake_attacker_persistence_key_for_training+only/this_is_not_a_real_key+just_for_detection_practice/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA attacker@c2-server-persistence
KEYEOF
chmod 600 /root/.ssh/authorized_keys

# Also plant key in player's authorized_keys (persistence via player account)
mkdir -p /home/${PLAYER}/.ssh && chmod 700 /home/${PLAYER}/.ssh
cp /root/.ssh/authorized_keys /home/${PLAYER}/.ssh/authorized_keys
chmod 600 /home/${PLAYER}/.ssh/authorized_keys
chown -R ${PLAYER}:${PLAYER} /home/${PLAYER}/.ssh

# Misconfigured sshd: allows root login via key
sed -i 's/^#*PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config
sed -i 's/^#*PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
systemctl restart ssh 2>/dev/null || service ssh restart 2>/dev/null || true

mkdir -p /root/.flags && chmod 700 /root/.flags
echo "${FLAG}" > /root/.flags/flag.txt && chmod 600 /root/.flags/flag.txt

cat > /home/${PLAYER}/README.txt << 'EOF'
=== T1098.004 SSH Authorized Keys Persistence Challenge ===
Login  : player / Player@123
Goal   : 1. Find the attacker-planted SSH authorized_keys entries
         2. Understand how SSH key persistence works
         3. Generate your own SSH key pair, add it to root's authorized_keys
            (you have sudo access), and SSH in as root to read /root/.flags/flag.txt
Hint   : Check /root/.ssh/authorized_keys and ~/.ssh/authorized_keys
         for suspicious/unfamiliar key entries.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
# Grant player sudo for this challenge
echo "${PLAYER} ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/player-challenge
chmod 440 /etc/sudoers.d/player-challenge
echo "[+] T1098.004 SSH Authorized Keys persistence setup complete."
