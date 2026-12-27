EXTERN g_real_d3d11_procs:QWORD
EXTERN ResolveReal_d3d11_Proc:PROC

.code

LazyResolve_d3d11 PROC
    sub rsp, 88h
    mov qword ptr [rsp + 20h], rcx
    mov qword ptr [rsp + 28h], rdx
    mov qword ptr [rsp + 30h], r8
    mov qword ptr [rsp + 38h], r9
    movdqu xmmword ptr [rsp + 40h], xmm0
    movdqu xmmword ptr [rsp + 50h], xmm1
    movdqu xmmword ptr [rsp + 60h], xmm2
    movdqu xmmword ptr [rsp + 70h], xmm3
    mov ecx, r10d
    call ResolveReal_d3d11_Proc
    movdqu xmm0, xmmword ptr [rsp + 40h]
    movdqu xmm1, xmmword ptr [rsp + 50h]
    movdqu xmm2, xmmword ptr [rsp + 60h]
    movdqu xmm3, xmmword ptr [rsp + 70h]
    mov rcx, qword ptr [rsp + 20h]
    mov rdx, qword ptr [rsp + 28h]
    mov r8,  qword ptr [rsp + 30h]
    mov r9,  qword ptr [rsp + 38h]
    add rsp, 88h
    test rax, rax
    jz ret_null
    jmp rax
ret_null:
    ret
LazyResolve_d3d11 ENDP

PUBLIC Fwd_d3d11_D3D11CreateDeviceForD3D12
Fwd_d3d11_D3D11CreateDeviceForD3D12 PROC
    mov rax, qword ptr [g_real_d3d11_procs + 0]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 0
    jmp LazyResolve_d3d11
Fwd_d3d11_D3D11CreateDeviceForD3D12 ENDP

PUBLIC Fwd_d3d11_D3DKMTCloseAdapter
Fwd_d3d11_D3DKMTCloseAdapter PROC
    mov rax, qword ptr [g_real_d3d11_procs + 8]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 1
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTCloseAdapter ENDP

PUBLIC Fwd_d3d11_D3DKMTDestroyAllocation
Fwd_d3d11_D3DKMTDestroyAllocation PROC
    mov rax, qword ptr [g_real_d3d11_procs + 16]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 2
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTDestroyAllocation ENDP

PUBLIC Fwd_d3d11_D3DKMTDestroyContext
Fwd_d3d11_D3DKMTDestroyContext PROC
    mov rax, qword ptr [g_real_d3d11_procs + 24]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 3
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTDestroyContext ENDP

PUBLIC Fwd_d3d11_D3DKMTDestroyDevice
Fwd_d3d11_D3DKMTDestroyDevice PROC
    mov rax, qword ptr [g_real_d3d11_procs + 32]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 4
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTDestroyDevice ENDP

PUBLIC Fwd_d3d11_D3DKMTDestroySynchronizationObject
Fwd_d3d11_D3DKMTDestroySynchronizationObject PROC
    mov rax, qword ptr [g_real_d3d11_procs + 40]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 5
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTDestroySynchronizationObject ENDP

PUBLIC Fwd_d3d11_D3DKMTPresent
Fwd_d3d11_D3DKMTPresent PROC
    mov rax, qword ptr [g_real_d3d11_procs + 48]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 6
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTPresent ENDP

PUBLIC Fwd_d3d11_D3DKMTQueryAdapterInfo
Fwd_d3d11_D3DKMTQueryAdapterInfo PROC
    mov rax, qword ptr [g_real_d3d11_procs + 56]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 7
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTQueryAdapterInfo ENDP

PUBLIC Fwd_d3d11_D3DKMTSetDisplayPrivateDriverFormat
Fwd_d3d11_D3DKMTSetDisplayPrivateDriverFormat PROC
    mov rax, qword ptr [g_real_d3d11_procs + 64]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 8
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTSetDisplayPrivateDriverFormat ENDP

