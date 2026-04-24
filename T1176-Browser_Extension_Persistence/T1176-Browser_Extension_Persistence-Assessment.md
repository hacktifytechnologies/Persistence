# T1176 – Browser Extension Persistence | Assessment Questions

## MCQ 1
A Chrome extension forced via HKLM registry policy has what user-impact?
A) The extension appears in chrome://extensions but can be removed by the user
B) The extension cannot be removed by the user — it reappears even if deleted  ✅
C) The extension only loads in Incognito mode
D) The extension requires a browser restart to uninstall

## MCQ 2
Which manifest.json permission allows an extension to read ALL cookies from ALL sites?
A) `storage`
B) `tabs`
C) `cookies` combined with `<all_urls>` host permission  ✅
D) `webRequest`

## MCQ 3
Registry key for Chrome enterprise force-install extension list?
A) HKLM\SOFTWARE\Google\Chrome\Extensions
B) HKLM\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist  ✅
C) HKCU\SOFTWARE\Google\Chrome\ExtensionInstallSources
D) HKLM\SOFTWARE\Google\Chrome\ExtensionInstallWhitelist

## Fill in the Blank 1
Chrome extension IDs are _______ character alphanumeric strings derived from the
extension's public key.
**Answer:** 32

## Fill in the Blank 2
The manifest.json field that specifies a Chrome Manifest V3 background context:
**Answer:** `"service_worker"` (inside the `"background"` object)
