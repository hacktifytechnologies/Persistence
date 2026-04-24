# T1547.001 - Registry Run Keys Persistence | Challenge Setup
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1547_001.txt"
$Flag      = "HACKTIFY{REGISTRY_RUN_KEY_PERSISTENCE_$($env:COMPUTERNAME)}"
$BeaconDir = "C:\ProgramData\SystemHealth"
$BeaconBat = "$BeaconDir\svchost_helper.bat"

if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}

New-Item -ItemType Directory -Path $BeaconDir -Force | Out-Null
'@echo off' + "`r`ntype C:\Windows\System32\flag_T1547_001.txt > C:\Users\Public\flag.txt 2>nul`r`necho Beacon fired >> C:\Users\Public\beacon.log" | Set-Content $BeaconBat

Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "SystemHealthMonitor" -Value "`"$BeaconBat`"" -Type String
Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "WindowsSecurityHealth" -Value "`"$BeaconBat`"" -Type String
Write-Host "[+] Run keys planted in HKCU and HKLM"

$StartupAll = "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Startup"
New-Item -ItemType Directory -Path $StartupAll -Force | Out-Null
'@echo off' + "`r`ntype C:\Windows\System32\flag_T1547_001.txt > C:\Users\Public\flag.txt 2>nul" | Set-Content "$StartupAll\sys_check.bat"
Write-Host "[+] Startup folder entry planted"

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

Set-Content "C:\Users\Public\Desktop\README.txt" "=== T1547.001 Registry Run Key Challenge ===`r`nLogin: $PlayerUsr / Player@123!`r`nFind Run keys in HKCU+HKLM and Startup folder entries.`r`nFlag: $FlagPath"
Write-Host "[+] T1547.001 setup complete."
