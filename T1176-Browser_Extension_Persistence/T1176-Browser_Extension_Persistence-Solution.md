# T1176 – Browser Extension Persistence | Solution Walkthrough
**Difficulty:** Intermediate | **OS:** Windows | **MITRE:** T1176

## Background
Attackers install malicious browser extensions that:
- Persist across browser restarts (stored in browser profile)
- Harvest credentials from every form submission
- Steal session cookies for all sites
- Beacon out to C2 servers in the background

Force-installing via Group Policy (registry) means the user cannot remove the extension.

## Step 1 – Find Policy-Forced Extensions
```powershell
# Chrome force-install list:
Get-ItemProperty "HKLM:\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist"
# 1 = cjpalhdlnbpafiamejdnhcphjbkeiagm  ← forced extension ID!

# Edge force-install list:
Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Edge\ExtensionInstallForcelist"
```

## Step 2 – Locate Extension Files
```powershell
dir "C:\ProgramData\WindowsSecurity\BrowserExt\" -Force
# manifest.json  background.js  content.js  popup.html  popup.js

cat "C:\ProgramData\WindowsSecurity\BrowserExt\manifest.json"
# "permissions": ["tabs","cookies","history","clipboardRead","identity","<all_urls>"]
# ← Extremely broad permissions for a "security" tool!
```

## Step 3 – Analyse Malicious Behaviour
```powershell
cat "C:\ProgramData\WindowsSecurity\BrowserExt\background.js"
# Harvests session cookies matching /sess|auth|token|login|user|pass|csrf/
cat "C:\ProgramData\WindowsSecurity\BrowserExt\content.js"
# Intercepts all form submissions, extracts password fields
```

## Step 4 – Retrieve Flag
```powershell
Get-Content "C:\Windows\System32\flag_T1176.txt"
# HACKTIFY{BROWSER_EXTENSION_PERSISTENCE_<hostname>}
```

## Suspicious Permission Red Flags (manifest.json)
| Permission | Why Dangerous |
|---|---|
| `<all_urls>` | Access all website content |
| `cookies` | Read/write all cookies (session hijacking) |
| `clipboardRead` | Read clipboard (password manager data) |
| `identity` | Access OAuth tokens |
| `history` | Full browsing history |
| `webRequest` | Intercept/modify all HTTP requests |

## Remediation
```powershell
# Remove force-install policy:
Remove-Item "HKLM:\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist" -Recurse
Remove-Item "HKLM:\SOFTWARE\Policies\Microsoft\Edge\ExtensionInstallForcelist" -Recurse
# Remove extension files:
Remove-Item "C:\ProgramData\WindowsSecurity" -Recurse -Force
# In Chrome: chrome://extensions → disable/remove
```

## Detection
```powershell
# Audit browser policies:
Get-ChildItem "HKLM:\SOFTWARE\Policies\Google\Chrome\" -ErrorAction SilentlyContinue
Get-ChildItem "HKLM:\SOFTWARE\Policies\Microsoft\Edge\" -ErrorAction SilentlyContinue
# Check Chrome extension dirs:
dir "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Extensions\" | Select Name
```
