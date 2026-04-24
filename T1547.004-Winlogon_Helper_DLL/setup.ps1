# T1547.004 – Winlogon Helper DLL Persistence | Challenge Setup
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1547_004.txt"
$Flag      = "HACKTIFY{WINLOGON_HELPER_DLL_PERSISTENCE_$($env:COMPUTERNAME)}"

if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}

# Deploy helper DLL to System32
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$DllSrc = Join-Path $ScriptDir "winlogon_helper.dll"
if (Test-Path $DllSrc) {
    Copy-Item $DllSrc "C:\Windows\System32\winlogon_helper.dll" -Force
    Write-Host "[+] winlogon_helper.dll deployed to System32"
} else {
    # Placeholder BAT as simulation
    '@echo off' + "`r`ntype C:\Windows\System32\flag_T1547_004.txt > C:\Users\Public\flag.txt 2>nul" | Set-Content "C:\Windows\System32\winlogon_helper.bat"
    Write-Host "[!] DLL not found - placeholder BAT deployed for simulation"
}

# Plant Winlogon Notify registry key (classic method)
$WlKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\Notify\WinHelper"
New-Item -Path $WlKey -Force | Out-Null
New-ItemProperty -Path $WlKey -Name "DLLName" -Value "winlogon_helper.dll" -PropertyType String -Force | Out-Null
New-ItemProperty -Path $WlKey -Name "Logon"   -Value "WnLogon"  -PropertyType String -Force | Out-Null
New-ItemProperty -Path $WlKey -Name "Logoff"  -Value "WnLogoff" -PropertyType String -Force | Out-Null
Write-Host "[+] Winlogon Notify key planted"

# Modern method: Override UserInit/Shell values
$WinlogonKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"
$OrigUserInit = (Get-ItemProperty $WinlogonKey).UserInit
Set-ItemProperty $WinlogonKey -Name "OrigUserInit_backup" -Value $OrigUserInit -Type String
# (Do NOT actually modify UserInit in training to avoid breaking logon)

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

Set-Content "C:\Users\Public\Desktop\README.txt" "=== T1547.004 Winlogon Helper DLL ===`r`nLogin: $PlayerUsr / Player@123!`r`nFind the Winlogon Notify key in: HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\Notify\`r`nAlso check UserInit and Shell values in the Winlogon key.`r`nFlag: $FlagPath"
Write-Host "[+] T1547.004 setup complete."
