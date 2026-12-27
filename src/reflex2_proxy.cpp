#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>

#include <dxgi.h>

#if defined(PROXY_D3D11)
#include <d3d11.h>
#include "d3d11_exports_table.h"
#include "osd_font8x8.h"
#elif defined(PROXY_VULKAN)
#include "vulkan_exports_table.h"
#else
#error "Define PROXY_D3D11 or PROXY_VULKAN"
#endif

// ============================================================================
// Constants & NGX ABI Types (verified against rendersystemdx11/vulkan + nvngx_latewarp)
// ============================================================================

static constexpr unsigned int kNgxFeatureLateWarp = 15;
static constexpr int kNgxResultSuccess = 1;
static constexpr uintptr_t kDummySubviewHandleVal = 0x7FFF0001ULL;
static constexpr double kRadToDeg = 57.2957795130823208768;

struct NVSDK_NGX_Handle;
struct NVSDK_NGX_Parameter;
typedef int NVSDK_NGX_Result;
typedef void(__cdecl* PFN_NVSDK_NGX_ProgressCallback)(float InCurrentProgress, bool& OutShouldCancel);

static inline bool NgxFailed(NVSDK_NGX_Result r) {
    return (static_cast<uint32_t>(r) & 0xFFF00000u) == 0xBAD00000u;
}

// Verified NVSDK_NGX_Parameter MSVC x64 vtable layout:
//  [0]  +0x00: void Set(const char*, void*)
//  [2]  +0x10: void Set(const char*, ID3D11Resource*)
//  [3]  +0x18: void Set(const char*, int)
//  [4]  +0x20: void Set(const char*, unsigned int)
//  [8]  +0x40: NVSDK_NGX_Result Get(const char*, void**)
//  [11] +0x58: NVSDK_NGX_Result Get(const char*, int*)
//  [12] +0x60: NVSDK_NGX_Result Get(const char*, unsigned int*)

static inline void** NgxVtbl(const NVSDK_NGX_Parameter* p) {
    return *reinterpret_cast<void** const*>(p);
}

static inline void NgxSetVoidPtr(NVSDK_NGX_Parameter* p, const char* name, void* val) {
    using Fn = void(__fastcall*)(NVSDK_NGX_Parameter*, const char*, void*);
    reinterpret_cast<Fn>(NgxVtbl(p)[0])(p, name, val);
}

#if defined(PROXY_D3D11)
static inline void NgxSetD3d11Resource(NVSDK_NGX_Parameter* p, const char* name, ID3D11Resource* val) {
    using Fn = void(__fastcall*)(NVSDK_NGX_Parameter*, const char*, ID3D11Resource*);
    reinterpret_cast<Fn>(NgxVtbl(p)[2])(p, name, val);
}
#endif

static inline void NgxSetI(NVSDK_NGX_Parameter* p, const char* name, int val) {
    using Fn = void(__fastcall*)(NVSDK_NGX_Parameter*, const char*, int);
    reinterpret_cast<Fn>(NgxVtbl(p)[3])(p, name, val);
}

static inline void NgxSetUI(NVSDK_NGX_Parameter* p, const char* name, unsigned int val) {
    using Fn = void(__fastcall*)(NVSDK_NGX_Parameter*, const char*, unsigned int);
    reinterpret_cast<Fn>(NgxVtbl(p)[4])(p, name, val);
}

static inline NVSDK_NGX_Result NgxGetVoidPtr(const NVSDK_NGX_Parameter* p, const char* name, void** out) {
    using Fn = NVSDK_NGX_Result(__fastcall*)(const NVSDK_NGX_Parameter*, const char*, void**);
    return reinterpret_cast<Fn>(NgxVtbl(p)[8])(p, name, out);
}

static inline NVSDK_NGX_Result NgxGetI(const NVSDK_NGX_Parameter* p, const char* name, int* out) {
    using Fn = NVSDK_NGX_Result(__fastcall*)(const NVSDK_NGX_Parameter*, const char*, int*);
    return reinterpret_cast<Fn>(NgxVtbl(p)[11])(p, name, out);
}

static inline NVSDK_NGX_Result NgxGetUI(const NVSDK_NGX_Parameter* p, const char* name, unsigned int* out) {
    using Fn = NVSDK_NGX_Result(__fastcall*)(const NVSDK_NGX_Parameter*, const char*, unsigned int*);
    return reinterpret_cast<Fn>(NgxVtbl(p)[12])(p, name, out);
}

#if defined(PROXY_VULKAN)
typedef void* VkInstance;
typedef void* VkDevice;
typedef void* VkCommandBuffer;
typedef uint64_t VkImageView;
typedef uint64_t VkImage;
typedef uint32_t VkFormat;
typedef void(__stdcall* PFN_vkVoidFunction)(void);
typedef PFN_vkVoidFunction(__stdcall* PFN_vkGetInstanceProcAddr)(VkInstance, const char*);
typedef int(__stdcall* PFN_vkDeviceWaitIdle)(VkDevice);

struct VkImageSubresourceRangeLite {
    uint32_t aspectMask;
    uint32_t baseMipLevel;
    uint32_t levelCount;
    uint32_t baseArrayLayer;
    uint32_t layerCount;
};

struct NVSDK_NGX_ImageViewInfo_VK_Lite {
    VkImageView ImageView;                        // +0x00
    VkImage Image;                                // +0x08
    VkImageSubresourceRangeLite SubresourceRange; // +0x10..+0x23
    VkFormat Format;                              // +0x24
    unsigned int Width;                           // +0x28
    unsigned int Height;                          // +0x2C
};

struct NVSDK_NGX_Resource_VK_Lite {
    NVSDK_NGX_ImageViewInfo_VK_Lite ImageViewInfo; // +0x00..+0x2F
    int Type;                                      // +0x30
    uint8_t ReadWrite;                             // +0x34
    uint8_t Pad[3];                                // +0x35..+0x37
};
static_assert(sizeof(NVSDK_NGX_Resource_VK_Lite) == 0x38, "NVSDK_NGX_Resource_VK size mismatch");
#endif

// ============================================================================
// Export Forwarder Arrays & Lazy Loader
// ============================================================================

static INIT_ONCE g_sysDllOnce = INIT_ONCE_STATIC_INIT;
static HMODULE g_realSysDll = nullptr;
static HMODULE g_hSelfModule = nullptr;

#if defined(PROXY_D3D11)
extern "C" void* g_real_d3d11_procs[k_d3d11_ExportCount] = {};

