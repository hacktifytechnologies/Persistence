# T1197 – BITS Jobs Persistence | Assessment Questions

## MCQ 1
A BITS job in SUSPENDED state with a NotifyCmdLine will execute its command when?
A) Immediately when created
B) Only when the transfer succeeds
C) When the job transitions state (error, completion, or modification) as configured  ✅
D) Only at system reboot

## MCQ 2
Why do BITS jobs blend in with normal Windows traffic?
A) They use encrypted HTTPS exclusively
B) Windows Update also uses BITS — malicious jobs appear identical in network logs  ✅
C) BITS traffic is routed through localhost
D) BITS jobs don't generate any network traffic

## MCQ 3
Which command lists all BITS jobs for all users with full detail?
A) `bitsadmin /list /verbose`
B) `bitsadmin /list /allusers /verbose`  ✅
C) `Get-BitsTransfer -All`
D) `bits /enum system`

## Fill in the Blank 1
BITS NotifyCmdLine sets a command to execute on job state changes. The bitsadmin
flag to set this is:
**Answer:** `/SetNotifyCmdLine`

## Fill in the Blank 2
PowerShell cmdlet to remove a specific BITS transfer job:
**Answer:** `Remove-BitsTransfer`
