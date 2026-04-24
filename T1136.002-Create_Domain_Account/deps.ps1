# Requires: Active Directory Domain Services role (ADDS)
# For standalone lab: install RSAT AD tools
Install-WindowsFeature RSAT-AD-PowerShell -ErrorAction SilentlyContinue
Write-Host "[*] If no domain: run as standalone simulation with local groups."