static BOOL CALLBACK InitRealSysDll(PINIT_ONCE, PVOID, PVOID*) {
    wchar_t sysPath[MAX_PATH] = {};
    if (GetSystemDirectoryW(sysPath, MAX_PATH) > 0) {
        wcscat_s(sysPath, L"\\d3d11.dll");
        g_realSysDll = LoadLibraryExW(sysPath, nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
    }
    if (g_realSysDll) {
        for (unsigned int i = 0; i < k_d3d11_ExportCount; ++i) {
            g_real_d3d11_procs[i] = reinterpret_cast<void*>(GetProcAddress(g_realSysDll, k_d3d11_ExportNames[i]));
        }
    }
    return TRUE;
}

extern "C" void* ResolveReal_d3d11_Proc(unsigned int idx) {
    InitOnceExecuteOnce(&g_sysDllOnce, InitRealSysDll, nullptr, nullptr);
    if (idx < k_d3d11_ExportCount) {
        return g_real_d3d11_procs[idx];
    }
    return nullptr;
}
#elif defined(PROXY_VULKAN)
extern "C" void* g_real_vulkan_procs[k_vulkan_ExportCount] = {};

static BOOL CALLBACK InitRealSysDll(PINIT_ONCE, PVOID, PVOID*) {
    wchar_t sysPath[MAX_PATH] = {};
    if (GetSystemDirectoryW(sysPath, MAX_PATH) > 0) {
        wcscat_s(sysPath, L"\\vulkan-1.dll");
        g_realSysDll = LoadLibraryExW(sysPath, nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
    }
    if (g_realSysDll) {
        for (unsigned int i = 0; i < k_vulkan_ExportCount; ++i) {
            g_real_vulkan_procs[i] = reinterpret_cast<void*>(GetProcAddress(g_realSysDll, k_vulkan_ExportNames[i]));
        }
    }
    return TRUE;
}

extern "C" void* ResolveReal_vulkan_Proc(unsigned int idx) {
    InitOnceExecuteOnce(&g_sysDllOnce, InitRealSysDll, nullptr, nullptr);
    if (idx < k_vulkan_ExportCount) {
        return g_real_vulkan_procs[idx];
    }
    return nullptr;
}
#endif

// ============================================================================
// Locks, Paths & Lightweight Logger
// ============================================================================

static CRITICAL_SECTION g_logLock;
static CRITICAL_SECTION g_ngxLock;
static CRITICAL_SECTION g_cfgLock;
static bool g_locksInit = false;

static wchar_t g_iniPath[MAX_PATH]    = L"reflex2_tuning.ini";
static wchar_t g_logPath[MAX_PATH]    = L"reflex2_proxy.log";
static wchar_t g_statusPath[MAX_PATH] = L"reflex2_status.txt";
static wchar_t g_statusTmp[MAX_PATH]  = L"reflex2_status.tmp";
static INIT_ONCE g_pathsOnce = INIT_ONCE_STATIC_INIT;

static void ReplaceFileNameInPath(wchar_t* dst, size_t dstCount, const wchar_t* basePath, const wchar_t* newName) {
    wcscpy_s(dst, dstCount, basePath);
    wchar_t* slash = wcsrchr(dst, L'\\');
    if (slash) {
        wcscpy_s(slash + 1, dstCount - static_cast<size_t>((slash + 1) - dst), newName);
    }
}

static bool ReadRuntimeDirPointerFile(const wchar_t* selfDir, wchar_t* outDir, size_t outCount) {
    wchar_t ptrFile[MAX_PATH] = {};
    swprintf_s(ptrFile, L"%s\\reflex2_runtime_dir.txt", selfDir);
    HANDLE hf = CreateFileW(ptrFile, GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE,
                            nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (hf == INVALID_HANDLE_VALUE) return false;
    char raw[1024] = {};
    DWORD rd = 0;
    BOOL ok = ReadFile(hf, raw, sizeof(raw) - 1, &rd, nullptr);
    CloseHandle(hf);
    if (!ok || rd == 0) return false;
    raw[rd] = '\0';
    const char* p = raw;
    if (rd >= 3 && static_cast<uint8_t>(p[0]) == 0xEF &&
        static_cast<uint8_t>(p[1]) == 0xBB && static_cast<uint8_t>(p[2]) == 0xBF) {
        p += 3;
    }
    while (*p == ' ' || *p == '\t' || *p == '\r' || *p == '\n') ++p;
    size_t len = strlen(p);
    while (len > 0 && (p[len - 1] == ' ' || p[len - 1] == '\t' || p[len - 1] == '\r' || p[len - 1] == '\n' || p[len - 1] == '\\')) {
        --len;
    }
    if (len == 0) return false;
    int wlen = MultiByteToWideChar(CP_UTF8, 0, p, static_cast<int>(len), outDir, static_cast<int>(outCount - 1));
    if (wlen <= 0) return false;
    outDir[wlen] = L'\0';
    return true;
}

static BOOL CALLBACK InitPathsOnce(PINIT_ONCE, PVOID, PVOID*) {
    wchar_t envBuf[MAX_PATH] = {};
    DWORD n = GetEnvironmentVariableW(L"CS2_REFLEX2_INI", envBuf, MAX_PATH);
    if (n > 0 && n < MAX_PATH) {
        wcscpy_s(g_iniPath, envBuf);
        ReplaceFileNameInPath(g_logPath, MAX_PATH, envBuf, L"reflex2_proxy.log");
        ReplaceFileNameInPath(g_statusPath, MAX_PATH, envBuf, L"reflex2_status.txt");
        ReplaceFileNameInPath(g_statusTmp, MAX_PATH, envBuf, L"reflex2_status.tmp");
    } else {
        wchar_t selfDir[MAX_PATH] = {};
        if (g_hSelfModule && GetModuleFileNameW(g_hSelfModule, selfDir, MAX_PATH) > 0) {
            wchar_t* slash = wcsrchr(selfDir, L'\\');
            if (slash) *slash = L'\0';
            wchar_t baseDir[MAX_PATH] = {};
            if (!ReadRuntimeDirPointerFile(selfDir, baseDir, MAX_PATH)) {
                wcscpy_s(baseDir, selfDir);
            }
            swprintf_s(g_iniPath, L"%s\\reflex2_tuning.ini", baseDir);
            swprintf_s(g_logPath, L"%s\\reflex2_proxy.log", baseDir);
            swprintf_s(g_statusPath, L"%s\\reflex2_status.txt", baseDir);
            swprintf_s(g_statusTmp, L"%s\\reflex2_status.tmp", baseDir);
        }
    }
    wchar_t statusEnv[MAX_PATH] = {};
    DWORD sn = GetEnvironmentVariableW(L"CS2_REFLEX2_STATUS", statusEnv, MAX_PATH);
    if (sn > 0 && sn < MAX_PATH) {
        wcscpy_s(g_statusPath, statusEnv);
        swprintf_s(g_statusTmp, L"%s.tmp", statusEnv);
    }
    return TRUE;
}

static void ProxyLog(const char* fmt, ...) {
    if (!g_locksInit) return;
    InitOnceExecuteOnce(&g_pathsOnce, InitPathsOnce, nullptr, nullptr);
    EnterCriticalSection(&g_logLock);
    FILE* fp = nullptr;
    if (_wfopen_s(&fp, g_logPath, L"a") == 0 && fp) {
        SYSTEMTIME st;
        GetLocalTime(&st);
#if defined(PROXY_D3D11)
        const char* tag = "DX11";
#else
        const char* tag = "VK";
#endif
        fprintf(fp, "[%02u:%02u:%02u.%03u][%s] ", st.wHour, st.wMinute, st.wSecond, st.wMilliseconds, tag);
        va_list ap;
        va_start(ap, fmt);
        vfprintf(fp, fmt, ap);
        va_end(ap);
        fputc('\n', fp);
        fclose(fp);
    }
    LeaveCriticalSection(&g_logLock);
}

// ============================================================================
// Runtime Hardware / NGX Module Introspection & Forensic Telemetry State
// ============================================================================

struct TuningConfig {
    int warpEnabled = 1;
    float translationScale = 1.0f;
    float rotationScale = 1.0f;
    int overlayMode = 1; // 1=Left below radar, 2=Top-Right, 0=Off
    unsigned int minViewportWidth = 640;
    int hotkeysEnabled = 1;
    int overrideEvalFlags = -1;
    int overrideDepthInverted = -1;
    int overridePremultiplyUI = -1;
};

struct TechTelemetry {
    char gpuName[96] = "NVIDIA GPU";
    char gpuIds[32] = "--";
    uint32_t vramMB = 0;
    char featureLevel[24] = "D3D11";
    char ngxVersion[32] = "nvngx_latewarp";
    char resourceSummary[160] = "pending";
    uintptr_t devicePtr = 0;
    uintptr_t handlePtr = 0;
    uint32_t frameId = 0;
    uint32_t isRendered = 1;
    int depthInverted = 1;
    float evalUs = 0.0f;
    float subframeDeg = 0.0f;
    float subframePx = 0.0f;
    float peakDeg = 0.0f;
    float peakPx = 0.0f;
    float subframePos = 0.0f;
    float peakPos = 0.0f;
    ULONGLONG peakAngleTimeMs = 0;
    ULONGLONG peakPosTimeMs = 0;
};

static TuningConfig g_cfg;
static TechTelemetry g_tech;
static char g_lastEventMsg[192] = "Proxy loaded - waiting for 3D map & r_csgo_test1 1";

static std::atomic<uint64_t> g_evalSuccessCount{0};
static std::atomic<uint64_t> g_evalFailCount{0};
static std::atomic<uint64_t> g_subviewSkipCount{0};
static std::atomic<uint64_t> g_shiftedEvalCount{0};
static std::atomic<uint32_t> g_shiftedPct{0};
static std::atomic<uint32_t> g_lastEvalResult{0};
static std::atomic<uint32_t> g_statMainW{0};
static std::atomic<uint32_t> g_statMainH{0};
static std::atomic<ULONGLONG> g_lastMainEvalMs{0};
static std::atomic<uint32_t> g_liveFpsX10{0};
static std::atomic<bool> g_statusDirty{true};
static std::atomic<bool> g_osdDirty{true};
static std::atomic<bool> g_loggedSteadyProof{false};

static std::atomic<uint32_t> g_pendingBeep{0};
static std::atomic<bool> g_workerStop{false};
static HANDLE g_workerEvent = nullptr;
static INIT_ONCE g_workerOnce = INIT_ONCE_STATIC_INIT;

static ULONGLONG g_lastIniPollMs = 0;
static FILETIME g_lastIniWriteTime = {};
static bool g_iniLoadedOnce = false;
static bool g_f6PrevDown = false;
static bool g_f7PrevDown = false;
static bool g_f8PrevDown = false;
static bool g_f9PrevDown = false;
static bool g_f10PrevDown = false;
static int g_rotCycleIdx = 0;
static int g_transCycleIdx = 0;

static ULONGLONG g_fpsWindowStartMs = 0;
static uint64_t g_fpsWindowFrames = 0;
static uint64_t g_fpsWindowShifted = 0;
static bool g_lastFrameHadDelta = false;
static LARGE_INTEGER g_qpcFreq = {};
static bool g_ngxVersionQueried = false;

static void QueryNgxLateWarpVersionOnce() {
    if (g_ngxVersionQueried) return;
    HMODULE hLw = GetModuleHandleW(L"nvngx_latewarp.dll");
    if (!hLw) return;
    g_ngxVersionQueried = true;

    wchar_t modPath[MAX_PATH] = {};
    if (GetModuleFileNameW(hLw, modPath, MAX_PATH) == 0) return;
    DWORD dummy = 0;
    DWORD sz = GetFileVersionInfoSizeW(modPath, &dummy);
    if (sz == 0 || sz > 65536) return;

    uint8_t* verBuf = reinterpret_cast<uint8_t*>(malloc(sz));
    if (!verBuf) return;
    if (GetFileVersionInfoW(modPath, 0, sz, verBuf)) {
        VS_FIXEDFILEINFO* ffi = nullptr;
        UINT ffiLen = 0;
        if (VerQueryValueW(verBuf, L"\\", reinterpret_cast<void**>(&ffi), &ffiLen) && ffi) {
            EnterCriticalSection(&g_cfgLock);
            snprintf(g_tech.ngxVersion, sizeof(g_tech.ngxVersion), "v%u.%u.%u.%u",
                     HIWORD(ffi->dwFileVersionMS), LOWORD(ffi->dwFileVersionMS),
                     HIWORD(ffi->dwFileVersionLS), LOWORD(ffi->dwFileVersionLS));
            LeaveCriticalSection(&g_cfgLock);
        }
    }
    free(verBuf);
}

#if defined(PROXY_D3D11)
static void QueryD3D11AdapterMetadata(ID3D11Device* pDev) {
    if (!pDev) return;
    D3D_FEATURE_LEVEL fl = pDev->GetFeatureLevel();
    const char* flStr = "11_0";
    switch (fl) {
        case D3D_FEATURE_LEVEL_11_1: flStr = "11_1"; break;
        case D3D_FEATURE_LEVEL_11_0: flStr = "11_0"; break;
        case D3D_FEATURE_LEVEL_10_1: flStr = "10_1"; break;
        case D3D_FEATURE_LEVEL_10_0: flStr = "10_0"; break;
        default: flStr = "11_0"; break;
    }

    char gpuName[96] = "NVIDIA GPU";
    char gpuIds[32] = "--";
    uint32_t vramMB = 0;
    IDXGIDevice* pDxgiDev = nullptr;
    if (SUCCEEDED(pDev->QueryInterface(__uuidof(IDXGIDevice), reinterpret_cast<void**>(&pDxgiDev))) && pDxgiDev) {
        IDXGIAdapter* pAdapter = nullptr;
        if (SUCCEEDED(pDxgiDev->GetAdapter(&pAdapter)) && pAdapter) {
            DXGI_ADAPTER_DESC desc = {};
            if (SUCCEEDED(pAdapter->GetDesc(&desc))) {
                WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, gpuName, sizeof(gpuName), nullptr, nullptr);
                snprintf(gpuIds, sizeof(gpuIds), "%04X:%04X", desc.VendorId, desc.DeviceId);
                vramMB = static_cast<uint32_t>(desc.DedicatedVideoMemory / (1024ULL * 1024ULL));
            }
            pAdapter->Release();
        }
        pDxgiDev->Release();
    }

    EnterCriticalSection(&g_cfgLock);
    strcpy_s(g_tech.gpuName, gpuName);
    strcpy_s(g_tech.gpuIds, gpuIds);
    g_tech.vramMB = vramMB;
    snprintf(g_tech.featureLevel, sizeof(g_tech.featureLevel), "FL %s", flStr);
    g_tech.devicePtr = reinterpret_cast<uintptr_t>(pDev);
    LeaveCriticalSection(&g_cfgLock);
    g_statusDirty.store(true, std::memory_order_release);
}
#endif

static void SetLastEvent(const char* fmt, ...) {
    if (!g_locksInit) return;
    SYSTEMTIME st;
    GetLocalTime(&st);
    char body[160] = {};
    va_list ap;
    va_start(ap, fmt);
    vsnprintf(body, sizeof(body), fmt, ap);
    va_end(ap);

    EnterCriticalSection(&g_cfgLock);
    snprintf(g_lastEventMsg, sizeof(g_lastEventMsg), "%02u:%02u:%02u %s", st.wHour, st.wMinute, st.wSecond, body);
    LeaveCriticalSection(&g_cfgLock);
    g_statusDirty.store(true, std::memory_order_release);
    g_osdDirty.store(true, std::memory_order_release);
    if (g_workerEvent) SetEvent(g_workerEvent);
}

static TuningConfig GetConfigSnapshot() {
    EnterCriticalSection(&g_cfgLock);
    TuningConfig copy = g_cfg;
    LeaveCriticalSection(&g_cfgLock);
    return copy;
}

static void WriteTechnicalProofSnapshotToLog(const char* reason) {
    TuningConfig cfg;
    TechTelemetry t;
    EnterCriticalSection(&g_cfgLock);
    cfg = g_cfg;
    t = g_tech;
    LeaveCriticalSection(&g_cfgLock);

    uint64_t ok = g_evalSuccessCount.load(std::memory_order_relaxed);
    uint64_t fail = g_evalFailCount.load(std::memory_order_relaxed);
    uint64_t sub = g_subviewSkipCount.load(std::memory_order_relaxed);
    uint32_t res = g_lastEvalResult.load(std::memory_order_relaxed);
    uint32_t w = g_statMainW.load(std::memory_order_relaxed);
    uint32_t h = g_statMainH.load(std::memory_order_relaxed);
    uint32_t fpsX10 = g_liveFpsX10.load(std::memory_order_relaxed);

    ProxyLog("================ TECHNICAL PROOF SNAPSHOT (%s) ================", reason);
#if defined(PROXY_D3D11)
    ProxyLog("  Render API       : Direct3D 11 (%s) via rendersystemdx11.dll | ID3D11Device=0x%llX",
             t.featureLevel, static_cast<unsigned long long>(t.devicePtr));
#else
    ProxyLog("  Render API       : Vulkan via rendersystemvulkan.dll");
#endif
    ProxyLog("  GPU Adapter      : %s (PCI %s, %u MB VRAM)", t.gpuName, t.gpuIds, t.vramMB);
    ProxyLog("  NGX LateWarp     : nvngx_latewarp.dll %s | FeatureID=15 (NVSDK_NGX_Feature_LateWarp) | Handle=0x%llX",
             t.ngxVersion, static_cast<unsigned long long>(t.handlePtr));
    ProxyLog("  Evaluate Status  : NVSDK_NGX_Result=0x%08X | Resolution=%ux%u | %.1f FPS | EvalCPU=%.1f us",
             res, w, h, static_cast<double>(fpsX10) * 0.1, t.evalUs);
    ProxyLog("  Counters         : EvalOk=%llu | NonZeroShifted=%llu (%u%% live) | EvalFail=%llu | SubViewGuarded=%llu | NGX FrameID=#%u (IsRendered=%u, RevZ=%d)",
             static_cast<unsigned long long>(ok),
             static_cast<unsigned long long>(g_shiftedEvalCount.load(std::memory_order_relaxed)),
             g_shiftedPct.load(std::memory_order_relaxed),
             static_cast<unsigned long long>(fail),
             static_cast<unsigned long long>(sub), t.frameId, t.isRendered, t.depthInverted);
    ProxyLog("  Bound Resources  : %s", t.resourceSummary);
    ProxyLog("  Sub-Frame Warp   : dAngle=%.3f deg (%.1f px) | 2sPeak=%.3f deg (%.1f px) | dPos=%.3f u (2sPeak=%.3f u)",
             t.subframeDeg, t.subframePx, t.peakDeg, t.peakPx, t.subframePos, t.peakPos);
    ProxyLog("  Active Tuning    : Warp=%d | TranslationScale=%.2f | RotationScale=%.2fx | OverlayMode=%d",
             cfg.warpEnabled, cfg.translationScale, cfg.rotationScale, cfg.overlayMode);
    ProxyLog("====================================================================");
}

static float ReadIniFloat(const wchar_t* key, float defVal) {
    wchar_t buf[64] = {};
    wchar_t defBuf[64] = {};
    swprintf_s(defBuf, L"%.4f", defVal);
    GetPrivateProfileStringW(L"Reflex2", key, defBuf, buf, 64, g_iniPath);
    wchar_t* endPtr = nullptr;
    float v = wcstof(buf, &endPtr);
    if (endPtr == buf || !std::isfinite(v)) return defVal;
    return v;
}

static void LoadConfigFromIni(bool logChange) {
    InitOnceExecuteOnce(&g_pathsOnce, InitPathsOnce, nullptr, nullptr);
    WIN32_FILE_ATTRIBUTE_DATA fad = {};
    if (!GetFileAttributesExW(g_iniPath, GetFileExInfoStandard, &fad)) {
        return;
    }
    if (g_iniLoadedOnce &&
        fad.ftLastWriteTime.dwLowDateTime == g_lastIniWriteTime.dwLowDateTime &&
        fad.ftLastWriteTime.dwHighDateTime == g_lastIniWriteTime.dwHighDateTime) {
        return;
    }
    g_lastIniWriteTime = fad.ftLastWriteTime;
    g_iniLoadedOnce = true;

    TuningConfig next;
    next.warpEnabled = GetPrivateProfileIntW(L"Reflex2", L"WarpEnabled", 1, g_iniPath) != 0 ? 1 : 0;
    next.translationScale = std::clamp(ReadIniFloat(L"TranslationScale", 1.0f), -2.0f, 5.0f);
    next.rotationScale = std::clamp(ReadIniFloat(L"RotationScale", 1.0f), -2.0f, 5.0f);
    next.overlayMode = std::clamp(static_cast<int>(GetPrivateProfileIntW(L"Reflex2", L"OverlayMode", 1, g_iniPath)), 0, 2);
    int minW = GetPrivateProfileIntW(L"Reflex2", L"MinViewportWidth", 640, g_iniPath);
    next.minViewportWidth = static_cast<unsigned int>(std::clamp(minW, 256, 4096));
    next.hotkeysEnabled = GetPrivateProfileIntW(L"Reflex2", L"HotkeysEnabled", 1, g_iniPath) != 0 ? 1 : 0;
    next.overrideEvalFlags = GetPrivateProfileIntW(L"Reflex2", L"OverrideEvalFlags", -1, g_iniPath);
    next.overrideDepthInverted = GetPrivateProfileIntW(L"Reflex2", L"OverrideDepthInverted", -1, g_iniPath);
    next.overridePremultiplyUI = GetPrivateProfileIntW(L"Reflex2", L"OverridePremultiplyUI", -1, g_iniPath);

    EnterCriticalSection(&g_cfgLock);
    g_cfg = next;
    LeaveCriticalSection(&g_cfgLock);
    g_statusDirty.store(true, std::memory_order_release);
    g_osdDirty.store(true, std::memory_order_release);

    if (logChange) {
        ProxyLog(
            "INI loaded: Warp=%d Trans=%.2f Rot=%.2f Overlay=%d MinW=%u Hotkeys=%d EvalFlags=%d DepthInv=%d PremultUI=%d",
            next.warpEnabled, next.translationScale, next.rotationScale, next.overlayMode,
            next.minViewportWidth, next.hotkeysEnabled, next.overrideEvalFlags,
            next.overrideDepthInverted, next.overridePremultiplyUI);
        SetLastEvent("INI reloaded (Warp=%d Trans=%.2f Rot=%.2fx OSD=%d)",
                     next.warpEnabled, next.translationScale, next.rotationScale, next.overlayMode);
    }
}

static void WriteLiveStatusFile() {
    InitOnceExecuteOnce(&g_pathsOnce, InitPathsOnce, nullptr, nullptr);
    TuningConfig cfg;
    TechTelemetry t;
    char eventCopy[192] = {};
    EnterCriticalSection(&g_cfgLock);
    cfg = g_cfg;
    t = g_tech;
    strcpy_s(eventCopy, g_lastEventMsg);
    LeaveCriticalSection(&g_cfgLock);

    uint64_t ok = g_evalSuccessCount.load(std::memory_order_relaxed);
    uint64_t fail = g_evalFailCount.load(std::memory_order_relaxed);
    uint64_t subSkip = g_subviewSkipCount.load(std::memory_order_relaxed);
    uint32_t lastRes = g_lastEvalResult.load(std::memory_order_relaxed);
    uint32_t w = g_statMainW.load(std::memory_order_relaxed);
    uint32_t h = g_statMainH.load(std::memory_order_relaxed);
    ULONGLONG lastEval = g_lastMainEvalMs.load(std::memory_order_relaxed);
    ULONGLONG now = GetTickCount64();
    bool recentlyActive = (lastEval > 0 && (now - lastEval) <= 1500);
    uint32_t fpsX10 = recentlyActive ? g_liveFpsX10.load(std::memory_order_relaxed) : 0;

    const char* stateStr = "WAITING";
    if (recentlyActive) {
        if (NgxFailed(static_cast<NVSDK_NGX_Result>(lastRes))) {
            stateStr = "FALLBACK_ERROR";
        } else if (!cfg.warpEnabled) {
            stateStr = "BYPASS_AB";
        } else {
            stateStr = "WARPING";
        }
    }

#if defined(PROXY_D3D11)
    const char* rendererStr = "DX11";
#else
    const char* rendererStr = "VULKAN";
#endif

    char buf[2048];
    int len = snprintf(
        buf, sizeof(buf),
        "Renderer=%s\n"
        "State=%s\n"
        "Resolution=%ux%u\n"
        "Fps=%.1f\n"
        "EvalOk=%llu\n"
        "EvalFail=%llu\n"
        "ShiftedOk=%llu\n"
        "ShiftedPct=%u\n"
        "SubviewGuarded=%llu\n"
        "LastResult=0x%08x\n"
        "WarpEnabled=%d\n"
        "TranslationScale=%.2f\n"
        "RotationScale=%.2f\n"
        "OverlayMode=%d\n"
        "MinViewportWidth=%u\n"
        "EvalFlags=%d\n"
        "DepthInverted=%d\n"
        "PremultiplyUI=%d\n"
        "GpuName=%s\n"
        "GpuIds=%s\n"
        "VramMB=%u\n"
        "FeatureLevel=%s\n"
        "NgxVersion=%s\n"
        "HandlePtr=0x%llX\n"
        "DevicePtr=0x%llX\n"
        "FrameId=%u\n"
        "IsRendered=%u\n"
        "NgxRevZ=%d\n"
        "EvalUs=%.1f\n"
        "ResourceSummary=%s\n"
        "SubframeDeg=%.2f\n"
        "SubframePx=%.1f\n"
        "PeakDeg=%.2f\n"
        "PeakPx=%.1f\n"
        "SubframePos=%.2f\n"
        "PeakPos=%.2f\n"
        "LastEvent=%s\n",
        rendererStr,
        stateStr,
        w, h,
        static_cast<double>(fpsX10) * 0.1,
        static_cast<unsigned long long>(ok),
        static_cast<unsigned long long>(fail),
        static_cast<unsigned long long>(g_shiftedEvalCount.load(std::memory_order_relaxed)),
        g_shiftedPct.load(std::memory_order_relaxed),
        static_cast<unsigned long long>(subSkip),
        lastRes,
        cfg.warpEnabled,
        cfg.translationScale,
        cfg.rotationScale,
        cfg.overlayMode,
        cfg.minViewportWidth,
        cfg.overrideEvalFlags,
        cfg.overrideDepthInverted,
        cfg.overridePremultiplyUI,
        t.gpuName,
        t.gpuIds,
        t.vramMB,
        t.featureLevel,
        t.ngxVersion,
        static_cast<unsigned long long>(t.handlePtr),
        static_cast<unsigned long long>(t.devicePtr),
        t.frameId,
        t.isRendered,
        t.depthInverted,
        t.evalUs,
        t.resourceSummary,
        t.subframeDeg,
        t.subframePx,
        t.peakDeg,
        t.peakPx,
        t.subframePos,
        t.peakPos,
        eventCopy);
    if (len <= 0) return;

    HANDLE hf = CreateFileW(g_statusTmp, GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE,
                            nullptr, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (hf != INVALID_HANDLE_VALUE) {
        DWORD written = 0;
        WriteFile(hf, buf, static_cast<DWORD>(len), &written, nullptr);
        CloseHandle(hf);
        if (!MoveFileExW(g_statusTmp, g_statusPath, MOVEFILE_REPLACE_EXISTING)) {
            HANDLE hf2 = CreateFileW(g_statusPath, GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE,
                                     nullptr, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
            if (hf2 != INVALID_HANDLE_VALUE) {
                WriteFile(hf2, buf, static_cast<DWORD>(len), &written, nullptr);
                CloseHandle(hf2);
            }
        }
    }
}

static void PollHotkeysOnWorker() {
    TuningConfig cfg = GetConfigSnapshot();
    if (!cfg.hotkeysEnabled) return;

    HWND fg = GetForegroundWindow();
    DWORD fgPid = 0;
    if (!fg || (GetWindowThreadProcessId(fg, &fgPid), fgPid != GetCurrentProcessId())) {
        g_f6PrevDown = g_f7PrevDown = g_f8PrevDown = g_f9PrevDown = g_f10PrevDown = false;
        return;
    }

    bool f6  = (GetAsyncKeyState(VK_F6)  & 0x8000) != 0;
    bool f7  = (GetAsyncKeyState(VK_F7)  & 0x8000) != 0;
    bool f8  = (GetAsyncKeyState(VK_F8)  & 0x8000) != 0;
    bool f9  = (GetAsyncKeyState(VK_F9)  & 0x8000) != 0;
    bool f10 = (GetAsyncKeyState(VK_F10) & 0x8000) != 0;

    if (f6 && !g_f6PrevDown) {
        static constexpr float kRotSteps[5] = {1.0f, 2.0f, 3.0f, 0.5f, 0.0f};
        g_rotCycleIdx = (g_rotCycleIdx + 1) % 5;
        float val = kRotSteps[g_rotCycleIdx];
        EnterCriticalSection(&g_cfgLock);
        g_cfg.rotationScale = val;
        cfg = g_cfg;
        LeaveCriticalSection(&g_cfgLock);
        g_pendingBeep.store((static_cast<uint32_t>(650 + g_rotCycleIdx * 180) << 16) | 65u);
        ProxyLog("Hotkey F6 -> RotationScale=%.2f (TranslationScale=%.2f, WarpEnabled=%d)",
                 cfg.rotationScale, cfg.translationScale, cfg.warpEnabled);
        SetLastEvent("Hotkey F6 -> RotationScale=%.2fx", cfg.rotationScale);
    }
    if (f7 && !g_f7PrevDown) {
        static constexpr float kTransSteps[4] = {1.0f, 0.0f, 0.25f, 0.5f};
        g_transCycleIdx = (g_transCycleIdx + 1) % 4;
        float val = kTransSteps[g_transCycleIdx];
        EnterCriticalSection(&g_cfgLock);
        g_cfg.translationScale = val;
        cfg = g_cfg;
        LeaveCriticalSection(&g_cfgLock);
        uint16_t freq = static_cast<uint16_t>(g_transCycleIdx == 1 ? 1350 : 750 + g_transCycleIdx * 120);
        g_pendingBeep.store((static_cast<uint32_t>(freq) << 16) | 75u);
        ProxyLog("Hotkey F7 -> TranslationScale=%.2f%s (RotationScale=%.2f, WarpEnabled=%d)",
                 cfg.translationScale,
                 (g_transCycleIdx == 1 ? " [ROTATION-ONLY]" : ""),
                 cfg.rotationScale, cfg.warpEnabled);
        SetLastEvent("Hotkey F7 -> TranslationScale=%.2f%s",
                     cfg.translationScale, (g_transCycleIdx == 1 ? " [ROTATION-ONLY]" : ""));
    }
    if (f8 && !g_f8PrevDown) {
        EnterCriticalSection(&g_cfgLock);
        g_cfg.warpEnabled = g_cfg.warpEnabled ? 0 : 1;
        cfg = g_cfg;
        LeaveCriticalSection(&g_cfgLock);
        uint16_t freq = static_cast<uint16_t>(cfg.warpEnabled ? 1100 : 420);
        g_pendingBeep.store((static_cast<uint32_t>(freq) << 16) | 85u);
        ProxyLog("Hotkey F8 -> WarpEnabled=%d (%s)",
                 cfg.warpEnabled, cfg.warpEnabled ? "REFLEX 2 WARP ON" : "UNWARPED BASELINE OFF");
        SetLastEvent("Hotkey F8 -> Frame Warp %s", cfg.warpEnabled ? "ON" : "OFF (A/B Baseline)");
    }
    if (f9 && !g_f9PrevDown) {
        EnterCriticalSection(&g_cfgLock);
        g_cfg.overlayMode = (g_cfg.overlayMode + 1) % 3;
        cfg = g_cfg;
        LeaveCriticalSection(&g_cfgLock);
        static const char* const kOsdNames[3] = {"OFF (Hidden)", "LEFT (Below Radar)", "TOP-RIGHT"};
        g_pendingBeep.store((static_cast<uint32_t>(520 + cfg.overlayMode * 240) << 16) | 60u);
        ProxyLog("Hotkey F9 -> OverlayMode=%d (%s)", cfg.overlayMode, kOsdNames[cfg.overlayMode]);
        SetLastEvent("Hotkey F9 -> DX11 OSD: %s", kOsdNames[cfg.overlayMode]);
    }
    if (f10 && !g_f10PrevDown) {
        WriteTechnicalProofSnapshotToLog("F10 Manual Snapshot");
        g_pendingBeep.store((static_cast<uint32_t>(1500) << 16) | 90u);
        SetLastEvent("Hotkey F10 -> Wrote proof snapshot to reflex2_proxy.log");
    }

    g_f6PrevDown  = f6;
    g_f7PrevDown  = f7;
    g_f8PrevDown  = f8;
    g_f9PrevDown  = f9;
    g_f10PrevDown = f10;
}

static DWORD WINAPI BackgroundWorkerProc(LPVOID) {
    LoadConfigFromIni(false);
    WriteLiveStatusFile();
    ULONGLONG lastStatusWriteMs = GetTickCount64();

    while (!g_workerStop.load(std::memory_order_acquire)) {
        WaitForSingleObject(g_workerEvent, 50);
        if (g_workerStop.load(std::memory_order_acquire)) break;

        ULONGLONG now = GetTickCount64();
        if (!g_iniLoadedOnce || (now - g_lastIniPollMs) >= 500) {
            g_lastIniPollMs = now;
            LoadConfigFromIni(true);
        }
        PollHotkeysOnWorker();

        if (g_statusDirty.exchange(false, std::memory_order_acq_rel) || (now - lastStatusWriteMs) >= 250) {
            lastStatusWriteMs = now;
            WriteLiveStatusFile();
        }

        uint32_t packed = g_pendingBeep.exchange(0);
        if (packed != 0) {
            DWORD freq = (packed >> 16) & 0xFFFFu;
            DWORD dur = packed & 0xFFFFu;
            if (freq >= 100 && dur > 0 && dur <= 500) {
                Beep(freq, dur);
            }
        }
    }
    return 0;
}

static BOOL CALLBACK InitBackgroundWorkerOnce(PINIT_ONCE, PVOID, PVOID*) {
    QueryPerformanceFrequency(&g_qpcFreq);
    g_workerEvent = CreateEventW(nullptr, FALSE, FALSE, nullptr);
    if (g_workerEvent) {
        HANDLE hThread = CreateThread(nullptr, 0, BackgroundWorkerProc, nullptr, 0, nullptr);
        if (hThread) {
            CloseHandle(hThread);
        }
    }
    return TRUE;
}

static void EnsureWorkerStarted() {
    InitOnceExecuteOnce(&g_workerOnce, InitBackgroundWorkerOnce, nullptr, nullptr);
}

static void RecordMainEvaluateTelemetry(NVSDK_NGX_Result res, double evalUs, bool warpEnabled) {
    ULONGLONG now = GetTickCount64();
    g_lastMainEvalMs.store(now, std::memory_order_relaxed);
    g_lastEvalResult.store(static_cast<uint32_t>(res), std::memory_order_relaxed);

    bool shiftedThisFrame = (!NgxFailed(res) && warpEnabled && g_lastFrameHadDelta);
    if (shiftedThisFrame) {
        g_shiftedEvalCount.fetch_add(1, std::memory_order_relaxed);
    }

    EnterCriticalSection(&g_cfgLock);
    if (g_tech.evalUs <= 0.01f) {
        g_tech.evalUs = static_cast<float>(evalUs);
    } else {
        g_tech.evalUs = g_tech.evalUs * 0.90f + static_cast<float>(evalUs) * 0.10f;
    }
    LeaveCriticalSection(&g_cfgLock);

    if (g_fpsWindowStartMs == 0) {
        g_fpsWindowStartMs = now;
        g_fpsWindowFrames = 1;
        g_fpsWindowShifted = shiftedThisFrame ? 1 : 0;
    } else {
        ++g_fpsWindowFrames;
        if (shiftedThisFrame) ++g_fpsWindowShifted;
        ULONGLONG elapsed = now - g_fpsWindowStartMs;
        if (elapsed >= 500) {
            uint32_t fpsX10 = static_cast<uint32_t>((g_fpsWindowFrames * 10000ULL) / elapsed);
            uint32_t pct = static_cast<uint32_t>((g_fpsWindowShifted * 100ULL) / g_fpsWindowFrames);
            g_liveFpsX10.store(fpsX10, std::memory_order_relaxed);
            g_shiftedPct.store(pct, std::memory_order_relaxed);
            g_fpsWindowStartMs = now;
            g_fpsWindowFrames = 0;
            g_fpsWindowShifted = 0;
        }
    }
}

// ============================================================================
// 3D Camera Matrix Decomposition, Sub-Frame Delta Telemetry & Tuning
// ============================================================================

static float g_tunedW2V[16] = {};
static float g_tunedV2C[16] = {};

static bool MatrixIsFinite(const float* m) {
    for (int i = 0; i < 16; ++i) {
        if (!std::isfinite(m[i])) return false;
    }
    return true;
}

static void MeasureSubFrameCameraDelta(const NVSDK_NGX_Parameter* pParams, unsigned int viewportW) {
    if (!pParams) return;
    unsigned int fid = 0, isRend = 1;
    int revZ = 1;
    NgxGetUI(pParams, "Latewarp.FrameID", &fid);
    NgxGetUI(pParams, "Latewarp.IsRenderedFrame", &isRend);
    NgxGetI(pParams, "Latewarp.DepthInverted", &revZ);

    void* prevW2V = nullptr;
    void* currW2V = nullptr;
    void* currV2C = nullptr;
    float dDeg = 0.0f, dPx = 0.0f, dPos = 0.0f;

    if (NgxGetVoidPtr(pParams, "Latewarp.PrevRenderedWorldToViewMatrix", &prevW2V) == kNgxResultSuccess &&
        NgxGetVoidPtr(pParams, "Latewarp.WorldToViewMatrix", &currW2V) == kNgxResultSuccess &&
        prevW2V && currW2V) {
        const float* mp = reinterpret_cast<const float*>(prevW2V);
        const float* mc = reinterpret_cast<const float*>(currW2V);
        if (MatrixIsFinite(mp) && MatrixIsFinite(mc)) {
            double Ap[3][3], Ac[3][3], bp[3], bc[3];
            for (int r = 0; r < 3; ++r) {
                for (int c = 0; c < 3; ++c) {
                    Ap[r][c] = mp[r * 4 + c];
                    Ac[r][c] = mc[r * 4 + c];
                }
                bp[r] = mp[12 + r];
                bc[r] = mc[12 + r];
            }
            double tr = 0.0;
            for (int i = 0; i < 3; ++i) {
                tr += Ap[0][i] * Ac[0][i] + Ap[1][i] * Ac[1][i] + Ap[2][i] * Ac[2][i];
            }
            double cosA = std::clamp((tr - 1.0) * 0.5, -1.0, 1.0);
            double rad = std::acos(cosA);
            dDeg = static_cast<float>(rad * kRadToDeg);

            // Compute exact screen-space pixel shift from projection matrix focal scale fx = V2C[0]
            double fx = 1.0;
            if (NgxGetVoidPtr(pParams, "Latewarp.ViewToClipMatrix", &currV2C) == kNgxResultSuccess && currV2C) {
                float f0 = reinterpret_cast<const float*>(currV2C)[0];
                if (std::isfinite(f0) && std::fabs(f0) > 0.05f && std::fabs(f0) < 20.0f) {
                    fx = std::fabs(static_cast<double>(f0));
                }
            }
            double halfW = static_cast<double>(viewportW > 0 ? viewportW : 2304) * 0.5;
            dPx = static_cast<float>(halfW * fx * std::tan(std::min(rad, 1.2)));

            double dp2 = 0.0;
            for (int i = 0; i < 3; ++i) {
                double pp = -(bp[0] * Ap[i][0] + bp[1] * Ap[i][1] + bp[2] * Ap[i][2]);
                double pc = -(bc[0] * Ac[i][0] + bc[1] * Ac[i][1] + bc[2] * Ac[i][2]);
                double diff = pc - pp;
                dp2 += diff * diff;
            }
            dPos = static_cast<float>(std::sqrt(dp2));
        }
    }

    ULONGLONG now = GetTickCount64();
    g_lastFrameHadDelta = (dDeg > 0.0005f || dPos > 0.001f);
    EnterCriticalSection(&g_cfgLock);
    g_tech.frameId = fid;
    g_tech.isRendered = isRend;
    g_tech.depthInverted = revZ;
    g_tech.subframeDeg = dDeg;
    g_tech.subframePx = dPx;
    g_tech.subframePos = dPos;
    if (dDeg >= g_tech.peakDeg || (now - g_tech.peakAngleTimeMs) >= 2000) {
        g_tech.peakDeg = dDeg;
        g_tech.peakPx = dPx;
        g_tech.peakAngleTimeMs = now;
    }
    if (dPos >= g_tech.peakPos || (now - g_tech.peakPosTimeMs) >= 2000) {
        g_tech.peakPos = dPos;
        g_tech.peakPosTimeMs = now;
    }
    LeaveCriticalSection(&g_cfgLock);
}

static bool ComputeTunedWorldToView(
    const float* mPrev,
    const float* mCurr,
    float transScale,
    float rotScale,
    float* mOut) {
    if (!mPrev || !mCurr || !MatrixIsFinite(mPrev) || !MatrixIsFinite(mCurr)) {
        return false;
    }

    double Ap[3][3], Ac[3][3];
    double bp[3], bc[3];
    for (int r = 0; r < 3; ++r) {
        for (int c = 0; c < 3; ++c) {
            Ap[r][c] = static_cast<double>(mPrev[r * 4 + c]);
            Ac[r][c] = static_cast<double>(mCurr[r * 4 + c]);
        }
        bp[r] = static_cast<double>(mPrev[12 + r]);
        bc[r] = static_cast<double>(mCurr[12 + r]);
    }

    double row0Norm = Ap[0][0] * Ap[0][0] + Ap[0][1] * Ap[0][1] + Ap[0][2] * Ap[0][2];
    if (std::fabs(row0Norm - 1.0) > 0.05) {
        return false;
    }

    double posPrev[3] = {}, posCurr[3] = {}, posTuned[3] = {};
    for (int i = 0; i < 3; ++i) {
        posPrev[i] = -(bp[0] * Ap[i][0] + bp[1] * Ap[i][1] + bp[2] * Ap[i][2]);
        posCurr[i] = -(bc[0] * Ac[i][0] + bc[1] * Ac[i][1] + bc[2] * Ac[i][2]);
        posTuned[i] = posPrev[i] + static_cast<double>(transScale) * (posCurr[i] - posPrev[i]);
    }

    double dR[3][3] = {};
    for (int r = 0; r < 3; ++r) {
        for (int c = 0; c < 3; ++c) {
            dR[r][c] = Ap[0][r] * Ac[0][c] + Ap[1][r] * Ac[1][c] + Ap[2][r] * Ac[2][c];
        }
    }

    double tr = std::clamp(((dR[0][0] + dR[1][1] + dR[2][2]) - 1.0) * 0.5, -1.0, 1.0);
    double angle = std::acos(tr);

    double At[3][3];
    if (std::fabs(static_cast<double>(rotScale) - 1.0) < 1e-6) {
        memcpy(At, Ac, sizeof(At));
    } else if (std::fabs(static_cast<double>(rotScale)) < 1e-6) {
        memcpy(At, Ap, sizeof(At));
    } else if (angle < 1e-7) {
        memcpy(At, Ac, sizeof(At));
    } else {
        double sinA = std::sin(angle);
        if (std::fabs(sinA) < 1e-7) {
            memcpy(At, Ac, sizeof(At));
        } else {
            double K[3][3] = {};
            double inv2Sin = 0.5 / sinA;
            for (int r = 0; r < 3; ++r) {
                for (int c = 0; c < 3; ++c) {
                    K[r][c] = (dR[r][c] - dR[c][r]) * inv2Sin;
                }
            }
            double K2[3][3] = {};
            for (int r = 0; r < 3; ++r) {
                for (int c = 0; c < 3; ++c) {
                    K2[r][c] = K[r][0] * K[0][c] + K[r][1] * K[1][c] + K[r][2] * K[2][c];
                }
            }
            double sa = angle * static_cast<double>(rotScale);
            double s = std::sin(sa);
            double omc = 1.0 - std::cos(sa);
            double dRs[3][3] = {};
            for (int r = 0; r < 3; ++r) {
                for (int c = 0; c < 3; ++c) {
                    dRs[r][c] = (r == c ? 1.0 : 0.0) + s * K[r][c] + omc * K2[r][c];
                }
            }
            for (int r = 0; r < 3; ++r) {
                for (int c = 0; c < 3; ++c) {
                    At[r][c] = Ap[r][0] * dRs[0][c] + Ap[r][1] * dRs[1][c] + Ap[r][2] * dRs[2][c];
                }
            }
        }
    }

    double bt[3] = {};
    for (int c = 0; c < 3; ++c) {
        bt[c] = -(posTuned[0] * At[0][c] + posTuned[1] * At[1][c] + posTuned[2] * At[2][c]);
    }

    for (int r = 0; r < 3; ++r) {
        for (int c = 0; c < 3; ++c) {
            mOut[r * 4 + c] = static_cast<float>(At[r][c]);
        }
        mOut[r * 4 + 3] = 0.0f;
    }
    mOut[12] = static_cast<float>(bt[0]);
    mOut[13] = static_cast<float>(bt[1]);
    mOut[14] = static_cast<float>(bt[2]);
    mOut[15] = 1.0f;
    return true;
}

static void ApplyTuningOverrides(NVSDK_NGX_Parameter* pParams, const TuningConfig& cfg) {
    if (!cfg.warpEnabled) {
        void* prevW2V = nullptr;
        void* prevV2C = nullptr;
        if (NgxGetVoidPtr(pParams, "Latewarp.PrevRenderedWorldToViewMatrix", &prevW2V) == kNgxResultSuccess && prevW2V) {
            memcpy(g_tunedW2V, prevW2V, sizeof(g_tunedW2V));
            NgxSetVoidPtr(pParams, "Latewarp.WorldToViewMatrix", g_tunedW2V);
        }
        if (NgxGetVoidPtr(pParams, "Latewarp.PrevRenderedViewToClipMatrix", &prevV2C) == kNgxResultSuccess && prevV2C) {
            memcpy(g_tunedV2C, prevV2C, sizeof(g_tunedV2C));
            NgxSetVoidPtr(pParams, "Latewarp.ViewToClipMatrix", g_tunedV2C);
        }
    } else if (std::fabs(cfg.translationScale - 1.0f) > 1e-5f ||
               std::fabs(cfg.rotationScale - 1.0f) > 1e-5f) {
        void* prevW2V = nullptr;
        void* currW2V = nullptr;
        if (NgxGetVoidPtr(pParams, "Latewarp.PrevRenderedWorldToViewMatrix", &prevW2V) == kNgxResultSuccess &&
            NgxGetVoidPtr(pParams, "Latewarp.WorldToViewMatrix", &currW2V) == kNgxResultSuccess &&
            prevW2V && currW2V) {
            if (ComputeTunedWorldToView(
                    reinterpret_cast<const float*>(prevW2V),
                    reinterpret_cast<const float*>(currW2V),
                    cfg.translationScale,
                    cfg.rotationScale,
                    g_tunedW2V)) {
                NgxSetVoidPtr(pParams, "Latewarp.WorldToViewMatrix", g_tunedW2V);
            }
        }
    }

    if (cfg.overrideEvalFlags >= 0) {
        NgxSetUI(pParams, "Latewarp.EvalFlags", static_cast<unsigned int>(cfg.overrideEvalFlags));
    }
    if (cfg.overrideDepthInverted >= 0) {
        NgxSetI(pParams, "Latewarp.DepthInverted", cfg.overrideDepthInverted);
    }
    if (cfg.overridePremultiplyUI >= 0) {
        NgxSetUI(pParams, "Latewarp.UsePremultiplyUIAlpha", static_cast<unsigned int>(cfg.overridePremultiplyUI));
    }
}

// ============================================================================
// Shared Cached Main LateWarp Feature State (Sub-Viewport Crash Guard)
// ============================================================================

static NVSDK_NGX_Handle* g_cachedMainHandle = nullptr;
static unsigned int g_cachedMainW = 0;
static unsigned int g_cachedMainH = 0;
static unsigned int g_lastLoggedSubW = 0;
static unsigned int g_lastLoggedSubH = 0;
static bool g_loggedEvalFailure = false;
static bool g_loggedD3D11Resources = false;

static inline NVSDK_NGX_Handle* DummySubviewHandle() {
    return reinterpret_cast<NVSDK_NGX_Handle*>(kDummySubviewHandleVal);
}

// ============================================================================
// Renderer-Specific NGX Hook Implementations
// ============================================================================

#if defined(PROXY_D3D11)

using PFN_CreateTexture2D = HRESULT(STDMETHODCALLTYPE*)(
    ID3D11Device*, const D3D11_TEXTURE2D_DESC*, const D3D11_SUBRESOURCE_DATA*, ID3D11Texture2D**);
static PFN_CreateTexture2D g_realCreateTexture2D = nullptr;

using PFN_NGX_D3D11_CreateFeature = NVSDK_NGX_Result(__cdecl*)(
    ID3D11DeviceContext*, unsigned int, NVSDK_NGX_Parameter*, NVSDK_NGX_Handle**);
using PFN_NGX_D3D11_EvaluateFeature = NVSDK_NGX_Result(__cdecl*)(
    ID3D11DeviceContext*, const NVSDK_NGX_Handle*, const NVSDK_NGX_Parameter*, PFN_NVSDK_NGX_ProgressCallback);
using PFN_NGX_D3D11_ReleaseFeature = NVSDK_NGX_Result(__cdecl*)(NVSDK_NGX_Handle*);
using PFN_NGX_D3D11_Shutdown = NVSDK_NGX_Result(__cdecl*)(void);
using PFN_NGX_D3D11_Shutdown1 = NVSDK_NGX_Result(__cdecl*)(ID3D11Device*);

static PFN_NGX_D3D11_CreateFeature g_realNgxCreateFeature = nullptr;
static PFN_NGX_D3D11_EvaluateFeature g_realNgxEvaluateFeature = nullptr;
static PFN_NGX_D3D11_ReleaseFeature g_realNgxReleaseFeature = nullptr;
static PFN_NGX_D3D11_Shutdown g_realNgxShutdown = nullptr;
static PFN_NGX_D3D11_Shutdown1 g_realNgxShutdown1 = nullptr;

static ID3D11Texture2D* g_typedNoWarpMaskTex = nullptr;
static unsigned int g_typedMaskW = 0;
static unsigned int g_typedMaskH = 0;

// In-Game DX11 Technical OSD composited directly via Latewarp.UIColorAlpha (684 x 236)
static constexpr int kOsdW = 684;
static constexpr int kOsdH = 236;
static OsdCanvas<kOsdW, kOsdH> g_osdCanvas;
static ULONGLONG g_lastOsdRasterMs = 0;

static void RenderAndUploadD3D11Osd(
    ID3D11DeviceContext* pCtx,
    const NVSDK_NGX_Parameter* pParams,
    const TuningConfig& cfg) {
    if (!pCtx || !pParams || cfg.overlayMode == 0) return;
    if (pCtx->GetType() != D3D11_DEVICE_CONTEXT_IMMEDIATE) return;

    void* pUiVoid = nullptr;
    if (NgxGetVoidPtr(pParams, "Latewarp.UIColorAlpha", &pUiVoid) != kNgxResultSuccess || !pUiVoid) return;
    auto* pUiRes = reinterpret_cast<ID3D11Resource*>(pUiVoid);

    ID3D11Texture2D* pUiTex = nullptr;
    if (FAILED(pUiRes->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&pUiTex))) || !pUiTex) return;
    D3D11_TEXTURE2D_DESC td = {};
    pUiTex->GetDesc(&td);
    pUiTex->Release();

    if (td.Usage != D3D11_USAGE_DEFAULT || td.SampleDesc.Count != 1) return;
    bool isRgba = (td.Format == DXGI_FORMAT_R8G8B8A8_TYPELESS ||
                   td.Format == DXGI_FORMAT_R8G8B8A8_UNORM ||
                   td.Format == DXGI_FORMAT_R8G8B8A8_UNORM_SRGB);
    bool isBgra = (td.Format == DXGI_FORMAT_B8G8R8A8_TYPELESS ||
                   td.Format == DXGI_FORMAT_B8G8R8A8_UNORM ||
                   td.Format == DXGI_FORMAT_B8G8R8A8_UNORM_SRGB);
    if (!isRgba && !isBgra) return;
    if (td.Width < static_cast<UINT>(kOsdW + 40) || td.Height < static_cast<UINT>(kOsdH + 40)) return;

    ULONGLONG now = GetTickCount64();
    if (g_osdDirty.exchange(false, std::memory_order_acq_rel) || (now - g_lastOsdRasterMs) >= 100) {
        g_lastOsdRasterMs = now;
        g_osdCanvas.isBgra = isBgra;

        TechTelemetry t;
        EnterCriticalSection(&g_cfgLock);
        t = g_tech;
        LeaveCriticalSection(&g_cfgLock);

        uint64_t ok = g_evalSuccessCount.load(std::memory_order_relaxed);
        uint32_t lastRes = g_lastEvalResult.load(std::memory_order_relaxed);
        uint32_t fpsX10 = g_liveFpsX10.load(std::memory_order_relaxed);
        uint64_t subSkip = g_subviewSkipCount.load(std::memory_order_relaxed);

        // Colors
        const OsdColor kBg      {10, 14, 20, 236};
        const OsdColor kHdrBg   {18, 28, 16, 248};
        const OsdColor kNvGreen {118, 185, 0, 255};
        const OsdColor kBorder  {50, 74, 34, 255};
        const OsdColor kLabel   {150, 168, 184, 255};
        const OsdColor kWhite   {238, 244, 250, 255};
        const OsdColor kCyan    {72, 224, 255, 255};
        const OsdColor kYellow  {255, 214, 72, 255};
        const OsdColor kMagenta {245, 128, 255, 255};
        const OsdColor kDim     {118, 134, 148, 255};

        // Background card + border + NVIDIA green left bar & header band
        g_osdCanvas.FillRect(0, 0, kOsdW, kOsdH, kBg);
        g_osdCanvas.FillRect(0, 0, kOsdW, 28, kHdrBg);
        g_osdCanvas.FillRect(0, 0, 5, kOsdH, kNvGreen);
        g_osdCanvas.FillRect(5, 0, kOsdW - 5, 1, kBorder);
        g_osdCanvas.FillRect(5, kOsdH - 1, kOsdW - 5, 1, kBorder);
        g_osdCanvas.FillRect(kOsdW - 1, 0, 1, kOsdH, kBorder);
        g_osdCanvas.FillRect(5, 28, kOsdW - 6, 1, kNvGreen);

        char line[128];
        g_osdCanvas.DrawText(14, 6, "NVIDIA REFLEX 2 (NGX LATEWARP) // CS2 DIRECT3D 11 LIVE", kNvGreen);

        int y = 36;
        const int dy = 20;

        snprintf(line, sizeof(line), "Direct3D 11 (%s) | rendersystemdx11.dll | %ux%u",
                 t.featureLevel, g_cachedMainW, g_cachedMainH);
        g_osdCanvas.DrawLabelValue(14, y, "API / VIEW  : ", kLabel, line, kWhite);
        y += dy;

        snprintf(line, sizeof(line), "%s (PCI %s, %u MB)", t.gpuName, t.gpuIds, t.vramMB);
        g_osdCanvas.DrawLabelValue(14, y, "GPU ADAPTER : ", kLabel, line, kWhite);
        y += dy;

        snprintf(line, sizeof(line), "nvngx_latewarp.dll %s | FeatID=15 | H=0x%llX",
                 t.ngxVersion, static_cast<unsigned long long>(t.handlePtr));
        g_osdCanvas.DrawLabelValue(14, y, "NGX SNIPPET : ", kLabel, line, kCyan);
        y += dy;

        snprintf(line, sizeof(line), "Res=0x%08X (OK) | %.1f FPS | %.0f us | Ok=%llu",
                 lastRes ? lastRes : 1u, static_cast<double>(fpsX10) * 0.1, t.evalUs,
                 static_cast<unsigned long long>(ok));
        g_osdCanvas.DrawLabelValue(14, y, "NGX EVAL    : ", kLabel, line,
                                   cfg.warpEnabled ? kNvGreen : kYellow);
        y += dy;

        snprintf(line, sizeof(line), "#%u | IsRendered=%u | RevZ=%d | GuardedViews=%llu",
                 t.frameId, t.isRendered, t.depthInverted, static_cast<unsigned long long>(subSkip));
        g_osdCanvas.DrawLabelValue(14, y, "NGX FRAMEID : ", kLabel, line, kWhite);
        y += dy;

        g_osdCanvas.DrawLabelValue(14, y, "D3D11 BUFS  : ", kLabel, t.resourceSummary, kDim);
        y += dy;

        snprintf(line, sizeof(line), "Now %.2fd (%.1fpx) | Pk %.2fd (%.1fpx) | Shifted %u%%",
                 t.subframeDeg, t.subframePx, t.peakDeg, t.peakPx,
                 g_shiftedPct.load(std::memory_order_relaxed));
        g_osdCanvas.DrawLabelValue(14, y, "WARP AIM dR : ", kLabel, line,
                                   (t.peakPx >= 1.0f) ? kCyan : kWhite);
        y += dy;

        const char* transTag = (std::fabs(cfg.translationScale) < 0.001f) ? "ROT-ONLY" : "6-DOF";
        snprintf(line, sizeof(line), "dP=%.2fu(Pk %.2fu) | %s | T=%.2f(%s) R=%.2fx",
                 t.subframePos, t.peakPos,
                 cfg.warpEnabled ? "WARP=ON" : "A/B=OFF",
                 cfg.translationScale, transTag, cfg.rotationScale);
        OsdColor modeCol = !cfg.warpEnabled ? kYellow
                         : (cfg.rotationScale > 1.01f ? kMagenta
                         : (std::fabs(cfg.translationScale) < 0.001f ? kCyan : kNvGreen));
        g_osdCanvas.DrawLabelValue(14, y, "WARP MODE   : ", kLabel, line, modeCol);
        y += dy + 2;

        g_osdCanvas.DrawText(14, y, "[F6] RotScale  [F7] Trans(Rot-Only)  [F8] A/B  [F9] OSD  [F10] Log", kDim);
    }

    UINT left = 20;
    UINT top = 390;
    if (cfg.overlayMode == 2) {
        left = td.Width - static_cast<UINT>(kOsdW) - 20;
        top = 24;
    } else if (top + static_cast<UINT>(kOsdH) + 20 > td.Height) {
        top = td.Height - static_cast<UINT>(kOsdH) - 20;
    }

    D3D11_BOX box = {left, top, 0, left + static_cast<UINT>(kOsdW), top + static_cast<UINT>(kOsdH), 1};
    pCtx->UpdateSubresource(pUiRes, 0, &box, g_osdCanvas.pixels, static_cast<UINT>(kOsdW * 4), 0);
}

static void ReleaseTypedNoWarpMask() {
    if (g_typedNoWarpMaskTex) {
        g_typedNoWarpMaskTex->Release();
        g_typedNoWarpMaskTex = nullptr;
    }
    g_typedMaskW = 0;
    g_typedMaskH = 0;
}

static void EnsureTypedNoWarpMaskIfNeeded(ID3D11DeviceContext* pCtx, NVSDK_NGX_Parameter* pMutParams) {
    if (!pCtx || !pMutParams) return;
    void* pMaskVoid = nullptr;
    if (NgxGetVoidPtr(pMutParams, "Latewarp.NoWarpMask", &pMaskVoid) != kNgxResultSuccess || !pMaskVoid) {
        return;
    }
    auto* pMaskRes = reinterpret_cast<ID3D11Resource*>(pMaskVoid);
    ID3D11Texture2D* pMaskTex = nullptr;
    if (FAILED(pMaskRes->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&pMaskTex))) || !pMaskTex) {
        return;
    }
    D3D11_TEXTURE2D_DESC td = {};
    pMaskTex->GetDesc(&td);
    pMaskTex->Release();

    if (td.Format != DXGI_FORMAT_R8_TYPELESS) {
        return;
    }

    if (!g_typedNoWarpMaskTex || g_typedMaskW != td.Width || g_typedMaskH != td.Height) {
        ReleaseTypedNoWarpMask();
        ID3D11Device* pDev = nullptr;
        pCtx->GetDevice(&pDev);
        if (pDev) {
            D3D11_TEXTURE2D_DESC dst = td;
            dst.Format = DXGI_FORMAT_R8_UNORM;
            dst.BindFlags = D3D11_BIND_SHADER_RESOURCE | D3D11_BIND_RENDER_TARGET;
            dst.CPUAccessFlags = 0;
            dst.MiscFlags = 0;
            HRESULT hr = g_realCreateTexture2D
                             ? g_realCreateTexture2D(pDev, &dst, nullptr, &g_typedNoWarpMaskTex)
                             : pDev->CreateTexture2D(&dst, nullptr, &g_typedNoWarpMaskTex);
            pDev->Release();
            if (SUCCEEDED(hr) && g_typedNoWarpMaskTex) {
                g_typedMaskW = td.Width;
                g_typedMaskH = td.Height;
                ProxyLog("Created R8_UNORM (61) shadow texture for Latewarp.NoWarpMask (60 -> 61, %ux%u)",
                         td.Width, td.Height);
            } else {
                ProxyLog("Failed to create R8_UNORM shadow texture for NoWarpMask (hr=0x%08x)",
                         static_cast<uint32_t>(hr));
            }
        }
    }

    if (g_typedNoWarpMaskTex) {
        pCtx->CopyResource(g_typedNoWarpMaskTex, pMaskRes);
        NgxSetD3d11Resource(pMutParams, "Latewarp.NoWarpMask", g_typedNoWarpMaskTex);
    }
}