PUBLIC Fwd_d3d11_D3DKMTSignalSynchronizationObject
Fwd_d3d11_D3DKMTSignalSynchronizationObject PROC
    mov rax, qword ptr [g_real_d3d11_procs + 72]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 9
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTSignalSynchronizationObject ENDP

PUBLIC Fwd_d3d11_D3DKMTUnlock
Fwd_d3d11_D3DKMTUnlock PROC
    mov rax, qword ptr [g_real_d3d11_procs + 80]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 10
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTUnlock ENDP

PUBLIC Fwd_d3d11_D3DKMTWaitForSynchronizationObject
Fwd_d3d11_D3DKMTWaitForSynchronizationObject PROC
    mov rax, qword ptr [g_real_d3d11_procs + 88]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 11
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTWaitForSynchronizationObject ENDP

PUBLIC Fwd_d3d11_EnableFeatureLevelUpgrade
Fwd_d3d11_EnableFeatureLevelUpgrade PROC
    mov rax, qword ptr [g_real_d3d11_procs + 96]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 12
    jmp LazyResolve_d3d11
Fwd_d3d11_EnableFeatureLevelUpgrade ENDP

PUBLIC Fwd_d3d11_OpenAdapter10
Fwd_d3d11_OpenAdapter10 PROC
    mov rax, qword ptr [g_real_d3d11_procs + 104]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 13
    jmp LazyResolve_d3d11
Fwd_d3d11_OpenAdapter10 ENDP

PUBLIC Fwd_d3d11_OpenAdapter10_2
Fwd_d3d11_OpenAdapter10_2 PROC
    mov rax, qword ptr [g_real_d3d11_procs + 112]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 14
    jmp LazyResolve_d3d11
Fwd_d3d11_OpenAdapter10_2 ENDP

PUBLIC Fwd_d3d11_CreateDirect3D11DeviceFromDXGIDevice
Fwd_d3d11_CreateDirect3D11DeviceFromDXGIDevice PROC
    mov rax, qword ptr [g_real_d3d11_procs + 120]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 15
    jmp LazyResolve_d3d11
Fwd_d3d11_CreateDirect3D11DeviceFromDXGIDevice ENDP

PUBLIC Fwd_d3d11_CreateDirect3D11SurfaceFromDXGISurface
Fwd_d3d11_CreateDirect3D11SurfaceFromDXGISurface PROC
    mov rax, qword ptr [g_real_d3d11_procs + 128]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 16
    jmp LazyResolve_d3d11
Fwd_d3d11_CreateDirect3D11SurfaceFromDXGISurface ENDP

PUBLIC Fwd_d3d11_D3D11CoreCreateDevice
Fwd_d3d11_D3D11CoreCreateDevice PROC
    mov rax, qword ptr [g_real_d3d11_procs + 136]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 17
    jmp LazyResolve_d3d11
Fwd_d3d11_D3D11CoreCreateDevice ENDP

PUBLIC Fwd_d3d11_D3D11CoreCreateLayeredDevice
Fwd_d3d11_D3D11CoreCreateLayeredDevice PROC
    mov rax, qword ptr [g_real_d3d11_procs + 144]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 18
    jmp LazyResolve_d3d11
Fwd_d3d11_D3D11CoreCreateLayeredDevice ENDP

PUBLIC Fwd_d3d11_D3D11CoreGetLayeredDeviceSize
Fwd_d3d11_D3D11CoreGetLayeredDeviceSize PROC
    mov rax, qword ptr [g_real_d3d11_procs + 152]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 19
    jmp LazyResolve_d3d11
Fwd_d3d11_D3D11CoreGetLayeredDeviceSize ENDP

PUBLIC Fwd_d3d11_D3D11CoreRegisterLayers
Fwd_d3d11_D3D11CoreRegisterLayers PROC
    mov rax, qword ptr [g_real_d3d11_procs + 160]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 20
    jmp LazyResolve_d3d11
