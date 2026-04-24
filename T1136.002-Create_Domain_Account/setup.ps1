# T1136.002 – Create Domain Account Persistence | Challenge Setup
# Supports both domain-joined and standalone (local group simulation) mode
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1136_002.txt"
$Flag      = "HACKTIFY{DOMAIN_ACCOUNT_PERSISTENCE_$($env:COMPUTERNAME)}"

if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}

# Detect domain-joined or standalone
$IsDomain = $false
try { $dom = [System.DirectoryServices.ActiveDirectory.Domain]::GetCurrentDomain(); $IsDomain = $true } catch {}

if ($IsDomain) {
    # Domain mode: create hidden domain account
    Import-Module ActiveDirectory -ErrorAction Stop
    $BackdoorUser = "svc_winsupport"
    $BackdoorPwd  = ConvertTo-SecureString "Supp0rt@2024!" -AsPlainText -Force
    try {
        New-ADUser -Name $BackdoorUser -SamAccountName $BackdoorUser `
            -AccountPassword $BackdoorPwd -PasswordNeverExpires $true `
            -Enabled $true -Description "Windows Support Service Account" `
            -ErrorAction Stop
        Add-ADGroupMember -Identity "Domain Admins" -Members $BackdoorUser
        Write-Host "[+] Domain backdoor account created: $BackdoorUser (Domain Admins)"
    } catch {
        Write-Warning "Domain account creation failed: $_"
    }
} else {
    # Standalone simulation: create hidden local admin that mimics a domain account
    Write-Host "[*] Standalone mode: simulating domain account with local equivalent"
    $BackdoorUser = "svc_winsupport"
    $BackdoorPwd  = ConvertTo-SecureString "Supp0rt@2024!" -AsPlainText -Force
    if (-not (Get-LocalUser -Name $BackdoorUser -ErrorAction SilentlyContinue)) {
        New-LocalUser -Name $BackdoorUser -Password $BackdoorPwd `
            -FullName "Windows Support Service Account" `
            -Description "Windows Support Service Account" -PasswordNeverExpires
        Add-LocalGroupMember -Group "Administrators" -Member $BackdoorUser
        Write-Host "[+] Backdoor local account created: $BackdoorUser (Administrators)"
    }
    # Simulate domain account artefacts in registry
    $ArtifactKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\SessionData"
    New-Item -Path $ArtifactKey -Force | Out-Null
    New-ItemProperty -Path $ArtifactKey -Name "LastLoggedOnUser" `
        -Value "HACKTIFY\svc_winsupport" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $ArtifactKey -Name "LastLoggedOnProvider" `
        -Value "{6f45dc1e-5384-457a-bc13-2cd81b0d28ed}" -PropertyType String -Force | Out-Null
    Write-Host "[+] Domain account artefacts planted in registry"
}

# Plant domain account enumeration bait files
New-Item -ItemType Directory -Path "C:\ProgramData\WindowsSupport" -Force | Out-Null
'svc_winsupport:Supp0rt@2024!:Domain Admins:HACKTIFY Domain' | Set-Content "C:\ProgramData\WindowsSupport\.svc_cfg" -Force
icacls "C:\ProgramData\WindowsSupport" /inheritance:d /grant "${PlayerUsr}:(OI)(CI)(R)" | Out-Null

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

Set-Content "C:\Users\Public\Desktop\README.txt" "=== T1136.002 Create Domain Account ===`r`nLogin: $PlayerUsr / Player@123!`r`nGoal: Find the hidden backdoor account (domain or local simulation).`r`nHint: Check net user /domain, Get-ADUser, or Get-LocalUser for svc_* accounts.`r`nHidden creds may be in C:\ProgramData\WindowsSupport\`r`nFlag: $FlagPath"
Write-Host "[+] T1136.002 setup complete."