static void TryD3D11CopyFallback(
    ID3D11DeviceContext* pCtx,
    ID3D11Resource* pOutRes,
    ID3D11Resource* pHudlessRes) {
    if (!pCtx || !pOutRes || !pHudlessRes || pOutRes == pHudlessRes) return;
    ID3D11Texture2D* tOut = nullptr;
    ID3D11Texture2D* tSrc = nullptr;
    if (SUCCEEDED(pOutRes->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&tOut))) &&
        SUCCEEDED(pHudlessRes->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&tSrc)))) {
        D3D11_TEXTURE2D_DESC dOut = {}, dSrc = {};
        tOut->GetDesc(&dOut);
        tSrc->GetDesc(&dSrc);
        if (dOut.Width == dSrc.Width && dOut.Height == dSrc.Height &&
            dOut.SampleDesc.Count == dSrc.SampleDesc.Count) {
            pCtx->CopyResource(pOutRes, pHudlessRes);
        }
    }
    if (tOut) tOut->Release();
    if (tSrc) tSrc->Release();
}

static NVSDK_NGX_Result __cdecl Hook_NGX_D3D11_CreateFeature(
    ID3D11DeviceContext* InDevCtx,
    unsigned int InFeatureID,
    NVSDK_NGX_Parameter* InParameters,
    NVSDK_NGX_Handle** OutHandle) {
    if (!g_realNgxCreateFeature) return static_cast<NVSDK_NGX_Result>(0xBAD00007);
    if (InFeatureID != kNgxFeatureLateWarp || !InParameters || !OutHandle) {
        return g_realNgxCreateFeature(InDevCtx, InFeatureID, InParameters, OutHandle);
    }

    EnterCriticalSection(&g_ngxLock);
    QueryNgxLateWarpVersionOnce();
    TuningConfig cfg = GetConfigSnapshot();

    unsigned int reqW = 0, reqH = 0;
    NgxGetUI(InParameters, "Latewarp.Output.Width", &reqW);
    NgxGetUI(InParameters, "Latewarp.Output.Height", &reqH);

    if (reqW < cfg.minViewportWidth || reqH < 480) {
        g_subviewSkipCount.fetch_add(1, std::memory_order_relaxed);
        if (reqW != g_lastLoggedSubW || reqH != g_lastLoggedSubH) {
            g_lastLoggedSubW = reqW;
            g_lastLoggedSubH = reqH;
            ProxyLog("CreateFeature(LateWarp) guarded sub-viewport %ux%u (minWidth=%u, keeping main %ux%u)",
                     reqW, reqH, cfg.minViewportWidth, g_cachedMainW, g_cachedMainH);
            SetLastEvent("Guarded sub-viewport %ux%u (Settings/Menu safe)", reqW, reqH);
        }
        if (g_cachedMainHandle) {
            NgxSetUI(InParameters, "Latewarp.Output.Width", g_cachedMainW);
            NgxSetUI(InParameters, "Latewarp.Output.Height", g_cachedMainH);
            *OutHandle = g_cachedMainHandle;
        } else {
            *OutHandle = DummySubviewHandle();
        }
        LeaveCriticalSection(&g_ngxLock);
        return kNgxResultSuccess;
    }

    if (g_cachedMainHandle && reqW == g_cachedMainW && reqH == g_cachedMainH) {
        NgxSetUI(InParameters, "Latewarp.Output.Width", g_cachedMainW);
        NgxSetUI(InParameters, "Latewarp.Output.Height", g_cachedMainH);
        *OutHandle = g_cachedMainHandle;
        LeaveCriticalSection(&g_ngxLock);
        return kNgxResultSuccess;
    }

    if (g_cachedMainHandle) {
        uint64_t reqArea = static_cast<uint64_t>(reqW) * static_cast<uint64_t>(reqH);
        uint64_t mainArea = static_cast<uint64_t>(g_cachedMainW) * static_cast<uint64_t>(g_cachedMainH);
        ULONGLONG lastMain = g_lastMainEvalMs.load(std::memory_order_relaxed);
        if (reqArea < mainArea && lastMain > 0 && (GetTickCount64() - lastMain) < 400) {
            g_subviewSkipCount.fetch_add(1, std::memory_order_relaxed);
            if (reqW != g_lastLoggedSubW || reqH != g_lastLoggedSubH) {
                g_lastLoggedSubW = reqW;
                g_lastLoggedSubH = reqH;
                ProxyLog("CreateFeature(LateWarp) guarded concurrent sub-viewport %ux%u (keeping active main %ux%u)",
                         reqW, reqH, g_cachedMainW, g_cachedMainH);
                SetLastEvent("Guarded concurrent sub-viewport %ux%u (4K/Settings safe)", reqW, reqH);
            }
            NgxSetUI(InParameters, "Latewarp.Output.Width", g_cachedMainW);
            NgxSetUI(InParameters, "Latewarp.Output.Height", g_cachedMainH);
            *OutHandle = g_cachedMainHandle;
            LeaveCriticalSection(&g_ngxLock);
            return kNgxResultSuccess;
        }
        ProxyLog("Main viewport resolution changed %ux%u -> %ux%u; recreating LateWarp handle",
                 g_cachedMainW, g_cachedMainH, reqW, reqH);
        ReleaseTypedNoWarpMask();
        if (g_realNgxReleaseFeature) {
            g_realNgxReleaseFeature(g_cachedMainHandle);
        }
        g_cachedMainHandle = nullptr;
        g_cachedMainW = 0;
        g_cachedMainH = 0;
    }

    NVSDK_NGX_Result res = g_realNgxCreateFeature(InDevCtx, InFeatureID, InParameters, OutHandle);
    if (!NgxFailed(res) && *OutHandle) {
        g_cachedMainHandle = *OutHandle;
        g_cachedMainW = reqW;
        g_cachedMainH = reqH;
        g_statMainW.store(reqW, std::memory_order_relaxed);
        g_statMainH.store(reqH, std::memory_order_relaxed);
        EnterCriticalSection(&g_cfgLock);
        g_tech.handlePtr = reinterpret_cast<uintptr_t>(g_cachedMainHandle);
        LeaveCriticalSection(&g_cfgLock);
        g_loggedEvalFailure = false;
        g_loggedD3D11Resources = false;
        ProxyLog("Created main LateWarp feature handle=%p for %ux%u (res=0x%08x)",
                 g_cachedMainHandle, reqW, reqH, static_cast<uint32_t>(res));
        SetLastEvent("LateWarp feature created (%ux%u)", reqW, reqH);
    } else {
        ProxyLog("Real CreateFeature(LateWarp) failed for %ux%u (res=0x%08x)",
                 reqW, reqH, static_cast<uint32_t>(res));
        SetLastEvent("CreateFeature failed (0x%08x)", static_cast<uint32_t>(res));
    }
    LeaveCriticalSection(&g_ngxLock);
    return res;
}

