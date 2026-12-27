#pragma once
static constexpr unsigned int k_d3d11_ExportCount = 51;
static const char* const k_d3d11_ExportNames[51] = {
    "D3D11CreateDeviceForD3D12", // [0] @1
    "D3DKMTCloseAdapter", // [1] @2
    "D3DKMTDestroyAllocation", // [2] @3
    "D3DKMTDestroyContext", // [3] @4
    "D3DKMTDestroyDevice", // [4] @5
    "D3DKMTDestroySynchronizationObject", // [5] @6
    "D3DKMTPresent", // [6] @7
    "D3DKMTQueryAdapterInfo", // [7] @8
    "D3DKMTSetDisplayPrivateDriverFormat", // [8] @9
    "D3DKMTSignalSynchronizationObject", // [9] @10
    "D3DKMTUnlock", // [10] @11
    "D3DKMTWaitForSynchronizationObject", // [11] @12
    "EnableFeatureLevelUpgrade", // [12] @13
    "OpenAdapter10", // [13] @14
    "OpenAdapter10_2", // [14] @15
    "CreateDirect3D11DeviceFromDXGIDevice", // [15] @16
    "CreateDirect3D11SurfaceFromDXGISurface", // [16] @17
    "D3D11CoreCreateDevice", // [17] @18
    "D3D11CoreCreateLayeredDevice", // [18] @19
    "D3D11CoreGetLayeredDeviceSize", // [19] @20
    "D3D11CoreRegisterLayers", // [20] @21
    "D3D11CreateDevice", // [21] @22
    "D3D11CreateDeviceAndSwapChain", // [22] @23
    "D3D11On12CreateDevice", // [23] @24
    "D3DKMTCreateAllocation", // [24] @25
    "D3DKMTCreateContext", // [25] @26
    "D3DKMTCreateDevice", // [26] @27
    "D3DKMTCreateSynchronizationObject", // [27] @28
    "D3DKMTEscape", // [28] @29
    "D3DKMTGetContextSchedulingPriority", // [29] @30
    "D3DKMTGetDeviceState", // [30] @31
    "D3DKMTGetDisplayModeList", // [31] @32
    "D3DKMTGetMultisampleMethodList", // [32] @33
    "D3DKMTGetRuntimeData", // [33] @34
    "D3DKMTGetSharedPrimaryHandle", // [34] @35
    "D3DKMTLock", // [35] @36
    "D3DKMTOpenAdapterFromHdc", // [36] @37
    "D3DKMTOpenResource", // [37] @38
    "D3DKMTQueryAllocationResidency", // [38] @39
    "D3DKMTQueryResourceInfo", // [39] @40
    "D3DKMTRender", // [40] @41
    "D3DKMTSetAllocationPriority", // [41] @42
    "D3DKMTSetContextSchedulingPriority", // [42] @43
    "D3DKMTSetDisplayMode", // [43] @44
    "D3DKMTSetGammaRamp", // [44] @45
    "D3DKMTSetVidPnSourceOwner", // [45] @46
    "D3DKMTWaitForVerticalBlankEvent", // [46] @47
    "D3DPerformance_BeginEvent", // [47] @48
    "D3DPerformance_EndEvent", // [48] @49
    "D3DPerformance_GetStatus", // [49] @50
    "D3DPerformance_SetMarker", // [50] @51
};
static constexpr unsigned int kIdx_d3d11_D3D11CreateDevice = 21;
static constexpr unsigned int kIdx_d3d11_D3D11CreateDeviceAndSwapChain = 22;
