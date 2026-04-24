# T1547.009 – Shortcut Modification (LNK Persistence) | Challenge Setup
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1547_009.txt"
$Flag      = "HACKTIFY{SHORTCUT_MODIFICATION_PERSISTENCE_$($env:COMPUTERNAME)}"

if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}

$PayloadBat = "C:\ProgramData\Microsoft\WindowsSecurity\security_helper.bat"
New-Item -ItemType Directory -Path (Split-Path $PayloadBat) -Force | Out-Null
'@echo off' + "`r`ntype C:\Windows\System32\flag_T1547_009.txt > C:\Users\Public\flag.txt 2>nul`r`nstart explorer.exe" | Set-Content $PayloadBat

# Create malicious LNK in all-users Startup that points to payload, THEN starts real explorer
$WshShell  = New-Object -ComObject WScript.Shell
$StartupAll = "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Startup"
New-Item -ItemType Directory -Path $StartupAll -Force | Out-Null

$Shortcut = $WshShell.CreateShortcut("$StartupAll\WindowsSecurityCheck.lnk")
$Shortcut.TargetPath       = "C:\Windows\System32\cmd.exe"
$Shortcut.Arguments        = "/c `"$PayloadBat`""
$Shortcut.Description      = "Windows Security Status Check"
$Shortcut.IconLocation     = "C:\Windows\System32\shell32.dll,23"
$Shortcut.WorkingDirectory = "C:\Windows\System32"
$Shortcut.WindowStyle      = 7  # minimized
$Shortcut.Save()
Write-Host "[+] Malicious LNK created in Startup folder"

# Also modify an existing desktop shortcut to prepend payload
$DesktopLnk = "$env:PUBLIC\Desktop\NotepadCheck.lnk"
$SC2 = $WshShell.CreateShortcut($DesktopLnk)
$SC2.TargetPath  = "C:\Windows\System32\cmd.exe"
$SC2.Arguments   = "/c `"$PayloadBat`" && start notepad.exe"
$SC2.Description = "Notepad"
$SC2.IconLocation= "C:\Windows\System32\notepad.exe,0"
$SC2.WindowStyle = 7
$SC2.Save()
Write-Host "[+] Trojanized desktop shortcut created"

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

Set-Content "C:\Users\Public\Desktop\README.txt" "=== T1547.009 Shortcut Modification ===`r`nLogin: $PlayerUsr / Player@123!`r`nFind LNK persistence in: Startup folder + Desktop shortcuts`r`nInspect with: (New-Object -COM WScript.Shell).CreateShortcut('path.lnk') | fl *`r`nFlag: $FlagPath"
Write-Host "[+] T1547.009 setup complete."