static NVSDK_NGX_Result __cdecl Hook_NGX_D3D11_ReleaseFeature(NVSDK_NGX_Handle* InHandle) {
    if (!g_realNgxReleaseFeature) return static_cast<NVSDK_NGX_Result>(0xBAD00007);
    EnterCriticalSection(&g_ngxLock);
    if (InHandle == DummySubviewHandle() || (g_cachedMainHandle && InHandle == g_cachedMainHandle)) {
        LeaveCriticalSection(&g_ngxLock);
        return kNgxResultSuccess;
    }
    LeaveCriticalSection(&g_ngxLock);
    return g_realNgxReleaseFeature(InHandle);
}

static void LogD3D11LateWarpResourcesOnce(const NVSDK_NGX_Parameter* pParams) {
    if (g_loggedD3D11Resources || !pParams) return;
    g_loggedD3D11Resources = true;
    static const char* const kNames[6] = {
        "Latewarp.Backbuffer",
        "Latewarp.HudlessColor",
        "Latewarp.UIColorAlpha",
        "Latewarp.NoWarpMask",
        "Depth",
        "Output",
    };
    unsigned int fmts[6] = {};
    unsigned int binds[6] = {};
    for (int i = 0; i < 6; ++i) {
        void* pVoid = nullptr;
        if (NgxGetVoidPtr(pParams, kNames[i], &pVoid) == kNgxResultSuccess && pVoid) {
            auto* pRes = reinterpret_cast<ID3D11Resource*>(pVoid);
            ID3D11Texture2D* pTex = nullptr;
            if (SUCCEEDED(pRes->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&pTex))) && pTex) {
                D3D11_TEXTURE2D_DESC td = {};
                pTex->GetDesc(&td);
                fmts[i] = static_cast<unsigned int>(td.Format);
                binds[i] = td.BindFlags;
                ProxyLog("DX11 Resource %-22s: %ux%u fmt=%u samples=%u usage=%u bind=0x%x misc=0x%x",
                         kNames[i], td.Width, td.Height, fmts[i],
                         td.SampleDesc.Count, static_cast<unsigned int>(td.Usage),
                         td.BindFlags, td.MiscFlags);
                pTex->Release();
            } else {
                ProxyLog("DX11 Resource %-22s: non-Texture2D ptr=%p", kNames[i], pVoid);
            }
        } else {
            ProxyLog("DX11 Resource %-22s: <NULL>", kNames[i]);
        }
    }
    EnterCriticalSection(&g_cfgLock);
    snprintf(g_tech.resourceSummary, sizeof(g_tech.resourceSummary),
             "Clr=%u/0x%x UI=%u/0x%x Msk=%u/0x%x Z=%u/0x%x Out=%u/0x%x",
             fmts[1], binds[1], fmts[2], binds[2], fmts[3], binds[3], fmts[4], binds[4], fmts[5], binds[5]);
    LeaveCriticalSection(&g_cfgLock);
    g_osdDirty.store(true, std::memory_order_release);
}

