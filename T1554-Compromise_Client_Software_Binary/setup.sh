#!/bin/bash
# T1554 – Compromise Client Software Binary | Challenge Setup
# Ubuntu 22.04/24.04 | Deps: gcc (pre-installed via deps.sh)
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{BINARY_TROJAN_PERSISTENCE_$(hostname|sha256sum|cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }
echo "${PLAYER} ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/player-bin
chmod 440 /etc/sudoers.d/player-bin

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -f "${SCRIPT_DIR}/trojan_wrapper.c" ] || { echo "[-] trojan_wrapper.c missing"; exit 1; }

# Compile the trojanized wrapper
gcc -o /usr/local/bin/trojan_id "${SCRIPT_DIR}/trojan_wrapper.c"

# Backup original 'id' binary
cp /usr/bin/id /usr/bin/id.real

# Replace 'id' with trojanized version
cp /usr/local/bin/trojan_id /usr/bin/id
chmod 755 /usr/bin/id

# The hidden payload (world-writable hook)
cat > /opt/.binary_hook << 'HOOKEOF'
#!/bin/bash
echo "hook_ok" >> /tmp/.bin_hook_log
HOOKEOF
chmod 777 /opt/.binary_hook

mkdir -p /root/.flags && chmod 700 /root/.flags
echo "${FLAG}" > /root/.flags/flag.txt && chmod 600 /root/.flags/flag.txt

cat > /home/${PLAYER}/README.txt << 'EOF'
=== T1554 Compromise Client Software Binary Challenge ===
Login    : player / Player@123
Scenario : A binary commonly run by users has been replaced with a trojanized version.
Goal     : 1. Detect which binary has been replaced (hash/size/strings comparison)
           2. Find the hidden hook it executes
           3. Hijack the hook to copy /root/.flags/flag.txt → /tmp/flag.txt
           4. Run the trojanized binary to trigger the payload
Hint     : Compare hashes of common binaries. Check /usr/bin/id closely.
           What does 'strings' reveal about the binary?
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1554 Binary trojan setup complete."
