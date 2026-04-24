#!/bin/bash
# T1547.006 – Kernel Module Persistence | Challenge Setup
# Ubuntu 22.04/24.04 | Deps: linux-headers, build-essential, kmod
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{KERNEL_MODULE_PERSISTENCE_$(hostname|sha256sum|cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }
echo "${PLAYER} ALL=(ALL) NOPASSWD: /sbin/insmod, /sbin/rmmod, /sbin/lsmod, /bin/dmesg, /sbin/modinfo" > /etc/sudoers.d/player-lkm
chmod 440 /etc/sudoers.d/player-lkm

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="/opt/lkm-challenge"
mkdir -p "${BUILD_DIR}"
cp "${SCRIPT_DIR}/rootkit_module.c" "${BUILD_DIR}/"
cp "${SCRIPT_DIR}/Makefile"        "${BUILD_DIR}/"
chmod -R 755 "${BUILD_DIR}"

# Pre-compile the module
cd "${BUILD_DIR}" && make -s 2>/dev/null && echo "[+] Module compiled OK" || echo "[!] Compile failed - player must compile manually"

mkdir -p /root/.flags && chmod 700 /root/.flags
echo "${FLAG}" > /root/.flags/flag.txt && chmod 600 /root/.flags/flag.txt

cat > /home/${PLAYER}/README.txt << 'EOF'
=== T1547.006 Kernel Module Persistence Challenge ===
Login    : player / Player@123
Goal     : 1. Navigate to /opt/lkm-challenge/
           2. Compile the LKM (if not already done): make
           3. Load the module: sudo insmod rootkit_module.ko
           4. Verify it loaded: lsmod | grep rootkit && cat /proc/persistence_demo
           5. Understand persistence: add to /etc/modules for boot persistence
           6. Retrieve flag: sudo cat /root/.flags/flag.txt
Challenge: Make the module load automatically on boot, then read the flag.
Hint     : /etc/modules or /etc/modules-load.d/ control boot-time module loading.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1547.006 Kernel Module persistence setup complete."