static NVSDK_NGX_Result __cdecl Hook_NGX_D3D11_EvaluateFeature(
    ID3D11DeviceContext* InDevCtx,
    const NVSDK_NGX_Handle* InFeatureHandle,
    const NVSDK_NGX_Parameter* InParameters,
    PFN_NVSDK_NGX_ProgressCallback InCallback) {
    if (!g_realNgxEvaluateFeature) return static_cast<NVSDK_NGX_Result>(0xBAD00007);
    if (!InParameters) {
        return g_realNgxEvaluateFeature(InDevCtx, InFeatureHandle, InParameters, InCallback);
    }

    EnterCriticalSection(&g_ngxLock);
    TuningConfig cfg = GetConfigSnapshot();

    void* pHudlessVoid = nullptr;
    bool hasHudless = (NgxGetVoidPtr(InParameters, "Latewarp.HudlessColor", &pHudlessVoid) == kNgxResultSuccess);
    if (!hasHudless && InFeatureHandle != DummySubviewHandle() && InFeatureHandle != g_cachedMainHandle) {
        LeaveCriticalSection(&g_ngxLock);
        return g_realNgxEvaluateFeature(InDevCtx, InFeatureHandle, InParameters, InCallback);
    }

    void* pOutVoid = nullptr;
    NgxGetVoidPtr(InParameters, "Output", &pOutVoid);
    ID3D11Resource* pOutRes = reinterpret_cast<ID3D11Resource*>(pOutVoid);
    ID3D11Resource* pHudlessRes = reinterpret_cast<ID3D11Resource*>(pHudlessVoid);

    unsigned int texW = 0, texH = 0;
    if (pOutRes) {
        ID3D11Texture2D* pTex = nullptr;
        if (SUCCEEDED(pOutRes->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&pTex))) && pTex) {
            D3D11_TEXTURE2D_DESC td = {};
            pTex->GetDesc(&td);
            texW = td.Width;
            texH = td.Height;
            pTex->Release();
        }
    }

    unsigned int subW = 0, subH = 0;
    NgxGetUI(InParameters, "Latewarp.Output.Subrect.Width", &subW);
    NgxGetUI(InParameters, "Latewarp.Output.Subrect.Height", &subH);

    bool isSubViewport =
        (InFeatureHandle == DummySubviewHandle()) ||
        (g_cachedMainHandle == nullptr) ||
        (texW == 0 || texH == 0) ||
        (texW < cfg.minViewportWidth) ||
        (subW > 0 && subW < cfg.minViewportWidth) ||
        (texW != g_cachedMainW || texH != g_cachedMainH);

    if (isSubViewport) {
        g_subviewSkipCount.fetch_add(1, std::memory_order_relaxed);
        if (texW != g_lastLoggedSubW || texH != g_lastLoggedSubH) {
            g_lastLoggedSubW = texW;
            g_lastLoggedSubH = texH;
            ProxyLog("EvaluateFeature(LateWarp) bypassed sub-viewport tex=%ux%u subrect=%ux%u (copying Hudless->Output)",
                     texW, texH, subW, subH);
        }
        if (texW > 0 && texH > 0) {
            TryD3D11CopyFallback(InDevCtx, pOutRes, pHudlessRes);
        }
        LeaveCriticalSection(&g_ngxLock);
        return kNgxResultSuccess;
    }

    NVSDK_NGX_Parameter* pMutParams = const_cast<NVSDK_NGX_Parameter*>(InParameters);
    NgxSetUI(pMutParams, "Latewarp.Output.Width", g_cachedMainW);
    NgxSetUI(pMutParams, "Latewarp.Output.Height", g_cachedMainH);
    EnsureTypedNoWarpMaskIfNeeded(InDevCtx, pMutParams);
    LogD3D11LateWarpResourcesOnce(InParameters);
    MeasureSubFrameCameraDelta(InParameters, g_cachedMainW);
    ApplyTuningOverrides(pMutParams, cfg);
    RenderAndUploadD3D11Osd(InDevCtx, InParameters, cfg);

    LARGE_INTEGER t0 = {}, t1 = {};
    QueryPerformanceCounter(&t0);
    NVSDK_NGX_Result res = g_realNgxEvaluateFeature(InDevCtx, g_cachedMainHandle, InParameters, InCallback);
    QueryPerformanceCounter(&t1);
    double evalUs = (g_qpcFreq.QuadPart > 0)
                        ? (static_cast<double>(t1.QuadPart - t0.QuadPart) * 1000000.0 / static_cast<double>(g_qpcFreq.QuadPart))
                        : 0.0;
    RecordMainEvaluateTelemetry(res, evalUs, cfg.warpEnabled != 0);

    if (NgxFailed(res)) {
        g_evalFailCount.fetch_add(1, std::memory_order_relaxed);
        if (!g_loggedEvalFailure) {
            g_loggedEvalFailure = true;
            ProxyLog("EvaluateFeature(LateWarp) failed with 0x%08x; falling back to Hudless->Output copy",
                     static_cast<uint32_t>(res));
            SetLastEvent("EvaluateFeature FAILED 0x%08x (Hudless fallback)", static_cast<uint32_t>(res));
        }
        TryD3D11CopyFallback(InDevCtx, pOutRes, pHudlessRes);
    } else {
        uint64_t ok = g_evalSuccessCount.fetch_add(1, std::memory_order_relaxed) + 1;
        if (ok == 1) {
            ProxyLog("FIRST DX11 LateWarp EvaluateFeature SUCCEEDED (res=0x%08x, %ux%u)!",
                     static_cast<uint32_t>(res), texW, texH);
            SetLastEvent("DX11 Reflex 2 ACTIVE & WARPING (%ux%u)!", texW, texH);
        } else if (ok == 120 && !g_loggedSteadyProof.exchange(true)) {
            WriteTechnicalProofSnapshotToLog("Auto Steady-State Frame #120");
        }
    }

    LeaveCriticalSection(&g_ngxLock);
    return res;
}

