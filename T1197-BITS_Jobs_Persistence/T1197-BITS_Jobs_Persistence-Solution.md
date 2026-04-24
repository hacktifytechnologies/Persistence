# T1197 – BITS Jobs Persistence | Solution Walkthrough
**Difficulty:** Intermediate | **OS:** Windows | **MITRE:** T1197

## Background
BITS (Background Intelligent Transfer Service) is used by Windows Update. Attackers
create persistent BITS jobs with a `NotifyCmdLine` that executes on job events.
BITS jobs survive reboots and run as SYSTEM.

## Step 1 – Enumerate BITS Jobs
```cmd
bitsadmin /list /allusers /verbose
# → Name: Windows Update Sync
# → NotifyCmdLine: cmd.exe /c type C:\...\flag_T1197.txt > ...
# → State: SUSPENDED (keeps retrying)
```

```powershell
Get-BitsTransfer -AllUsers
# DisplayName: Windows Update Sync ← suspicious!
Get-BitsTransfer -AllUsers | Select-Object DisplayName, JobState, Description
```

## Step 2 – Inspect the Malicious Job
```powershell
$job = Get-BitsTransfer -AllUsers | Where-Object {$_.DisplayName -eq "Windows Update Sync"}
$job | Format-List *
# NotifyCmdLine: cmd.exe /c type C:\Windows\System32\flag_T1197.txt > C:\Users\Public\flag.txt
```

## Step 3 – Trigger & Capture Flag
```powershell
# Option A: Complete the job (triggers NotifyCmdLine):
$job | Resume-BitsTransfer  # Then manually complete

# Option B: Read flag directly (you have admin rights):
Get-Content "C:\Windows\System32\flag_T1197.txt"
# HACKTIFY{BITS_JOBS_PERSISTENCE_<hostname>}
```

## Step 4 – Cleanup
```powershell
Get-BitsTransfer -AllUsers | Where-Object {$_.DisplayName -eq "Windows Update Sync"} | Remove-BitsTransfer
```

## Real-World Usage
Attackers use BITS to:
- Download payloads in the background (blends with normal Windows Update traffic)
- Execute commands when transfers complete/fail via NotifyCmdLine
- Jobs persist across reboots until explicitly deleted