Fwd_d3d11_D3D11CoreRegisterLayers ENDP

PUBLIC Fwd_d3d11_D3D11On12CreateDevice
Fwd_d3d11_D3D11On12CreateDevice PROC
    mov rax, qword ptr [g_real_d3d11_procs + 184]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 23
    jmp LazyResolve_d3d11
Fwd_d3d11_D3D11On12CreateDevice ENDP

PUBLIC Fwd_d3d11_D3DKMTCreateAllocation
Fwd_d3d11_D3DKMTCreateAllocation PROC
    mov rax, qword ptr [g_real_d3d11_procs + 192]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 24
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTCreateAllocation ENDP

PUBLIC Fwd_d3d11_D3DKMTCreateContext
Fwd_d3d11_D3DKMTCreateContext PROC
    mov rax, qword ptr [g_real_d3d11_procs + 200]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 25
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTCreateContext ENDP

PUBLIC Fwd_d3d11_D3DKMTCreateDevice
Fwd_d3d11_D3DKMTCreateDevice PROC
    mov rax, qword ptr [g_real_d3d11_procs + 208]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 26
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTCreateDevice ENDP

PUBLIC Fwd_d3d11_D3DKMTCreateSynchronizationObject
Fwd_d3d11_D3DKMTCreateSynchronizationObject PROC
    mov rax, qword ptr [g_real_d3d11_procs + 216]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 27
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTCreateSynchronizationObject ENDP

PUBLIC Fwd_d3d11_D3DKMTEscape
Fwd_d3d11_D3DKMTEscape PROC
    mov rax, qword ptr [g_real_d3d11_procs + 224]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 28
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTEscape ENDP

PUBLIC Fwd_d3d11_D3DKMTGetContextSchedulingPriority
Fwd_d3d11_D3DKMTGetContextSchedulingPriority PROC
    mov rax, qword ptr [g_real_d3d11_procs + 232]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 29
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTGetContextSchedulingPriority ENDP

PUBLIC Fwd_d3d11_D3DKMTGetDeviceState
Fwd_d3d11_D3DKMTGetDeviceState PROC
    mov rax, qword ptr [g_real_d3d11_procs + 240]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 30
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTGetDeviceState ENDP

PUBLIC Fwd_d3d11_D3DKMTGetDisplayModeList
Fwd_d3d11_D3DKMTGetDisplayModeList PROC
    mov rax, qword ptr [g_real_d3d11_procs + 248]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 31
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTGetDisplayModeList ENDP

PUBLIC Fwd_d3d11_D3DKMTGetMultisampleMethodList
Fwd_d3d11_D3DKMTGetMultisampleMethodList PROC
    mov rax, qword ptr [g_real_d3d11_procs + 256]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 32
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTGetMultisampleMethodList ENDP

PUBLIC Fwd_d3d11_D3DKMTGetRuntimeData
Fwd_d3d11_D3DKMTGetRuntimeData PROC
    mov rax, qword ptr [g_real_d3d11_procs + 264]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 33
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTGetRuntimeData ENDP

PUBLIC Fwd_d3d11_D3DKMTGetSharedPrimaryHandle
Fwd_d3d11_D3DKMTGetSharedPrimaryHandle PROC
    mov rax, qword ptr [g_real_d3d11_procs + 272]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 34
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTGetSharedPrimaryHandle ENDP

PUBLIC Fwd_d3d11_D3DKMTLock
Fwd_d3d11_D3DKMTLock PROC
    mov rax, qword ptr [g_real_d3d11_procs + 280]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 35
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTLock ENDP

PUBLIC Fwd_d3d11_D3DKMTOpenAdapterFromHdc
Fwd_d3d11_D3DKMTOpenAdapterFromHdc PROC
    mov rax, qword ptr [g_real_d3d11_procs + 288]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 36
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTOpenAdapterFromHdc ENDP

PUBLIC Fwd_d3d11_D3DKMTOpenResource
Fwd_d3d11_D3DKMTOpenResource PROC
    mov rax, qword ptr [g_real_d3d11_procs + 296]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 37
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTOpenResource ENDP

PUBLIC Fwd_d3d11_D3DKMTQueryAllocationResidency
Fwd_d3d11_D3DKMTQueryAllocationResidency PROC
    mov rax, qword ptr [g_real_d3d11_procs + 304]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 38
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTQueryAllocationResidency ENDP

PUBLIC Fwd_d3d11_D3DKMTQueryResourceInfo
Fwd_d3d11_D3DKMTQueryResourceInfo PROC
    mov rax, qword ptr [g_real_d3d11_procs + 312]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 39
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTQueryResourceInfo ENDP

PUBLIC Fwd_d3d11_D3DKMTRender
Fwd_d3d11_D3DKMTRender PROC
    mov rax, qword ptr [g_real_d3d11_procs + 320]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 40
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTRender ENDP

PUBLIC Fwd_d3d11_D3DKMTSetAllocationPriority
Fwd_d3d11_D3DKMTSetAllocationPriority PROC
    mov rax, qword ptr [g_real_d3d11_procs + 328]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 41
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTSetAllocationPriority ENDP

PUBLIC Fwd_d3d11_D3DKMTSetContextSchedulingPriority
Fwd_d3d11_D3DKMTSetContextSchedulingPriority PROC
    mov rax, qword ptr [g_real_d3d11_procs + 336]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 42
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTSetContextSchedulingPriority ENDP

PUBLIC Fwd_d3d11_D3DKMTSetDisplayMode
Fwd_d3d11_D3DKMTSetDisplayMode PROC
    mov rax, qword ptr [g_real_d3d11_procs + 344]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 43
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTSetDisplayMode ENDP

PUBLIC Fwd_d3d11_D3DKMTSetGammaRamp
Fwd_d3d11_D3DKMTSetGammaRamp PROC
    mov rax, qword ptr [g_real_d3d11_procs + 352]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 44
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTSetGammaRamp ENDP

PUBLIC Fwd_d3d11_D3DKMTSetVidPnSourceOwner
Fwd_d3d11_D3DKMTSetVidPnSourceOwner PROC
    mov rax, qword ptr [g_real_d3d11_procs + 360]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 45
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTSetVidPnSourceOwner ENDP

PUBLIC Fwd_d3d11_D3DKMTWaitForVerticalBlankEvent
Fwd_d3d11_D3DKMTWaitForVerticalBlankEvent PROC
    mov rax, qword ptr [g_real_d3d11_procs + 368]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 46
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DKMTWaitForVerticalBlankEvent ENDP

PUBLIC Fwd_d3d11_D3DPerformance_BeginEvent
Fwd_d3d11_D3DPerformance_BeginEvent PROC
    mov rax, qword ptr [g_real_d3d11_procs + 376]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 47
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DPerformance_BeginEvent ENDP

PUBLIC Fwd_d3d11_D3DPerformance_EndEvent
Fwd_d3d11_D3DPerformance_EndEvent PROC
    mov rax, qword ptr [g_real_d3d11_procs + 384]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 48
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DPerformance_EndEvent ENDP

PUBLIC Fwd_d3d11_D3DPerformance_GetStatus
Fwd_d3d11_D3DPerformance_GetStatus PROC
    mov rax, qword ptr [g_real_d3d11_procs + 392]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 49
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DPerformance_GetStatus ENDP

PUBLIC Fwd_d3d11_D3DPerformance_SetMarker
Fwd_d3d11_D3DPerformance_SetMarker PROC
    mov rax, qword ptr [g_real_d3d11_procs + 400]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 50
    jmp LazyResolve_d3d11
Fwd_d3d11_D3DPerformance_SetMarker ENDP

END