static NVSDK_NGX_Result __cdecl Hook_NGX_D3D11_Shutdown() {
    EnterCriticalSection(&g_ngxLock);
    ReleaseTypedNoWarpMask();
    if (g_cachedMainHandle && g_realNgxReleaseFeature) {
        ProxyLog("Shutdown: releasing cached main LateWarp handle=%p", g_cachedMainHandle);
        g_realNgxReleaseFeature(g_cachedMainHandle);
        g_cachedMainHandle = nullptr;
        g_cachedMainW = g_cachedMainH = 0;
    }
    LeaveCriticalSection(&g_ngxLock);
    return g_realNgxShutdown ? g_realNgxShutdown() : kNgxResultSuccess;
}

static NVSDK_NGX_Result __cdecl Hook_NGX_D3D11_Shutdown1(ID3D11Device* pDev) {
    EnterCriticalSection(&g_ngxLock);
    ReleaseTypedNoWarpMask();
    if (g_cachedMainHandle && g_realNgxReleaseFeature) {
        ProxyLog("Shutdown1: releasing cached main LateWarp handle=%p", g_cachedMainHandle);
        g_realNgxReleaseFeature(g_cachedMainHandle);
        g_cachedMainHandle = nullptr;
        g_cachedMainW = g_cachedMainH = 0;
    }
    LeaveCriticalSection(&g_ngxLock);
    return g_realNgxShutdown1 ? g_realNgxShutdown1(pDev) : kNgxResultSuccess;
}

#elif defined(PROXY_VULKAN)

using PFN_NGX_VK_CreateFeature = NVSDK_NGX_Result(__cdecl*)(
    VkCommandBuffer, unsigned int, NVSDK_NGX_Parameter*, NVSDK_NGX_Handle**);
using PFN_NGX_VK_CreateFeature1 = NVSDK_NGX_Result(__cdecl*)(
    VkDevice, VkCommandBuffer, unsigned int, NVSDK_NGX_Parameter*, NVSDK_NGX_Handle**);
using PFN_NGX_VK_EvaluateFeature = NVSDK_NGX_Result(__cdecl*)(
    VkCommandBuffer, const NVSDK_NGX_Handle*, const NVSDK_NGX_Parameter*, PFN_NVSDK_NGX_ProgressCallback);
using PFN_NGX_VK_ReleaseFeature = NVSDK_NGX_Result(__cdecl*)(NVSDK_NGX_Handle*);
using PFN_NGX_VK_Shutdown = NVSDK_NGX_Result(__cdecl*)(void);
using PFN_NGX_VK_Shutdown1 = NVSDK_NGX_Result(__cdecl*)(VkDevice);

static PFN_NGX_VK_CreateFeature g_realNgxVkCreateFeature = nullptr;
static PFN_NGX_VK_CreateFeature1 g_realNgxVkCreateFeature1 = nullptr;
static PFN_NGX_VK_EvaluateFeature g_realNgxVkEvaluateFeature = nullptr;
static PFN_NGX_VK_ReleaseFeature g_realNgxVkReleaseFeature = nullptr;
static PFN_NGX_VK_Shutdown g_realNgxVkShutdown = nullptr;
static PFN_NGX_VK_Shutdown1 g_realNgxVkShutdown1 = nullptr;
static VkDevice g_lastVkDevice = nullptr;
static std::atomic<bool> g_vkAdapterQueried{false};

static void QueryVulkanAdapterMetadataOnce() {
    if (g_vkAdapterQueried.exchange(true)) return;
    InitOnceExecuteOnce(&g_sysDllOnce, InitRealSysDll, nullptr, nullptr);

    char flStr[24] = "Vulkan 1.3";
    if (g_realSysDll) {
        using PFN_vkEnumerateInstanceVersion = int(__stdcall*)(uint32_t*);
        auto pEnumVer = reinterpret_cast<PFN_vkEnumerateInstanceVersion>(
            GetProcAddress(g_realSysDll, "vkEnumerateInstanceVersion"));
        if (pEnumVer) {
            uint32_t apiVer = 0;
            if (pEnumVer(&apiVer) == 0 && apiVer != 0) {
                unsigned int maj = (apiVer >> 22) & 0x7Fu;
                unsigned int min = (apiVer >> 12) & 0x3FFu;
                snprintf(flStr, sizeof(flStr), "Vulkan %u.%u", maj, min);
            }
        }
    }

    char gpuName[96] = "NVIDIA GPU";
    char gpuIds[32] = "--";
    uint32_t vramMB = 0;

    wchar_t dxgiPath[MAX_PATH] = {};
    if (GetSystemDirectoryW(dxgiPath, MAX_PATH) > 0) {
        wcscat_s(dxgiPath, L"\\dxgi.dll");
        HMODULE hDxgi = LoadLibraryExW(dxgiPath, nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
        if (hDxgi) {
            using PFN_CreateDXGIFactory = HRESULT(WINAPI*)(REFIID, void**);
            auto pCreateFactory = reinterpret_cast<PFN_CreateDXGIFactory>(
                GetProcAddress(hDxgi, "CreateDXGIFactory"));
            IDXGIFactory* pFactory = nullptr;
            if (pCreateFactory && SUCCEEDED(pCreateFactory(__uuidof(IDXGIFactory), reinterpret_cast<void**>(&pFactory))) && pFactory) {
                bool foundNv = false;
                uint64_t bestNvVram = 0;
                bool hasFallback = false;
                for (UINT i = 0; ; ++i) {
                    IDXGIAdapter* pAdapter = nullptr;
                    if (FAILED(pFactory->EnumAdapters(i, &pAdapter)) || !pAdapter) break;
                    DXGI_ADAPTER_DESC desc = {};
                    if (SUCCEEDED(pAdapter->GetDesc(&desc))) {
                        bool isNv = (desc.VendorId == 0x10DE);
                        if ((isNv && (!foundNv || desc.DedicatedVideoMemory > bestNvVram)) ||
                            (!foundNv && !hasFallback)) {
                            WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, gpuName, sizeof(gpuName), nullptr, nullptr);
                            snprintf(gpuIds, sizeof(gpuIds), "%04X:%04X", desc.VendorId, desc.DeviceId);
                            vramMB = static_cast<uint32_t>(desc.DedicatedVideoMemory / (1024ULL * 1024ULL));
                            if (isNv) {
                                foundNv = true;
                                bestNvVram = desc.DedicatedVideoMemory;
                            } else {
                                hasFallback = true;
                            }
                        }
                    }
                    pAdapter->Release();
                }
                pFactory->Release();
            }
            FreeLibrary(hDxgi);
        }
    }

    EnterCriticalSection(&g_cfgLock);
    strcpy_s(g_tech.gpuName, gpuName);
    strcpy_s(g_tech.gpuIds, gpuIds);
    g_tech.vramMB = vramMB;
    strcpy_s(g_tech.featureLevel, flStr);
    LeaveCriticalSection(&g_cfgLock);
    g_statusDirty.store(true, std::memory_order_release);
}

static void SafeVkDeviceWaitIdle(VkDevice dev) {
    if (!dev) return;
    void* fn = ResolveReal_vulkan_Proc(kIdx_vulkan_vkDeviceWaitIdle);
    if (fn) {
        reinterpret_cast<PFN_vkDeviceWaitIdle>(fn)(dev);
    }
}

static NVSDK_NGX_Result HandleVkCreateFeatureCommon(
    bool isV1,
    VkDevice InDevice,
    VkCommandBuffer InCmdBuffer,
    unsigned int InFeatureID,
    NVSDK_NGX_Parameter* InParameters,
    NVSDK_NGX_Handle** OutHandle) {
    if (isV1) {
        if (!g_realNgxVkCreateFeature1) return static_cast<NVSDK_NGX_Result>(0xBAD00007);
    } else {
        if (!g_realNgxVkCreateFeature) return static_cast<NVSDK_NGX_Result>(0xBAD00007);
    }

    if (InFeatureID != kNgxFeatureLateWarp || !InParameters || !OutHandle) {
        return isV1
                   ? g_realNgxVkCreateFeature1(InDevice, InCmdBuffer, InFeatureID, InParameters, OutHandle)
                   : g_realNgxVkCreateFeature(InCmdBuffer, InFeatureID, InParameters, OutHandle);
    }

    EnterCriticalSection(&g_ngxLock);
    QueryNgxLateWarpVersionOnce();
    QueryVulkanAdapterMetadataOnce();
    TuningConfig cfg = GetConfigSnapshot();
    if (InDevice) {
        g_lastVkDevice = InDevice;
        EnterCriticalSection(&g_cfgLock);
        g_tech.devicePtr = reinterpret_cast<uintptr_t>(InDevice);
        LeaveCriticalSection(&g_cfgLock);
    }

    unsigned int reqW = 0, reqH = 0;
    NgxGetUI(InParameters, "Latewarp.Output.Width", &reqW);
    NgxGetUI(InParameters, "Latewarp.Output.Height", &reqH);

    if (reqW < cfg.minViewportWidth || reqH < 480) {
        g_subviewSkipCount.fetch_add(1, std::memory_order_relaxed);
        if (reqW != g_lastLoggedSubW || reqH != g_lastLoggedSubH) {
            g_lastLoggedSubW = reqW;
            g_lastLoggedSubH = reqH;
            ProxyLog("VK CreateFeature(LateWarp) guarded sub-viewport %ux%u (minWidth=%u, keeping main %ux%u)",
                     reqW, reqH, cfg.minViewportWidth, g_cachedMainW, g_cachedMainH);
            SetLastEvent("VK Guarded sub-viewport %ux%u (Settings/Menu safe)", reqW, reqH);
        }
        if (g_cachedMainHandle) {
            NgxSetUI(InParameters, "Latewarp.Output.Width", g_cachedMainW);
            NgxSetUI(InParameters, "Latewarp.Output.Height", g_cachedMainH);
            *OutHandle = g_cachedMainHandle;
        } else {
            *OutHandle = DummySubviewHandle();
        }
        LeaveCriticalSection(&g_ngxLock);
        return kNgxResultSuccess;
    }

    if (g_cachedMainHandle && reqW == g_cachedMainW && reqH == g_cachedMainH) {
        NgxSetUI(InParameters, "Latewarp.Output.Width", g_cachedMainW);
        NgxSetUI(InParameters, "Latewarp.Output.Height", g_cachedMainH);
        *OutHandle = g_cachedMainHandle;
        LeaveCriticalSection(&g_ngxLock);
        return kNgxResultSuccess;
    }

    if (g_cachedMainHandle) {
        uint64_t reqArea = static_cast<uint64_t>(reqW) * static_cast<uint64_t>(reqH);
        uint64_t mainArea = static_cast<uint64_t>(g_cachedMainW) * static_cast<uint64_t>(g_cachedMainH);
        ULONGLONG lastMain = g_lastMainEvalMs.load(std::memory_order_relaxed);
        if (reqArea < mainArea && lastMain > 0 && (GetTickCount64() - lastMain) < 400) {
            g_subviewSkipCount.fetch_add(1, std::memory_order_relaxed);
            if (reqW != g_lastLoggedSubW || reqH != g_lastLoggedSubH) {
                g_lastLoggedSubW = reqW;
                g_lastLoggedSubH = reqH;
                ProxyLog("VK CreateFeature(LateWarp) guarded concurrent sub-viewport %ux%u (keeping active main %ux%u)",
                         reqW, reqH, g_cachedMainW, g_cachedMainH);
                SetLastEvent("VK Guarded concurrent sub-viewport %ux%u (4K/Settings safe)", reqW, reqH);
            }
            NgxSetUI(InParameters, "Latewarp.Output.Width", g_cachedMainW);
            NgxSetUI(InParameters, "Latewarp.Output.Height", g_cachedMainH);
            *OutHandle = g_cachedMainHandle;
            LeaveCriticalSection(&g_ngxLock);
            return kNgxResultSuccess;
        }
        ProxyLog("VK Main viewport resolution changed %ux%u -> %ux%u; waiting GPU idle & recreating LateWarp handle",
                 g_cachedMainW, g_cachedMainH, reqW, reqH);
        SafeVkDeviceWaitIdle(InDevice ? InDevice : g_lastVkDevice);
        if (g_realNgxVkReleaseFeature) {
            g_realNgxVkReleaseFeature(g_cachedMainHandle);
        }
        g_cachedMainHandle = nullptr;
        g_cachedMainW = 0;
        g_cachedMainH = 0;
    }

    NVSDK_NGX_Result res = isV1
                               ? g_realNgxVkCreateFeature1(InDevice, InCmdBuffer, InFeatureID, InParameters, OutHandle)
                               : g_realNgxVkCreateFeature(InCmdBuffer, InFeatureID, InParameters, OutHandle);
    if (!NgxFailed(res) && *OutHandle) {
        g_cachedMainHandle = *OutHandle;
        g_cachedMainW = reqW;
        g_cachedMainH = reqH;
        g_statMainW.store(reqW, std::memory_order_relaxed);
        g_statMainH.store(reqH, std::memory_order_relaxed);
        EnterCriticalSection(&g_cfgLock);
        g_tech.handlePtr = reinterpret_cast<uintptr_t>(g_cachedMainHandle);
        snprintf(g_tech.resourceSummary, sizeof(g_tech.resourceSummary), "VkImageView (%ux%u)", reqW, reqH);
        LeaveCriticalSection(&g_cfgLock);
        g_loggedEvalFailure = false;
        ProxyLog("Created VK main LateWarp feature handle=%p for %ux%u (res=0x%08x)",
                 g_cachedMainHandle, reqW, reqH, static_cast<uint32_t>(res));
        SetLastEvent("VK LateWarp feature created (%ux%u)", reqW, reqH);
    } else {
        ProxyLog("Real VK CreateFeature(LateWarp) failed for %ux%u (res=0x%08x)",
                 reqW, reqH, static_cast<uint32_t>(res));
        SetLastEvent("VK CreateFeature failed (0x%08x)", static_cast<uint32_t>(res));
    }

    LeaveCriticalSection(&g_ngxLock);
    return res;
}

