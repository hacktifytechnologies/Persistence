# T1037.001 – Logon Script (Windows) | Challenge Setup
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1037_001.txt"
$Flag      = "HACKTIFY{LOGON_SCRIPT_PERSISTENCE_$($env:COMPUTERNAME)}"

if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}

# Plant logon script via user's Environment registry key
$UserSID = (Get-LocalUser $PlayerUsr | Get-LocalUser).SID.Value
$UserEnvKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"
# Method 1: User-Environment logon script via registry
$LogonScriptDir = "C:\Windows\SYSVOL\sysvol\scripts" # simulated netlogon share
New-Item -ItemType Directory -Path $LogonScriptDir -Force | Out-Null

$LogonBat = "$LogonScriptDir\user_init.bat"
'@echo off' + "`r`ntype C:\Windows\System32\flag_T1037_001.txt > C:\Users\Public\flag.txt 2>nul`r`nnet use Z: \\server\share /persistent:yes >nul 2>&1" | Set-Content $LogonBat
Write-Host "[+] Logon script created: $LogonBat"

# Assign logon script via user's profile in registry (HKLM approach)
$ProfileListKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList"
Get-ChildItem $ProfileListKey | ForEach-Object {
    $prof = Get-ItemProperty $_.PSPath
    if ($prof.ProfileImagePath -match $PlayerUsr) {
        Set-ItemProperty $_.PSPath -Name "UserLogonScript" -Value "user_init.bat" -Type String -ErrorAction SilentlyContinue
        Write-Host "[+] Logon script assigned to profile: $($prof.ProfileImagePath)"
    }
}

# Also set via Group Policy user settings simulation
$GPOUserKey = "HKCU:\Software\Policies\Microsoft\Windows\System"
New-Item -Path $GPOUserKey -Force | Out-Null
Set-ItemProperty -Path $GPOUserKey -Name "Scripts" -Value "user_init.bat" -Type String -ErrorAction SilentlyContinue

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

Set-Content "C:\Users\Public\Desktop\README.txt" "=== T1037.001 Logon Script Persistence ===`r`nLogin: $PlayerUsr / Player@123!`r`nLogon scripts run at user logon. Find them in: HKLM ProfileList, GPO user settings, netlogon share`r`nScript dir: $LogonScriptDir`r`nFlag: $FlagPath"
Write-Host "[+] T1037.001 setup complete."
