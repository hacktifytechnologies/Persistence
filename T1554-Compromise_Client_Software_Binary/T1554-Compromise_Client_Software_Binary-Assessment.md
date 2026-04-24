# T1554 – Compromise Client Software Binary | Assessment Questions

## MCQ 1
`strings /usr/bin/id` reveals `/opt/.binary_hook` and `id.real`. What does this indicate?
A) The binary is a standard shell script wrapper
B) The binary is a compiled C program that calls an external script and the real binary  ✅
C) The binary has been corrupted by disk errors
D) This is normal behavior for the `id` command

## MCQ 2
Which Debian/Ubuntu tool verifies installed package file integrity against checksums?
A) `dpkg --verify` / `debsums`  ✅
B) `apt-get check`
C) `dpkg --configure -a`
D) `apt-cache policy`

## MCQ 3
`execv("/usr/bin/id.real", argv)` in the trojan passes `argv` to the real binary. This ensures:
A) The real binary runs with root privileges
B) The trojan is invisible to all process monitors
C) The real binary receives the original arguments — making the trojan transparent to users  ✅
D) The trojan's memory is released before the real binary starts

## Fill in the Blank 1
The command to list all files installed by the `coreutils` package with their checksums:
**Answer:** `debsums coreutils`

## Fill in the Blank 2
The `file` command output for a compiled ELF binary begins with:
**Answer:** `ELF`