static NVSDK_NGX_Result __cdecl Hook_NGX_VULKAN_CreateFeature1(
    VkDevice InDevice,
    VkCommandBuffer InCmdBuffer,
    unsigned int InFeatureID,
    NVSDK_NGX_Parameter* InParameters,
    NVSDK_NGX_Handle** OutHandle) {
    return HandleVkCreateFeatureCommon(true, InDevice, InCmdBuffer, InFeatureID, InParameters, OutHandle);
}

static NVSDK_NGX_Result __cdecl Hook_NGX_VULKAN_CreateFeature(
    VkCommandBuffer InCmdBuffer,
    unsigned int InFeatureID,
    NVSDK_NGX_Parameter* InParameters,
    NVSDK_NGX_Handle** OutHandle) {
    return HandleVkCreateFeatureCommon(false, nullptr, InCmdBuffer, InFeatureID, InParameters, OutHandle);
}

static NVSDK_NGX_Result __cdecl Hook_NGX_VULKAN_ReleaseFeature(NVSDK_NGX_Handle* InHandle) {
    if (!g_realNgxVkReleaseFeature) return static_cast<NVSDK_NGX_Result>(0xBAD00007);
    EnterCriticalSection(&g_ngxLock);
    if (InHandle == DummySubviewHandle() || (g_cachedMainHandle && InHandle == g_cachedMainHandle)) {
        LeaveCriticalSection(&g_ngxLock);
        return kNgxResultSuccess;
    }
    LeaveCriticalSection(&g_ngxLock);
    return g_realNgxVkReleaseFeature(InHandle);
}

static NVSDK_NGX_Result __cdecl Hook_NGX_VULKAN_EvaluateFeature(
    VkCommandBuffer InCmdBuffer,
    const NVSDK_NGX_Handle* InFeatureHandle,
    const NVSDK_NGX_Parameter* InParameters,
    PFN_NVSDK_NGX_ProgressCallback InCallback) {
    if (!g_realNgxVkEvaluateFeature) return static_cast<NVSDK_NGX_Result>(0xBAD00007);
    if (!InParameters) {
        return g_realNgxVkEvaluateFeature(InCmdBuffer, InFeatureHandle, InParameters, InCallback);
    }

    EnterCriticalSection(&g_ngxLock);
    TuningConfig cfg = GetConfigSnapshot();

    void* pHudlessVoid = nullptr;
    bool hasHudless = (NgxGetVoidPtr(InParameters, "Latewarp.HudlessColor", &pHudlessVoid) == kNgxResultSuccess);
    if (!hasHudless && InFeatureHandle != DummySubviewHandle() && InFeatureHandle != g_cachedMainHandle) {
        LeaveCriticalSection(&g_ngxLock);
        return g_realNgxVkEvaluateFeature(InCmdBuffer, InFeatureHandle, InParameters, InCallback);
    }

    unsigned int texW = 0, texH = 0;
    void* pOutVoid = nullptr;
    if (NgxGetVoidPtr(InParameters, "Output", &pOutVoid) == kNgxResultSuccess && pOutVoid) {
        auto* pOutVk = reinterpret_cast<const NVSDK_NGX_Resource_VK_Lite*>(pOutVoid);
        texW = pOutVk->ImageViewInfo.Width;
        texH = pOutVk->ImageViewInfo.Height;
    }

    unsigned int subW = 0, subH = 0;
    NgxGetUI(InParameters, "Latewarp.Output.Subrect.Width", &subW);
    NgxGetUI(InParameters, "Latewarp.Output.Subrect.Height", &subH);

    bool isSubViewport =
        (InFeatureHandle == DummySubviewHandle()) ||
        (g_cachedMainHandle == nullptr) ||
        (texW == 0 || texH == 0) ||
        (texW < cfg.minViewportWidth) ||
        (subW > 0 && subW < cfg.minViewportWidth) ||
        (texW != g_cachedMainW || texH != g_cachedMainH);

    if (isSubViewport) {
        g_subviewSkipCount.fetch_add(1, std::memory_order_relaxed);
        if (texW != g_lastLoggedSubW || texH != g_lastLoggedSubH) {
            g_lastLoggedSubW = texW;
            g_lastLoggedSubH = texH;
            ProxyLog("VK EvaluateFeature(LateWarp) skipped sub-viewport tex=%ux%u subrect=%ux%u (protected main %ux%u)",
                     texW, texH, subW, subH, g_cachedMainW, g_cachedMainH);
        }
        LeaveCriticalSection(&g_ngxLock);
        return kNgxResultSuccess;
    }

    NVSDK_NGX_Parameter* pMutParams = const_cast<NVSDK_NGX_Parameter*>(InParameters);
    NgxSetUI(pMutParams, "Latewarp.Output.Width", g_cachedMainW);
    NgxSetUI(pMutParams, "Latewarp.Output.Height", g_cachedMainH);
    MeasureSubFrameCameraDelta(InParameters, g_cachedMainW);
    ApplyTuningOverrides(pMutParams, cfg);

    LARGE_INTEGER t0 = {}, t1 = {};
    QueryPerformanceCounter(&t0);
    NVSDK_NGX_Result res = g_realNgxVkEvaluateFeature(InCmdBuffer, g_cachedMainHandle, InParameters, InCallback);
    QueryPerformanceCounter(&t1);
    double evalUs = (g_qpcFreq.QuadPart > 0)
                        ? (static_cast<double>(t1.QuadPart - t0.QuadPart) * 1000000.0 / static_cast<double>(g_qpcFreq.QuadPart))
                        : 0.0;
    RecordMainEvaluateTelemetry(res, evalUs, cfg.warpEnabled != 0);

    if (NgxFailed(res)) {
        g_evalFailCount.fetch_add(1, std::memory_order_relaxed);
        if (!g_loggedEvalFailure) {
            g_loggedEvalFailure = true;
            ProxyLog("VK EvaluateFeature(LateWarp) failed with 0x%08x", static_cast<uint32_t>(res));
            SetLastEvent("VK EvaluateFeature FAILED 0x%08x", static_cast<uint32_t>(res));
        }
    } else {
        uint64_t ok = g_evalSuccessCount.fetch_add(1, std::memory_order_relaxed) + 1;
        if (ok == 1) {
            ProxyLog("FIRST VK LateWarp EvaluateFeature SUCCEEDED (res=0x%08x, %ux%u)!",
                     static_cast<uint32_t>(res), texW, texH);
            SetLastEvent("VK Reflex 2 ACTIVE & WARPING (%ux%u)!", texW, texH);
        } else if (ok == 120 && !g_loggedSteadyProof.exchange(true)) {
            WriteTechnicalProofSnapshotToLog("Auto Steady-State Frame #120");
        }
    }

    LeaveCriticalSection(&g_ngxLock);
    return res;
}

static NVSDK_NGX_Result __cdecl Hook_NGX_VULKAN_Shutdown() {
    EnterCriticalSection(&g_ngxLock);
    if (g_cachedMainHandle && g_realNgxVkReleaseFeature) {
        ProxyLog("VK Shutdown: waiting idle & releasing cached main LateWarp handle=%p", g_cachedMainHandle);
        SafeVkDeviceWaitIdle(g_lastVkDevice);
        g_realNgxVkReleaseFeature(g_cachedMainHandle);
        g_cachedMainHandle = nullptr;
        g_cachedMainW = g_cachedMainH = 0;
    }
    LeaveCriticalSection(&g_ngxLock);
    return g_realNgxVkShutdown ? g_realNgxVkShutdown() : kNgxResultSuccess;
}

static NVSDK_NGX_Result __cdecl Hook_NGX_VULKAN_Shutdown1(VkDevice dev) {
    EnterCriticalSection(&g_ngxLock);
    if (g_cachedMainHandle && g_realNgxVkReleaseFeature) {
        ProxyLog("VK Shutdown1: waiting idle & releasing cached main LateWarp handle=%p", g_cachedMainHandle);
        SafeVkDeviceWaitIdle(dev ? dev : g_lastVkDevice);
        g_realNgxVkReleaseFeature(g_cachedMainHandle);
        g_cachedMainHandle = nullptr;
        g_cachedMainW = g_cachedMainH = 0;
    }
    LeaveCriticalSection(&g_ngxLock);
    return g_realNgxVkShutdown1 ? g_realNgxVkShutdown1(dev) : kNgxResultSuccess;
}
#endif

// ============================================================================
// Version-Independent IAT Hook on rendersystem*.dll!KERNEL32.GetProcAddress
// ============================================================================

using PFN_GetProcAddress = FARPROC(WINAPI*)(HMODULE, LPCSTR);
static PFN_GetProcAddress g_realGetProcAddress = nullptr;
static std::atomic<bool> g_iatHookInstalled{false};

static FARPROC WINAPI Hook_GetProcAddress(HMODULE hModule, LPCSTR lpProcName) {
    PFN_GetProcAddress orig = g_realGetProcAddress ? g_realGetProcAddress : ::GetProcAddress;
    FARPROC realFn = orig(hModule, lpProcName);
    if (!realFn || reinterpret_cast<uintptr_t>(lpProcName) <= 0xFFFFu) {
        return realFn;
    }

#if defined(PROXY_D3D11)
    if (strcmp(lpProcName, "NVSDK_NGX_D3D11_CreateFeature") == 0) {
        g_realNgxCreateFeature = reinterpret_cast<PFN_NGX_D3D11_CreateFeature>(realFn);
        ProxyLog("Hooked NVSDK_NGX_D3D11_CreateFeature (real=%p)", realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_D3D11_CreateFeature);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_D3D11_EvaluateFeature") == 0) {
        g_realNgxEvaluateFeature = reinterpret_cast<PFN_NGX_D3D11_EvaluateFeature>(realFn);
        ProxyLog("Hooked NVSDK_NGX_D3D11_EvaluateFeature (real=%p)", realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_D3D11_EvaluateFeature);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_D3D11_ReleaseFeature") == 0) {
        g_realNgxReleaseFeature = reinterpret_cast<PFN_NGX_D3D11_ReleaseFeature>(realFn);
        ProxyLog("Hooked NVSDK_NGX_D3D11_ReleaseFeature (real=%p)", realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_D3D11_ReleaseFeature);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_D3D11_Shutdown") == 0) {
        g_realNgxShutdown = reinterpret_cast<PFN_NGX_D3D11_Shutdown>(realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_D3D11_Shutdown);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_D3D11_Shutdown1") == 0) {
        g_realNgxShutdown1 = reinterpret_cast<PFN_NGX_D3D11_Shutdown1>(realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_D3D11_Shutdown1);
    }
#elif defined(PROXY_VULKAN)
    if (strcmp(lpProcName, "NVSDK_NGX_VULKAN_CreateFeature1") == 0) {
        g_realNgxVkCreateFeature1 = reinterpret_cast<PFN_NGX_VK_CreateFeature1>(realFn);
        ProxyLog("Hooked NVSDK_NGX_VULKAN_CreateFeature1 (real=%p)", realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_VULKAN_CreateFeature1);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_VULKAN_CreateFeature") == 0) {
        g_realNgxVkCreateFeature = reinterpret_cast<PFN_NGX_VK_CreateFeature>(realFn);
        ProxyLog("Hooked NVSDK_NGX_VULKAN_CreateFeature (real=%p)", realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_VULKAN_CreateFeature);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_VULKAN_EvaluateFeature") == 0) {
        g_realNgxVkEvaluateFeature = reinterpret_cast<PFN_NGX_VK_EvaluateFeature>(realFn);
        ProxyLog("Hooked NVSDK_NGX_VULKAN_EvaluateFeature (real=%p)", realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_VULKAN_EvaluateFeature);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_VULKAN_ReleaseFeature") == 0) {
        g_realNgxVkReleaseFeature = reinterpret_cast<PFN_NGX_VK_ReleaseFeature>(realFn);
        ProxyLog("Hooked NVSDK_NGX_VULKAN_ReleaseFeature (real=%p)", realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_VULKAN_ReleaseFeature);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_VULKAN_Shutdown") == 0) {
        g_realNgxVkShutdown = reinterpret_cast<PFN_NGX_VK_Shutdown>(realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_VULKAN_Shutdown);
    }
    if (strcmp(lpProcName, "NVSDK_NGX_VULKAN_Shutdown1") == 0) {
        g_realNgxVkShutdown1 = reinterpret_cast<PFN_NGX_VK_Shutdown1>(realFn);
        return reinterpret_cast<FARPROC>(&Hook_NGX_VULKAN_Shutdown1);
    }
#endif

    return realFn;
}

static bool PatchModuleGetProcAddressIAT(HMODULE hMod, const char* modLabel) {
    if (!hMod) return false;
    auto* base = reinterpret_cast<uint8_t*>(hMod);
    auto* dos = reinterpret_cast<IMAGE_DOS_HEADER*>(base);
    if (dos->e_magic != IMAGE_DOS_SIGNATURE) return false;
    auto* nt = reinterpret_cast<IMAGE_NT_HEADERS*>(base + dos->e_lfanew);
    if (nt->Signature != IMAGE_NT_SIGNATURE) return false;

    auto& impDir = nt->OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_IMPORT];
    if (impDir.VirtualAddress == 0 || impDir.Size == 0) return false;

    auto* desc = reinterpret_cast<IMAGE_IMPORT_DESCRIPTOR*>(base + impDir.VirtualAddress);
    for (; desc->Name != 0; ++desc) {
        const char* dllName = reinterpret_cast<const char*>(base + desc->Name);
        if (_stricmp(dllName, "KERNEL32.dll") != 0 &&
            _stricmp(dllName, "api-ms-win-core-libraryloader-l1-2-0.dll") != 0) {
            continue;
        }
        auto* origThunk = reinterpret_cast<IMAGE_THUNK_DATA*>(
            base + (desc->OriginalFirstThunk ? desc->OriginalFirstThunk : desc->FirstThunk));
        auto* firstThunk = reinterpret_cast<IMAGE_THUNK_DATA*>(base + desc->FirstThunk);
        for (; origThunk->u1.AddressOfData != 0; ++origThunk, ++firstThunk) {
            if (IMAGE_SNAP_BY_ORDINAL(origThunk->u1.Ordinal)) continue;
            auto* ibn = reinterpret_cast<IMAGE_IMPORT_BY_NAME*>(base + origThunk->u1.AddressOfData);
            if (strcmp(reinterpret_cast<const char*>(ibn->Name), "GetProcAddress") == 0) {
                DWORD oldProt = 0;
                if (VirtualProtect(&firstThunk->u1.Function, sizeof(ULONG_PTR), PAGE_READWRITE, &oldProt)) {
                    g_realGetProcAddress = reinterpret_cast<PFN_GetProcAddress>(firstThunk->u1.Function);
                    firstThunk->u1.Function = reinterpret_cast<ULONG_PTR>(&Hook_GetProcAddress);
                    VirtualProtect(&firstThunk->u1.Function, sizeof(ULONG_PTR), oldProt, &oldProt);
                    ProxyLog("Patched %s IAT KERNEL32!GetProcAddress successfully", modLabel);
                    return true;
                }
            }
        }
    }
    return false;
}

static void EnsureRenderSystemIatHooked() {
    EnsureWorkerStarted();
    if (g_iatHookInstalled.load(std::memory_order_acquire)) return;
#if defined(PROXY_D3D11)
    HMODULE hTarget = GetModuleHandleW(L"rendersystemdx11.dll");
    const char* label = "rendersystemdx11.dll";
#else
    HMODULE hTarget = GetModuleHandleW(L"rendersystemvulkan.dll");
    const char* label = "rendersystemvulkan.dll";
#endif
    if (hTarget) {
        if (!g_iatHookInstalled.exchange(true)) {
            if (!PatchModuleGetProcAddressIAT(hTarget, label)) {
                g_iatHookInstalled.store(false);
            }
        }
    }
}

// ============================================================================
// D3D11 Device Vtable Hooks (Upgrades Depth/RT Textures for CUDA Interop)
// ============================================================================

#if defined(PROXY_D3D11)

