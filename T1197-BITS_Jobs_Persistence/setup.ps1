# T1197 – BITS Jobs Persistence | Challenge Setup
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1197.txt"
$Flag      = "HACKTIFY{BITS_JOBS_PERSISTENCE_$($env:COMPUTERNAME)}"

if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}

# Ensure BITS is running
Start-Service BITS -ErrorAction SilentlyContinue
Set-Service  BITS -StartupType Automatic

# Create a persistent BITS job with a NotifyCmdLine (executes on completion)
$job = Start-BitsTransfer -Source "http://localhost/nonexistent.txt" `
    -Destination "C:\Windows\Temp\bits_output.txt" `
    -DisplayName "Windows Update Sync" `
    -Description "Background sync for Windows components" `
    -Asynchronous -ErrorAction SilentlyContinue
if ($job) {
    $job | Set-BitsTransfer -NotifyCmdLine "cmd.exe /c type C:\Windows\System32\flag_T1197.txt > C:\Users\Public\flag.txt" -ErrorAction SilentlyContinue
    Write-Host "[+] BITS job created: $($job.JobId)"
} else {
    Write-Host "[!] Could not create BITS job - showing simulation data"
}

# Also demonstrate via bitsadmin for detection training
$BitsAuditPath = "C:\ProgramData\bits_jobs_info.txt"
"BITS persistence demo - check: bitsadmin /list /allusers /verbose" | Set-Content $BitsAuditPath

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

Set-Content "C:\Users\Public\Desktop\README.txt" "=== T1197 BITS Jobs Persistence ===`r`nLogin: $PlayerUsr / Player@123!`r`nList BITS jobs: bitsadmin /list /allusers /verbose`r`nFind the job named 'Windows Update Sync' and inspect its NotifyCmdLine.`r`nFlag: $FlagPath"
Write-Host "[+] T1197 setup complete."
