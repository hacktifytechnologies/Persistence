# T1546.011 – Application Shimming Persistence | Challenge Setup
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1546_011.txt"
$Flag      = "HACKTIFY{APPLICATION_SHIMMING_PERSISTENCE_$($env:COMPUTERNAME)}"
if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}
# Simulate shim registry entry
$ShimPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Custom"
New-Item -Path $ShimPath -Force | Out-Null
New-ItemProperty -Path $ShimPath -Name "notepad.exe" -Value "{HACKTIFY-SHIM-TRAINING-0001}" -PropertyType String -Force | Out-Null
# Payload file
New-Item -ItemType Directory -Path "C:\Windows\AppPatch\Custom" -Force | Out-Null
'@echo off' + "`r`ntype C:\Windows\System32\flag_T1546_011.txt > C:\Users\Public\flag.txt 2>nul" | Set-Content "C:\Windows\AppPatch\Custom\hacktify_shim_payload.bat"
icacls "C:\Windows\AppPatch\Custom" /grant "${PlayerUsr}:(OI)(CI)(R)" | Out-Null
Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl
Set-Content "C:\Users\Public\Desktop\README.txt" "=== T1546.011 Application Shimming ===`r`nLogin: $PlayerUsr / Player@123!`r`nFind shim entry at: HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Custom`r`nPayload: C:\Windows\AppPatch\Custom\"
Write-Host "[+] T1546.011 setup complete."