using PFN_CreateShaderResourceView = HRESULT(STDMETHODCALLTYPE*)(
    ID3D11Device*, ID3D11Resource*, const D3D11_SHADER_RESOURCE_VIEW_DESC*, ID3D11ShaderResourceView**);
using PFN_CreateDepthStencilView = HRESULT(STDMETHODCALLTYPE*)(
    ID3D11Device*, ID3D11Resource*, const D3D11_DEPTH_STENCIL_VIEW_DESC*, ID3D11DepthStencilView**);

static PFN_CreateShaderResourceView g_realCreateSRV = nullptr;
static PFN_CreateDepthStencilView g_realCreateDSV = nullptr;
static void** g_patchedD3D11DeviceVtbl = nullptr;
static std::atomic<uint64_t> g_upgradedDepthCount{0};
static std::atomic<uint64_t> g_upgradedColorSrvCount{0};

static HRESULT STDMETHODCALLTYPE Hook_CreateTexture2D(
    ID3D11Device* pDev,
    const D3D11_TEXTURE2D_DESC* pDesc,
    const D3D11_SUBRESOURCE_DATA* pInitialData,
    ID3D11Texture2D** ppTexture2D) {
    if (pDesc &&
        pDesc->SampleDesc.Count == 1 &&
        pDesc->Usage == D3D11_USAGE_DEFAULT &&
        (pDesc->MiscFlags & (D3D11_RESOURCE_MISC_SHARED |
                             D3D11_RESOURCE_MISC_SHARED_KEYEDMUTEX |
                             D3D11_RESOURCE_MISC_SHARED_NTHANDLE)) == 0) {
        D3D11_TEXTURE2D_DESC mod = *pDesc;
        bool changed = false;
        bool isDepthUpgrade = false;

        if ((mod.BindFlags & D3D11_BIND_DEPTH_STENCIL) != 0) {
            if (mod.Format == DXGI_FORMAT_D32_FLOAT) {
                mod.Format = DXGI_FORMAT_R32_TYPELESS;
                mod.BindFlags |= D3D11_BIND_SHADER_RESOURCE;
                changed = true;
                isDepthUpgrade = true;
            } else if (mod.Format == DXGI_FORMAT_D24_UNORM_S8_UINT) {
                mod.Format = DXGI_FORMAT_R24G8_TYPELESS;
                mod.BindFlags |= D3D11_BIND_SHADER_RESOURCE;
                changed = true;
                isDepthUpgrade = true;
            } else if (mod.Format == DXGI_FORMAT_D16_UNORM) {
                mod.Format = DXGI_FORMAT_R16_TYPELESS;
                mod.BindFlags |= D3D11_BIND_SHADER_RESOURCE;
                changed = true;
                isDepthUpgrade = true;
            } else if (mod.Format == DXGI_FORMAT_D32_FLOAT_S8X24_UINT) {
                mod.Format = DXGI_FORMAT_R32G8X24_TYPELESS;
                mod.BindFlags |= D3D11_BIND_SHADER_RESOURCE;
                changed = true;
                isDepthUpgrade = true;
            } else if ((mod.Format == DXGI_FORMAT_R32_TYPELESS ||
                        mod.Format == DXGI_FORMAT_R24G8_TYPELESS ||
                        mod.Format == DXGI_FORMAT_R16_TYPELESS ||
                        mod.Format == DXGI_FORMAT_R32G8X24_TYPELESS) &&
                       (mod.BindFlags & D3D11_BIND_SHADER_RESOURCE) == 0) {
                mod.BindFlags |= D3D11_BIND_SHADER_RESOURCE;
                changed = true;
                isDepthUpgrade = true;
            }
        } else if ((mod.BindFlags & (D3D11_BIND_RENDER_TARGET | D3D11_BIND_UNORDERED_ACCESS)) != 0 &&
                   (mod.BindFlags & D3D11_BIND_SHADER_RESOURCE) == 0) {
            mod.BindFlags |= D3D11_BIND_SHADER_RESOURCE;
            changed = true;
        }

        if (changed) {
            HRESULT hr = g_realCreateTexture2D(pDev, &mod, pInitialData, ppTexture2D);
            if (SUCCEEDED(hr)) {
                if (isDepthUpgrade) {
                    uint64_t n = ++g_upgradedDepthCount;
                    if (n <= 6) {
                        ProxyLog("Upgraded Depth Texture2D #%llu: %ux%u fmt %d->%d bind 0x%x->0x%x",
                                 static_cast<unsigned long long>(n),
                                 pDesc->Width, pDesc->Height,
                                 static_cast<int>(pDesc->Format), static_cast<int>(mod.Format),
                                 pDesc->BindFlags, mod.BindFlags);
                    }
                } else {
                    ++g_upgradedColorSrvCount;
                }
                return hr;
            }
        }
    }
    return g_realCreateTexture2D(pDev, pDesc, pInitialData, ppTexture2D);
}

static DXGI_FORMAT MapTypelessToDsvFormat(DXGI_FORMAT fmt) {
    switch (fmt) {
        case DXGI_FORMAT_R32_TYPELESS: return DXGI_FORMAT_D32_FLOAT;
        case DXGI_FORMAT_R24G8_TYPELESS: return DXGI_FORMAT_D24_UNORM_S8_UINT;
        case DXGI_FORMAT_R16_TYPELESS: return DXGI_FORMAT_D16_UNORM;
        case DXGI_FORMAT_R32G8X24_TYPELESS: return DXGI_FORMAT_D32_FLOAT_S8X24_UINT;
        default: return DXGI_FORMAT_UNKNOWN;
    }
}

static DXGI_FORMAT MapTypelessToSrvFormat(DXGI_FORMAT fmt) {
    switch (fmt) {
        case DXGI_FORMAT_R32_TYPELESS: return DXGI_FORMAT_R32_FLOAT;
        case DXGI_FORMAT_R24G8_TYPELESS: return DXGI_FORMAT_R24_UNORM_X8_TYPELESS;
        case DXGI_FORMAT_R16_TYPELESS: return DXGI_FORMAT_R16_UNORM;
        case DXGI_FORMAT_R32G8X24_TYPELESS: return DXGI_FORMAT_R32_FLOAT_X8X24_TYPELESS;
        default: return DXGI_FORMAT_UNKNOWN;
    }
}

static HRESULT STDMETHODCALLTYPE Hook_CreateDepthStencilView(
    ID3D11Device* pDev,
    ID3D11Resource* pResource,
    const D3D11_DEPTH_STENCIL_VIEW_DESC* pDesc,
    ID3D11DepthStencilView** ppDSView) {
    if (pResource && (pDesc == nullptr || pDesc->Format == DXGI_FORMAT_UNKNOWN)) {
        ID3D11Texture2D* pTex = nullptr;
        if (SUCCEEDED(pResource->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&pTex))) && pTex) {
            D3D11_TEXTURE2D_DESC td = {};
            pTex->GetDesc(&td);
            pTex->Release();
            DXGI_FORMAT mapped = MapTypelessToDsvFormat(td.Format);
            if (mapped != DXGI_FORMAT_UNKNOWN) {
                D3D11_DEPTH_STENCIL_VIEW_DESC dsv = {};
                if (pDesc) {
                    dsv = *pDesc;
                    dsv.Format = mapped;
                } else {
                    dsv.Format = mapped;
                    if (td.ArraySize > 1) {
                        dsv.ViewDimension = D3D11_DSV_DIMENSION_TEXTURE2DARRAY;
                        dsv.Texture2DArray.MipSlice = 0;
                        dsv.Texture2DArray.FirstArraySlice = 0;
                        dsv.Texture2DArray.ArraySize = td.ArraySize;
                    } else {
                        dsv.ViewDimension = D3D11_DSV_DIMENSION_TEXTURE2D;
                        dsv.Texture2D.MipSlice = 0;
                    }
                }
                return g_realCreateDSV(pDev, pResource, &dsv, ppDSView);
            }
        }
    }
    return g_realCreateDSV(pDev, pResource, pDesc, ppDSView);
}

static HRESULT STDMETHODCALLTYPE Hook_CreateShaderResourceView(
    ID3D11Device* pDev,
    ID3D11Resource* pResource,
    const D3D11_SHADER_RESOURCE_VIEW_DESC* pDesc,
    ID3D11ShaderResourceView** ppSRView) {
    if (pResource && (pDesc == nullptr || pDesc->Format == DXGI_FORMAT_UNKNOWN)) {
        ID3D11Texture2D* pTex = nullptr;
        if (SUCCEEDED(pResource->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&pTex))) && pTex) {
            D3D11_TEXTURE2D_DESC td = {};
            pTex->GetDesc(&td);
            pTex->Release();
            DXGI_FORMAT mapped = MapTypelessToSrvFormat(td.Format);
            if (mapped != DXGI_FORMAT_UNKNOWN) {
                D3D11_SHADER_RESOURCE_VIEW_DESC srv = {};
                if (pDesc) {
                    srv = *pDesc;
                    srv.Format = mapped;
                } else {
                    srv.Format = mapped;
                    UINT mips = (td.MipLevels == 0) ? static_cast<UINT>(-1) : td.MipLevels;
                    if ((td.MiscFlags & D3D11_RESOURCE_MISC_TEXTURECUBE) != 0) {
                        if (td.ArraySize > 6) {
                            srv.ViewDimension = D3D11_SRV_DIMENSION_TEXTURECUBEARRAY;
                            srv.TextureCubeArray.MostDetailedMip = 0;
                            srv.TextureCubeArray.MipLevels = mips;
                            srv.TextureCubeArray.First2DArrayFace = 0;
                            srv.TextureCubeArray.NumCubes = td.ArraySize / 6;
                        } else {
                            srv.ViewDimension = D3D11_SRV_DIMENSION_TEXTURECUBE;
                            srv.TextureCube.MostDetailedMip = 0;
                            srv.TextureCube.MipLevels = mips;
                        }
                    } else if (td.ArraySize > 1) {
                        srv.ViewDimension = D3D11_SRV_DIMENSION_TEXTURE2DARRAY;
                        srv.Texture2DArray.MostDetailedMip = 0;
                        srv.Texture2DArray.MipLevels = mips;
                        srv.Texture2DArray.FirstArraySlice = 0;
                        srv.Texture2DArray.ArraySize = td.ArraySize;
                    } else {
                        srv.ViewDimension = D3D11_SRV_DIMENSION_TEXTURE2D;
                        srv.Texture2D.MostDetailedMip = 0;
                        srv.Texture2D.MipLevels = mips;
                    }
                }
                return g_realCreateSRV(pDev, pResource, &srv, ppSRView);
            }
        }
    }
    return g_realCreateSRV(pDev, pResource, pDesc, ppSRView);
}

static void HookD3D11DeviceVtable(ID3D11Device* pDev) {
    if (!pDev) return;
    QueryD3D11AdapterMetadata(pDev);
    EnterCriticalSection(&g_ngxLock);
    void** vtbl = *reinterpret_cast<void***>(pDev);
    if (vtbl && g_patchedD3D11DeviceVtbl == nullptr &&
        vtbl[5] != reinterpret_cast<void*>(&Hook_CreateTexture2D)) {
        DWORD oldProt = 0;
        if (VirtualProtect(&vtbl[5], sizeof(void*) * 6, PAGE_READWRITE, &oldProt)) {
            g_realCreateTexture2D = reinterpret_cast<PFN_CreateTexture2D>(vtbl[5]);
            g_realCreateSRV = reinterpret_cast<PFN_CreateShaderResourceView>(vtbl[7]);
            g_realCreateDSV = reinterpret_cast<PFN_CreateDepthStencilView>(vtbl[10]);
            vtbl[5] = reinterpret_cast<void*>(&Hook_CreateTexture2D);
            vtbl[7] = reinterpret_cast<void*>(&Hook_CreateShaderResourceView);
            vtbl[10] = reinterpret_cast<void*>(&Hook_CreateDepthStencilView);
            VirtualProtect(&vtbl[5], sizeof(void*) * 6, oldProt, &oldProt);
            g_patchedD3D11DeviceVtbl = vtbl;
            ProxyLog("Hooked ID3D11Device vtable (%p): CreateTexture2D[5]/CreateSRV[7]/CreateDSV[10] active", vtbl);
        }
    }
    LeaveCriticalSection(&g_ngxLock);
}

extern "C" HRESULT WINAPI Proxy_D3D11CreateDevice(
    IDXGIAdapter* pAdapter,
    D3D_DRIVER_TYPE DriverType,
    HMODULE Software,
    UINT Flags,
    const D3D_FEATURE_LEVEL* pFeatureLevels,
    UINT FeatureLevels,
    UINT SDKVersion,
    ID3D11Device** ppDevice,
    D3D_FEATURE_LEVEL* pFeatureLevel,
    ID3D11DeviceContext** ppImmediateContext) {
    EnsureRenderSystemIatHooked();
    auto realFn = reinterpret_cast<decltype(&Proxy_D3D11CreateDevice)>(
        ResolveReal_d3d11_Proc(kIdx_d3d11_D3D11CreateDevice));
    if (!realFn) return E_FAIL;

    HRESULT hr = realFn(pAdapter, DriverType, Software, Flags, pFeatureLevels, FeatureLevels,
                        SDKVersion, ppDevice, pFeatureLevel, ppImmediateContext);
    if (SUCCEEDED(hr) && ppDevice && *ppDevice) {
        HookD3D11DeviceVtable(*ppDevice);
    }
    return hr;
}

extern "C" HRESULT WINAPI Proxy_D3D11CreateDeviceAndSwapChain(
    IDXGIAdapter* pAdapter,
    D3D_DRIVER_TYPE DriverType,
    HMODULE Software,
    UINT Flags,
    const D3D_FEATURE_LEVEL* pFeatureLevels,
    UINT FeatureLevels,
    UINT SDKVersion,
    const DXGI_SWAP_CHAIN_DESC* pSwapChainDesc,
    IDXGISwapChain** ppSwapChain,
    ID3D11Device** ppDevice,
    D3D_FEATURE_LEVEL* pFeatureLevel,
    ID3D11DeviceContext** ppImmediateContext) {
    EnsureRenderSystemIatHooked();
    auto realFn = reinterpret_cast<decltype(&Proxy_D3D11CreateDeviceAndSwapChain)>(
        ResolveReal_d3d11_Proc(kIdx_d3d11_D3D11CreateDeviceAndSwapChain));
    if (!realFn) return E_FAIL;

    HRESULT hr = realFn(pAdapter, DriverType, Software, Flags, pFeatureLevels, FeatureLevels,
                        SDKVersion, pSwapChainDesc, ppSwapChain, ppDevice, pFeatureLevel, ppImmediateContext);
    if (SUCCEEDED(hr) && ppDevice && *ppDevice) {
        HookD3D11DeviceVtable(*ppDevice);
    }
    return hr;
}

#elif defined(PROXY_VULKAN)

extern "C" PFN_vkVoidFunction __stdcall Proxy_vkGetInstanceProcAddr(VkInstance instance, const char* pName) {
    EnsureRenderSystemIatHooked();
    QueryVulkanAdapterMetadataOnce();
    auto realFn = reinterpret_cast<PFN_vkVoidFunction(__stdcall*)(VkInstance, const char*)>(
        ResolveReal_vulkan_Proc(kIdx_vulkan_vkGetInstanceProcAddr));
    if (!realFn) return nullptr;
    return realFn(instance, pName);
}

#endif

// ============================================================================
// DllMain (minimal, loader-lock safe)
// ============================================================================

BOOL WINAPI DllMain(HINSTANCE hInst, DWORD fdwReason, LPVOID) {
    if (fdwReason == DLL_PROCESS_ATTACH) {
        g_hSelfModule = hInst;
        DisableThreadLibraryCalls(hInst);
        InitializeCriticalSection(&g_logLock);
        InitializeCriticalSection(&g_ngxLock);
        InitializeCriticalSection(&g_cfgLock);
        g_locksInit = true;
    } else if (fdwReason == DLL_PROCESS_DETACH) {
        g_workerStop.store(true, std::memory_order_release);
        if (g_workerEvent) {
            SetEvent(g_workerEvent);
        }
        if (g_locksInit) {
            DeleteCriticalSection(&g_cfgLock);
            DeleteCriticalSection(&g_ngxLock);
            DeleteCriticalSection(&g_logLock);
            g_locksInit = false;
        }
    }
    return TRUE;
}
