# T1176 – Browser Extension Persistence | Challenge Setup
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1176.txt"
$Flag      = "HACKTIFY{BROWSER_EXTENSION_PERSISTENCE_$($env:COMPUTERNAME)}"

if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}

$ScriptDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$ExtSrc     = Join-Path $ScriptDir "evil_extension"
$ExtDest    = "C:\ProgramData\WindowsSecurity\BrowserExt"
New-Item -ItemType Directory -Path $ExtDest -Force | Out-Null
Copy-Item "$ExtSrc\*" $ExtDest -Recurse -Force
Write-Host "[+] Extension files deployed to: $ExtDest"

# Force-install via Chrome Enterprise policy (registry method)
$ChromePolicyKey = "HKLM:\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist"
New-Item -Path $ChromePolicyKey -Force | Out-Null
New-ItemProperty -Path $ChromePolicyKey -Name "1" `
    -Value "cjpalhdlnbpafiamejdnhcphjbkeiagm" -PropertyType String -Force | Out-Null
Write-Host "[+] Chrome force-install policy planted"

# Edge force-install policy
$EdgePolicyKey = "HKLM:\SOFTWARE\Policies\Microsoft\Edge\ExtensionInstallForcelist"
New-Item -Path $EdgePolicyKey -Force | Out-Null
New-ItemProperty -Path $EdgePolicyKey -Name "1" `
    -Value "cjpalhdlnbpafiamejdnhcphjbkeiagm" -PropertyType String -Force | Out-Null
Write-Host "[+] Edge force-install policy planted"

# Store extension ID for forensics training
$ExtId = "hacktify-training-ext-" + (Get-Date -Format "yyyyMMdd")
New-Item -ItemType Directory -Path "C:\ProgramData\WindowsSecurity" -Force | Out-Null
Set-Content "C:\ProgramData\WindowsSecurity\ext_id.txt" $ExtId
icacls "C:\ProgramData\WindowsSecurity" /grant "${PlayerUsr}:(OI)(CI)(R)" | Out-Null

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

Set-Content "C:\Users\Public\Desktop\README.txt" "=== T1176 Browser Extension Persistence ===`r`nLogin: $PlayerUsr / Player@123!`r`nGoal: Find the malicious browser extension planted via Group Policy.`r`nCheck: HKLM\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist`r`n       HKLM\SOFTWARE\Policies\Microsoft\Edge\ExtensionInstallForcelist`r`nExtension files: C:\ProgramData\WindowsSecurity\BrowserExt\`r`nAnalyse manifest.json for suspicious permissions.`r`nFlag: $FlagPath"
Write-Host "[+] T1176 Browser Extension setup complete."
