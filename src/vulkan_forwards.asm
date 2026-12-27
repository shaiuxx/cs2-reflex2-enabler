EXTERN g_real_vulkan_procs:QWORD
EXTERN ResolveReal_vulkan_Proc:PROC

.code

LazyResolve_vulkan PROC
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
    call ResolveReal_vulkan_Proc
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
LazyResolve_vulkan ENDP

PUBLIC Fwd_vulkan_vkAcquireNextImage2KHR
Fwd_vulkan_vkAcquireNextImage2KHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 0]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 0
    jmp LazyResolve_vulkan
Fwd_vulkan_vkAcquireNextImage2KHR ENDP

PUBLIC Fwd_vulkan_vkAcquireNextImageKHR
Fwd_vulkan_vkAcquireNextImageKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 8]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 1
    jmp LazyResolve_vulkan
Fwd_vulkan_vkAcquireNextImageKHR ENDP

PUBLIC Fwd_vulkan_vkAllocateCommandBuffers
Fwd_vulkan_vkAllocateCommandBuffers PROC
    mov rax, qword ptr [g_real_vulkan_procs + 16]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 2
    jmp LazyResolve_vulkan
Fwd_vulkan_vkAllocateCommandBuffers ENDP

PUBLIC Fwd_vulkan_vkAllocateDescriptorSets
Fwd_vulkan_vkAllocateDescriptorSets PROC
    mov rax, qword ptr [g_real_vulkan_procs + 24]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 3
    jmp LazyResolve_vulkan
Fwd_vulkan_vkAllocateDescriptorSets ENDP

PUBLIC Fwd_vulkan_vkAllocateMemory
Fwd_vulkan_vkAllocateMemory PROC
    mov rax, qword ptr [g_real_vulkan_procs + 32]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 4
    jmp LazyResolve_vulkan
Fwd_vulkan_vkAllocateMemory ENDP

PUBLIC Fwd_vulkan_vkBeginCommandBuffer
Fwd_vulkan_vkBeginCommandBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 40]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 5
    jmp LazyResolve_vulkan
Fwd_vulkan_vkBeginCommandBuffer ENDP

PUBLIC Fwd_vulkan_vkBindBufferMemory
Fwd_vulkan_vkBindBufferMemory PROC
    mov rax, qword ptr [g_real_vulkan_procs + 48]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 6
    jmp LazyResolve_vulkan
Fwd_vulkan_vkBindBufferMemory ENDP

PUBLIC Fwd_vulkan_vkBindBufferMemory2
Fwd_vulkan_vkBindBufferMemory2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 56]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 7
    jmp LazyResolve_vulkan
Fwd_vulkan_vkBindBufferMemory2 ENDP

PUBLIC Fwd_vulkan_vkBindImageMemory
Fwd_vulkan_vkBindImageMemory PROC
    mov rax, qword ptr [g_real_vulkan_procs + 64]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 8
    jmp LazyResolve_vulkan
Fwd_vulkan_vkBindImageMemory ENDP

PUBLIC Fwd_vulkan_vkBindImageMemory2
Fwd_vulkan_vkBindImageMemory2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 72]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 9
    jmp LazyResolve_vulkan
Fwd_vulkan_vkBindImageMemory2 ENDP

PUBLIC Fwd_vulkan_vkCmdBeginQuery
Fwd_vulkan_vkCmdBeginQuery PROC
    mov rax, qword ptr [g_real_vulkan_procs + 80]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 10
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBeginQuery ENDP

PUBLIC Fwd_vulkan_vkCmdBeginRenderPass
Fwd_vulkan_vkCmdBeginRenderPass PROC
    mov rax, qword ptr [g_real_vulkan_procs + 88]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 11
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBeginRenderPass ENDP

PUBLIC Fwd_vulkan_vkCmdBeginRenderPass2
Fwd_vulkan_vkCmdBeginRenderPass2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 96]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 12
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBeginRenderPass2 ENDP

PUBLIC Fwd_vulkan_vkCmdBeginRendering
Fwd_vulkan_vkCmdBeginRendering PROC
    mov rax, qword ptr [g_real_vulkan_procs + 104]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 13
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBeginRendering ENDP

PUBLIC Fwd_vulkan_vkCmdBindDescriptorSets
Fwd_vulkan_vkCmdBindDescriptorSets PROC
    mov rax, qword ptr [g_real_vulkan_procs + 112]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 14
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBindDescriptorSets ENDP

PUBLIC Fwd_vulkan_vkCmdBindDescriptorSets2
Fwd_vulkan_vkCmdBindDescriptorSets2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 120]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 15
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBindDescriptorSets2 ENDP

PUBLIC Fwd_vulkan_vkCmdBindIndexBuffer
Fwd_vulkan_vkCmdBindIndexBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 128]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 16
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBindIndexBuffer ENDP

PUBLIC Fwd_vulkan_vkCmdBindIndexBuffer2
Fwd_vulkan_vkCmdBindIndexBuffer2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 136]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 17
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBindIndexBuffer2 ENDP

PUBLIC Fwd_vulkan_vkCmdBindPipeline
Fwd_vulkan_vkCmdBindPipeline PROC
    mov rax, qword ptr [g_real_vulkan_procs + 144]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 18
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBindPipeline ENDP

PUBLIC Fwd_vulkan_vkCmdBindVertexBuffers
Fwd_vulkan_vkCmdBindVertexBuffers PROC
    mov rax, qword ptr [g_real_vulkan_procs + 152]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 19
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBindVertexBuffers ENDP

PUBLIC Fwd_vulkan_vkCmdBindVertexBuffers2
Fwd_vulkan_vkCmdBindVertexBuffers2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 160]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 20
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBindVertexBuffers2 ENDP

PUBLIC Fwd_vulkan_vkCmdBlitImage
Fwd_vulkan_vkCmdBlitImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 168]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 21
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBlitImage ENDP

PUBLIC Fwd_vulkan_vkCmdBlitImage2
Fwd_vulkan_vkCmdBlitImage2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 176]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 22
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdBlitImage2 ENDP

PUBLIC Fwd_vulkan_vkCmdClearAttachments
Fwd_vulkan_vkCmdClearAttachments PROC
    mov rax, qword ptr [g_real_vulkan_procs + 184]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 23
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdClearAttachments ENDP

PUBLIC Fwd_vulkan_vkCmdClearColorImage
Fwd_vulkan_vkCmdClearColorImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 192]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 24
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdClearColorImage ENDP

PUBLIC Fwd_vulkan_vkCmdClearDepthStencilImage
Fwd_vulkan_vkCmdClearDepthStencilImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 200]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 25
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdClearDepthStencilImage ENDP

PUBLIC Fwd_vulkan_vkCmdCopyBuffer
Fwd_vulkan_vkCmdCopyBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 208]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 26
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyBuffer ENDP

PUBLIC Fwd_vulkan_vkCmdCopyBuffer2
Fwd_vulkan_vkCmdCopyBuffer2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 216]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 27
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyBuffer2 ENDP

PUBLIC Fwd_vulkan_vkCmdCopyBufferToImage
Fwd_vulkan_vkCmdCopyBufferToImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 224]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 28
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyBufferToImage ENDP

PUBLIC Fwd_vulkan_vkCmdCopyBufferToImage2
Fwd_vulkan_vkCmdCopyBufferToImage2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 232]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 29
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyBufferToImage2 ENDP

PUBLIC Fwd_vulkan_vkCmdCopyImage
Fwd_vulkan_vkCmdCopyImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 240]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 30
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyImage ENDP

PUBLIC Fwd_vulkan_vkCmdCopyImage2
Fwd_vulkan_vkCmdCopyImage2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 248]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 31
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyImage2 ENDP

PUBLIC Fwd_vulkan_vkCmdCopyImageToBuffer
Fwd_vulkan_vkCmdCopyImageToBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 256]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 32
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyImageToBuffer ENDP

PUBLIC Fwd_vulkan_vkCmdCopyImageToBuffer2
Fwd_vulkan_vkCmdCopyImageToBuffer2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 264]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 33
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyImageToBuffer2 ENDP

PUBLIC Fwd_vulkan_vkCmdCopyQueryPoolResults
Fwd_vulkan_vkCmdCopyQueryPoolResults PROC
    mov rax, qword ptr [g_real_vulkan_procs + 272]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 34
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdCopyQueryPoolResults ENDP

PUBLIC Fwd_vulkan_vkCmdDispatch
Fwd_vulkan_vkCmdDispatch PROC
    mov rax, qword ptr [g_real_vulkan_procs + 280]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 35
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDispatch ENDP

PUBLIC Fwd_vulkan_vkCmdDispatchBase
Fwd_vulkan_vkCmdDispatchBase PROC
    mov rax, qword ptr [g_real_vulkan_procs + 288]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 36
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDispatchBase ENDP

PUBLIC Fwd_vulkan_vkCmdDispatchIndirect
Fwd_vulkan_vkCmdDispatchIndirect PROC
    mov rax, qword ptr [g_real_vulkan_procs + 296]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 37
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDispatchIndirect ENDP

PUBLIC Fwd_vulkan_vkCmdDraw
Fwd_vulkan_vkCmdDraw PROC
    mov rax, qword ptr [g_real_vulkan_procs + 304]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 38
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDraw ENDP

PUBLIC Fwd_vulkan_vkCmdDrawIndexed
Fwd_vulkan_vkCmdDrawIndexed PROC
    mov rax, qword ptr [g_real_vulkan_procs + 312]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 39
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDrawIndexed ENDP

PUBLIC Fwd_vulkan_vkCmdDrawIndexedIndirect
Fwd_vulkan_vkCmdDrawIndexedIndirect PROC
    mov rax, qword ptr [g_real_vulkan_procs + 320]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 40
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDrawIndexedIndirect ENDP

PUBLIC Fwd_vulkan_vkCmdDrawIndexedIndirectCount
Fwd_vulkan_vkCmdDrawIndexedIndirectCount PROC
    mov rax, qword ptr [g_real_vulkan_procs + 328]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 41
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDrawIndexedIndirectCount ENDP

PUBLIC Fwd_vulkan_vkCmdDrawIndirect
Fwd_vulkan_vkCmdDrawIndirect PROC
    mov rax, qword ptr [g_real_vulkan_procs + 336]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 42
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDrawIndirect ENDP

PUBLIC Fwd_vulkan_vkCmdDrawIndirectCount
Fwd_vulkan_vkCmdDrawIndirectCount PROC
    mov rax, qword ptr [g_real_vulkan_procs + 344]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 43
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdDrawIndirectCount ENDP

PUBLIC Fwd_vulkan_vkCmdEndQuery
Fwd_vulkan_vkCmdEndQuery PROC
    mov rax, qword ptr [g_real_vulkan_procs + 352]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 44
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdEndQuery ENDP

PUBLIC Fwd_vulkan_vkCmdEndRenderPass
Fwd_vulkan_vkCmdEndRenderPass PROC
    mov rax, qword ptr [g_real_vulkan_procs + 360]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 45
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdEndRenderPass ENDP

PUBLIC Fwd_vulkan_vkCmdEndRenderPass2
Fwd_vulkan_vkCmdEndRenderPass2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 368]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 46
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdEndRenderPass2 ENDP

PUBLIC Fwd_vulkan_vkCmdEndRendering
Fwd_vulkan_vkCmdEndRendering PROC
    mov rax, qword ptr [g_real_vulkan_procs + 376]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 47
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdEndRendering ENDP

PUBLIC Fwd_vulkan_vkCmdExecuteCommands
Fwd_vulkan_vkCmdExecuteCommands PROC
    mov rax, qword ptr [g_real_vulkan_procs + 384]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 48
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdExecuteCommands ENDP

PUBLIC Fwd_vulkan_vkCmdFillBuffer
Fwd_vulkan_vkCmdFillBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 392]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 49
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdFillBuffer ENDP

PUBLIC Fwd_vulkan_vkCmdNextSubpass
Fwd_vulkan_vkCmdNextSubpass PROC
    mov rax, qword ptr [g_real_vulkan_procs + 400]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 50
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdNextSubpass ENDP

PUBLIC Fwd_vulkan_vkCmdNextSubpass2
Fwd_vulkan_vkCmdNextSubpass2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 408]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 51
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdNextSubpass2 ENDP

PUBLIC Fwd_vulkan_vkCmdPipelineBarrier
Fwd_vulkan_vkCmdPipelineBarrier PROC
    mov rax, qword ptr [g_real_vulkan_procs + 416]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 52
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdPipelineBarrier ENDP

PUBLIC Fwd_vulkan_vkCmdPipelineBarrier2
Fwd_vulkan_vkCmdPipelineBarrier2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 424]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 53
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdPipelineBarrier2 ENDP

PUBLIC Fwd_vulkan_vkCmdPushConstants
Fwd_vulkan_vkCmdPushConstants PROC
    mov rax, qword ptr [g_real_vulkan_procs + 432]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 54
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdPushConstants ENDP

PUBLIC Fwd_vulkan_vkCmdPushConstants2
Fwd_vulkan_vkCmdPushConstants2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 440]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 55
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdPushConstants2 ENDP

PUBLIC Fwd_vulkan_vkCmdPushDescriptorSet
Fwd_vulkan_vkCmdPushDescriptorSet PROC
    mov rax, qword ptr [g_real_vulkan_procs + 448]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 56
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdPushDescriptorSet ENDP

PUBLIC Fwd_vulkan_vkCmdPushDescriptorSet2
Fwd_vulkan_vkCmdPushDescriptorSet2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 456]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 57
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdPushDescriptorSet2 ENDP

PUBLIC Fwd_vulkan_vkCmdPushDescriptorSetWithTemplate
Fwd_vulkan_vkCmdPushDescriptorSetWithTemplate PROC
    mov rax, qword ptr [g_real_vulkan_procs + 464]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 58
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdPushDescriptorSetWithTemplate ENDP

PUBLIC Fwd_vulkan_vkCmdPushDescriptorSetWithTemplate2
Fwd_vulkan_vkCmdPushDescriptorSetWithTemplate2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 472]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 59
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdPushDescriptorSetWithTemplate2 ENDP

PUBLIC Fwd_vulkan_vkCmdResetEvent
Fwd_vulkan_vkCmdResetEvent PROC
    mov rax, qword ptr [g_real_vulkan_procs + 480]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 60
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdResetEvent ENDP

PUBLIC Fwd_vulkan_vkCmdResetEvent2
Fwd_vulkan_vkCmdResetEvent2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 488]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 61
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdResetEvent2 ENDP

PUBLIC Fwd_vulkan_vkCmdResetQueryPool
Fwd_vulkan_vkCmdResetQueryPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 496]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 62
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdResetQueryPool ENDP

PUBLIC Fwd_vulkan_vkCmdResolveImage
Fwd_vulkan_vkCmdResolveImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 504]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 63
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdResolveImage ENDP

PUBLIC Fwd_vulkan_vkCmdResolveImage2
Fwd_vulkan_vkCmdResolveImage2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 512]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 64
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdResolveImage2 ENDP

PUBLIC Fwd_vulkan_vkCmdSetBlendConstants
Fwd_vulkan_vkCmdSetBlendConstants PROC
    mov rax, qword ptr [g_real_vulkan_procs + 520]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 65
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetBlendConstants ENDP

PUBLIC Fwd_vulkan_vkCmdSetCullMode
Fwd_vulkan_vkCmdSetCullMode PROC
    mov rax, qword ptr [g_real_vulkan_procs + 528]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 66
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetCullMode ENDP

PUBLIC Fwd_vulkan_vkCmdSetDepthBias
Fwd_vulkan_vkCmdSetDepthBias PROC
    mov rax, qword ptr [g_real_vulkan_procs + 536]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 67
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetDepthBias ENDP

PUBLIC Fwd_vulkan_vkCmdSetDepthBiasEnable
Fwd_vulkan_vkCmdSetDepthBiasEnable PROC
    mov rax, qword ptr [g_real_vulkan_procs + 544]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 68
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetDepthBiasEnable ENDP

PUBLIC Fwd_vulkan_vkCmdSetDepthBounds
Fwd_vulkan_vkCmdSetDepthBounds PROC
    mov rax, qword ptr [g_real_vulkan_procs + 552]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 69
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetDepthBounds ENDP

PUBLIC Fwd_vulkan_vkCmdSetDepthBoundsTestEnable
Fwd_vulkan_vkCmdSetDepthBoundsTestEnable PROC
    mov rax, qword ptr [g_real_vulkan_procs + 560]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 70
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetDepthBoundsTestEnable ENDP

PUBLIC Fwd_vulkan_vkCmdSetDepthCompareOp
Fwd_vulkan_vkCmdSetDepthCompareOp PROC
    mov rax, qword ptr [g_real_vulkan_procs + 568]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 71
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetDepthCompareOp ENDP

PUBLIC Fwd_vulkan_vkCmdSetDepthTestEnable
Fwd_vulkan_vkCmdSetDepthTestEnable PROC
    mov rax, qword ptr [g_real_vulkan_procs + 576]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 72
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetDepthTestEnable ENDP

PUBLIC Fwd_vulkan_vkCmdSetDepthWriteEnable
Fwd_vulkan_vkCmdSetDepthWriteEnable PROC
    mov rax, qword ptr [g_real_vulkan_procs + 584]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 73
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetDepthWriteEnable ENDP

PUBLIC Fwd_vulkan_vkCmdSetDeviceMask
Fwd_vulkan_vkCmdSetDeviceMask PROC
    mov rax, qword ptr [g_real_vulkan_procs + 592]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 74
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetDeviceMask ENDP

PUBLIC Fwd_vulkan_vkCmdSetEvent
Fwd_vulkan_vkCmdSetEvent PROC
    mov rax, qword ptr [g_real_vulkan_procs + 600]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 75
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetEvent ENDP

PUBLIC Fwd_vulkan_vkCmdSetEvent2
Fwd_vulkan_vkCmdSetEvent2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 608]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 76
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetEvent2 ENDP

PUBLIC Fwd_vulkan_vkCmdSetFrontFace
Fwd_vulkan_vkCmdSetFrontFace PROC
    mov rax, qword ptr [g_real_vulkan_procs + 616]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 77
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetFrontFace ENDP

PUBLIC Fwd_vulkan_vkCmdSetLineStipple
Fwd_vulkan_vkCmdSetLineStipple PROC
    mov rax, qword ptr [g_real_vulkan_procs + 624]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 78
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetLineStipple ENDP

PUBLIC Fwd_vulkan_vkCmdSetLineWidth
Fwd_vulkan_vkCmdSetLineWidth PROC
    mov rax, qword ptr [g_real_vulkan_procs + 632]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 79
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetLineWidth ENDP

PUBLIC Fwd_vulkan_vkCmdSetPrimitiveRestartEnable
Fwd_vulkan_vkCmdSetPrimitiveRestartEnable PROC
    mov rax, qword ptr [g_real_vulkan_procs + 640]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 80
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetPrimitiveRestartEnable ENDP

PUBLIC Fwd_vulkan_vkCmdSetPrimitiveTopology
Fwd_vulkan_vkCmdSetPrimitiveTopology PROC
    mov rax, qword ptr [g_real_vulkan_procs + 648]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 81
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetPrimitiveTopology ENDP

PUBLIC Fwd_vulkan_vkCmdSetRasterizerDiscardEnable
Fwd_vulkan_vkCmdSetRasterizerDiscardEnable PROC
    mov rax, qword ptr [g_real_vulkan_procs + 656]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 82
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetRasterizerDiscardEnable ENDP

PUBLIC Fwd_vulkan_vkCmdSetRenderingAttachmentLocations
Fwd_vulkan_vkCmdSetRenderingAttachmentLocations PROC
    mov rax, qword ptr [g_real_vulkan_procs + 664]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 83
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetRenderingAttachmentLocations ENDP

PUBLIC Fwd_vulkan_vkCmdSetRenderingInputAttachmentIndices
Fwd_vulkan_vkCmdSetRenderingInputAttachmentIndices PROC
    mov rax, qword ptr [g_real_vulkan_procs + 672]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 84
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetRenderingInputAttachmentIndices ENDP

PUBLIC Fwd_vulkan_vkCmdSetScissor
Fwd_vulkan_vkCmdSetScissor PROC
    mov rax, qword ptr [g_real_vulkan_procs + 680]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 85
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetScissor ENDP

PUBLIC Fwd_vulkan_vkCmdSetScissorWithCount
Fwd_vulkan_vkCmdSetScissorWithCount PROC
    mov rax, qword ptr [g_real_vulkan_procs + 688]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 86
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetScissorWithCount ENDP

PUBLIC Fwd_vulkan_vkCmdSetStencilCompareMask
Fwd_vulkan_vkCmdSetStencilCompareMask PROC
    mov rax, qword ptr [g_real_vulkan_procs + 696]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 87
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetStencilCompareMask ENDP

PUBLIC Fwd_vulkan_vkCmdSetStencilOp
Fwd_vulkan_vkCmdSetStencilOp PROC
    mov rax, qword ptr [g_real_vulkan_procs + 704]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 88
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetStencilOp ENDP

PUBLIC Fwd_vulkan_vkCmdSetStencilReference
Fwd_vulkan_vkCmdSetStencilReference PROC
    mov rax, qword ptr [g_real_vulkan_procs + 712]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 89
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetStencilReference ENDP

PUBLIC Fwd_vulkan_vkCmdSetStencilTestEnable
Fwd_vulkan_vkCmdSetStencilTestEnable PROC
    mov rax, qword ptr [g_real_vulkan_procs + 720]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 90
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetStencilTestEnable ENDP

PUBLIC Fwd_vulkan_vkCmdSetStencilWriteMask
Fwd_vulkan_vkCmdSetStencilWriteMask PROC
    mov rax, qword ptr [g_real_vulkan_procs + 728]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 91
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetStencilWriteMask ENDP

PUBLIC Fwd_vulkan_vkCmdSetViewport
Fwd_vulkan_vkCmdSetViewport PROC
    mov rax, qword ptr [g_real_vulkan_procs + 736]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 92
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetViewport ENDP

PUBLIC Fwd_vulkan_vkCmdSetViewportWithCount
Fwd_vulkan_vkCmdSetViewportWithCount PROC
    mov rax, qword ptr [g_real_vulkan_procs + 744]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 93
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdSetViewportWithCount ENDP

PUBLIC Fwd_vulkan_vkCmdUpdateBuffer
Fwd_vulkan_vkCmdUpdateBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 752]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 94
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdUpdateBuffer ENDP

PUBLIC Fwd_vulkan_vkCmdWaitEvents
Fwd_vulkan_vkCmdWaitEvents PROC
    mov rax, qword ptr [g_real_vulkan_procs + 760]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 95
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdWaitEvents ENDP

PUBLIC Fwd_vulkan_vkCmdWaitEvents2
Fwd_vulkan_vkCmdWaitEvents2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 768]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 96
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdWaitEvents2 ENDP

PUBLIC Fwd_vulkan_vkCmdWriteTimestamp
Fwd_vulkan_vkCmdWriteTimestamp PROC
    mov rax, qword ptr [g_real_vulkan_procs + 776]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 97
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdWriteTimestamp ENDP

PUBLIC Fwd_vulkan_vkCmdWriteTimestamp2
Fwd_vulkan_vkCmdWriteTimestamp2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 784]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 98
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCmdWriteTimestamp2 ENDP

PUBLIC Fwd_vulkan_vkCopyImageToImage
Fwd_vulkan_vkCopyImageToImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 792]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 99
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCopyImageToImage ENDP

PUBLIC Fwd_vulkan_vkCopyImageToMemory
Fwd_vulkan_vkCopyImageToMemory PROC
    mov rax, qword ptr [g_real_vulkan_procs + 800]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 100
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCopyImageToMemory ENDP

PUBLIC Fwd_vulkan_vkCopyMemoryToImage
Fwd_vulkan_vkCopyMemoryToImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 808]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 101
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCopyMemoryToImage ENDP

PUBLIC Fwd_vulkan_vkCreateBuffer
Fwd_vulkan_vkCreateBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 816]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 102
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateBuffer ENDP

PUBLIC Fwd_vulkan_vkCreateBufferView
Fwd_vulkan_vkCreateBufferView PROC
    mov rax, qword ptr [g_real_vulkan_procs + 824]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 103
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateBufferView ENDP

PUBLIC Fwd_vulkan_vkCreateCommandPool
Fwd_vulkan_vkCreateCommandPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 832]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 104
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateCommandPool ENDP

PUBLIC Fwd_vulkan_vkCreateComputePipelines
Fwd_vulkan_vkCreateComputePipelines PROC
    mov rax, qword ptr [g_real_vulkan_procs + 840]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 105
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateComputePipelines ENDP

PUBLIC Fwd_vulkan_vkCreateDescriptorPool
Fwd_vulkan_vkCreateDescriptorPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 848]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 106
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateDescriptorPool ENDP

PUBLIC Fwd_vulkan_vkCreateDescriptorSetLayout
Fwd_vulkan_vkCreateDescriptorSetLayout PROC
    mov rax, qword ptr [g_real_vulkan_procs + 856]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 107
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateDescriptorSetLayout ENDP

PUBLIC Fwd_vulkan_vkCreateDescriptorUpdateTemplate
Fwd_vulkan_vkCreateDescriptorUpdateTemplate PROC
    mov rax, qword ptr [g_real_vulkan_procs + 864]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 108
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateDescriptorUpdateTemplate ENDP

PUBLIC Fwd_vulkan_vkCreateDevice
Fwd_vulkan_vkCreateDevice PROC
    mov rax, qword ptr [g_real_vulkan_procs + 872]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 109
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateDevice ENDP

PUBLIC Fwd_vulkan_vkCreateDisplayModeKHR
Fwd_vulkan_vkCreateDisplayModeKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 880]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 110
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateDisplayModeKHR ENDP

PUBLIC Fwd_vulkan_vkCreateDisplayPlaneSurfaceKHR
Fwd_vulkan_vkCreateDisplayPlaneSurfaceKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 888]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 111
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateDisplayPlaneSurfaceKHR ENDP

PUBLIC Fwd_vulkan_vkCreateEvent
Fwd_vulkan_vkCreateEvent PROC
    mov rax, qword ptr [g_real_vulkan_procs + 896]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 112
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateEvent ENDP

PUBLIC Fwd_vulkan_vkCreateFence
Fwd_vulkan_vkCreateFence PROC
    mov rax, qword ptr [g_real_vulkan_procs + 904]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 113
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateFence ENDP

PUBLIC Fwd_vulkan_vkCreateFramebuffer
Fwd_vulkan_vkCreateFramebuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 912]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 114
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateFramebuffer ENDP

PUBLIC Fwd_vulkan_vkCreateGraphicsPipelines
Fwd_vulkan_vkCreateGraphicsPipelines PROC
    mov rax, qword ptr [g_real_vulkan_procs + 920]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 115
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateGraphicsPipelines ENDP

PUBLIC Fwd_vulkan_vkCreateHeadlessSurfaceEXT
Fwd_vulkan_vkCreateHeadlessSurfaceEXT PROC
    mov rax, qword ptr [g_real_vulkan_procs + 928]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 116
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateHeadlessSurfaceEXT ENDP

PUBLIC Fwd_vulkan_vkCreateImage
Fwd_vulkan_vkCreateImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 936]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 117
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateImage ENDP

PUBLIC Fwd_vulkan_vkCreateImageView
Fwd_vulkan_vkCreateImageView PROC
    mov rax, qword ptr [g_real_vulkan_procs + 944]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 118
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateImageView ENDP

PUBLIC Fwd_vulkan_vkCreateInstance
Fwd_vulkan_vkCreateInstance PROC
    mov rax, qword ptr [g_real_vulkan_procs + 952]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 119
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateInstance ENDP

PUBLIC Fwd_vulkan_vkCreatePipelineCache
Fwd_vulkan_vkCreatePipelineCache PROC
    mov rax, qword ptr [g_real_vulkan_procs + 960]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 120
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreatePipelineCache ENDP

PUBLIC Fwd_vulkan_vkCreatePipelineLayout
Fwd_vulkan_vkCreatePipelineLayout PROC
    mov rax, qword ptr [g_real_vulkan_procs + 968]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 121
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreatePipelineLayout ENDP

PUBLIC Fwd_vulkan_vkCreatePrivateDataSlot
Fwd_vulkan_vkCreatePrivateDataSlot PROC
    mov rax, qword ptr [g_real_vulkan_procs + 976]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 122
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreatePrivateDataSlot ENDP

PUBLIC Fwd_vulkan_vkCreateQueryPool
Fwd_vulkan_vkCreateQueryPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 984]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 123
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateQueryPool ENDP

PUBLIC Fwd_vulkan_vkCreateRenderPass
Fwd_vulkan_vkCreateRenderPass PROC
    mov rax, qword ptr [g_real_vulkan_procs + 992]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 124
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateRenderPass ENDP

PUBLIC Fwd_vulkan_vkCreateRenderPass2
Fwd_vulkan_vkCreateRenderPass2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1000]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 125
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateRenderPass2 ENDP

PUBLIC Fwd_vulkan_vkCreateSampler
Fwd_vulkan_vkCreateSampler PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1008]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 126
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateSampler ENDP

PUBLIC Fwd_vulkan_vkCreateSamplerYcbcrConversion
Fwd_vulkan_vkCreateSamplerYcbcrConversion PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1016]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 127
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateSamplerYcbcrConversion ENDP

PUBLIC Fwd_vulkan_vkCreateSemaphore
Fwd_vulkan_vkCreateSemaphore PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1024]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 128
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateSemaphore ENDP

PUBLIC Fwd_vulkan_vkCreateShaderModule
Fwd_vulkan_vkCreateShaderModule PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1032]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 129
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateShaderModule ENDP

PUBLIC Fwd_vulkan_vkCreateSharedSwapchainsKHR
Fwd_vulkan_vkCreateSharedSwapchainsKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1040]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 130
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateSharedSwapchainsKHR ENDP

PUBLIC Fwd_vulkan_vkCreateSwapchainKHR
Fwd_vulkan_vkCreateSwapchainKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1048]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 131
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateSwapchainKHR ENDP

PUBLIC Fwd_vulkan_vkCreateWin32SurfaceKHR
Fwd_vulkan_vkCreateWin32SurfaceKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1056]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 132
    jmp LazyResolve_vulkan
Fwd_vulkan_vkCreateWin32SurfaceKHR ENDP

PUBLIC Fwd_vulkan_vkDestroyBuffer
Fwd_vulkan_vkDestroyBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1064]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 133
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyBuffer ENDP

PUBLIC Fwd_vulkan_vkDestroyBufferView
Fwd_vulkan_vkDestroyBufferView PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1072]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 134
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyBufferView ENDP

PUBLIC Fwd_vulkan_vkDestroyCommandPool
Fwd_vulkan_vkDestroyCommandPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1080]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 135
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyCommandPool ENDP

PUBLIC Fwd_vulkan_vkDestroyDescriptorPool
Fwd_vulkan_vkDestroyDescriptorPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1088]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 136
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyDescriptorPool ENDP

PUBLIC Fwd_vulkan_vkDestroyDescriptorSetLayout
Fwd_vulkan_vkDestroyDescriptorSetLayout PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1096]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 137
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyDescriptorSetLayout ENDP

PUBLIC Fwd_vulkan_vkDestroyDescriptorUpdateTemplate
Fwd_vulkan_vkDestroyDescriptorUpdateTemplate PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1104]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 138
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyDescriptorUpdateTemplate ENDP

PUBLIC Fwd_vulkan_vkDestroyDevice
Fwd_vulkan_vkDestroyDevice PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1112]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 139
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyDevice ENDP

PUBLIC Fwd_vulkan_vkDestroyEvent
Fwd_vulkan_vkDestroyEvent PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1120]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 140
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyEvent ENDP

PUBLIC Fwd_vulkan_vkDestroyFence
Fwd_vulkan_vkDestroyFence PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1128]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 141
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyFence ENDP

PUBLIC Fwd_vulkan_vkDestroyFramebuffer
Fwd_vulkan_vkDestroyFramebuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1136]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 142
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyFramebuffer ENDP

PUBLIC Fwd_vulkan_vkDestroyImage
Fwd_vulkan_vkDestroyImage PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1144]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 143
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyImage ENDP

PUBLIC Fwd_vulkan_vkDestroyImageView
Fwd_vulkan_vkDestroyImageView PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1152]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 144
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyImageView ENDP

PUBLIC Fwd_vulkan_vkDestroyInstance
Fwd_vulkan_vkDestroyInstance PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1160]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 145
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyInstance ENDP

PUBLIC Fwd_vulkan_vkDestroyPipeline
Fwd_vulkan_vkDestroyPipeline PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1168]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 146
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyPipeline ENDP

PUBLIC Fwd_vulkan_vkDestroyPipelineCache
Fwd_vulkan_vkDestroyPipelineCache PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1176]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 147
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyPipelineCache ENDP

PUBLIC Fwd_vulkan_vkDestroyPipelineLayout
Fwd_vulkan_vkDestroyPipelineLayout PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1184]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 148
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyPipelineLayout ENDP

PUBLIC Fwd_vulkan_vkDestroyPrivateDataSlot
Fwd_vulkan_vkDestroyPrivateDataSlot PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1192]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 149
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyPrivateDataSlot ENDP

PUBLIC Fwd_vulkan_vkDestroyQueryPool
Fwd_vulkan_vkDestroyQueryPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1200]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 150
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyQueryPool ENDP

PUBLIC Fwd_vulkan_vkDestroyRenderPass
Fwd_vulkan_vkDestroyRenderPass PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1208]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 151
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyRenderPass ENDP

PUBLIC Fwd_vulkan_vkDestroySampler
Fwd_vulkan_vkDestroySampler PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1216]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 152
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroySampler ENDP

PUBLIC Fwd_vulkan_vkDestroySamplerYcbcrConversion
Fwd_vulkan_vkDestroySamplerYcbcrConversion PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1224]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 153
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroySamplerYcbcrConversion ENDP

PUBLIC Fwd_vulkan_vkDestroySemaphore
Fwd_vulkan_vkDestroySemaphore PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1232]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 154
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroySemaphore ENDP

PUBLIC Fwd_vulkan_vkDestroyShaderModule
Fwd_vulkan_vkDestroyShaderModule PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1240]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 155
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroyShaderModule ENDP

PUBLIC Fwd_vulkan_vkDestroySurfaceKHR
Fwd_vulkan_vkDestroySurfaceKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1248]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 156
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroySurfaceKHR ENDP

PUBLIC Fwd_vulkan_vkDestroySwapchainKHR
Fwd_vulkan_vkDestroySwapchainKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1256]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 157
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDestroySwapchainKHR ENDP

PUBLIC Fwd_vulkan_vkDeviceWaitIdle
Fwd_vulkan_vkDeviceWaitIdle PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1264]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 158
    jmp LazyResolve_vulkan
Fwd_vulkan_vkDeviceWaitIdle ENDP

PUBLIC Fwd_vulkan_vkEndCommandBuffer
Fwd_vulkan_vkEndCommandBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1272]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 159
    jmp LazyResolve_vulkan
Fwd_vulkan_vkEndCommandBuffer ENDP

PUBLIC Fwd_vulkan_vkEnumerateDeviceExtensionProperties
Fwd_vulkan_vkEnumerateDeviceExtensionProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1280]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 160
    jmp LazyResolve_vulkan
Fwd_vulkan_vkEnumerateDeviceExtensionProperties ENDP

PUBLIC Fwd_vulkan_vkEnumerateDeviceLayerProperties
Fwd_vulkan_vkEnumerateDeviceLayerProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1288]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 161
    jmp LazyResolve_vulkan
Fwd_vulkan_vkEnumerateDeviceLayerProperties ENDP

PUBLIC Fwd_vulkan_vkEnumerateInstanceExtensionProperties
Fwd_vulkan_vkEnumerateInstanceExtensionProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1296]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 162
    jmp LazyResolve_vulkan
Fwd_vulkan_vkEnumerateInstanceExtensionProperties ENDP

PUBLIC Fwd_vulkan_vkEnumerateInstanceLayerProperties
Fwd_vulkan_vkEnumerateInstanceLayerProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1304]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 163
    jmp LazyResolve_vulkan
Fwd_vulkan_vkEnumerateInstanceLayerProperties ENDP

PUBLIC Fwd_vulkan_vkEnumerateInstanceVersion
Fwd_vulkan_vkEnumerateInstanceVersion PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1312]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 164
    jmp LazyResolve_vulkan
Fwd_vulkan_vkEnumerateInstanceVersion ENDP

PUBLIC Fwd_vulkan_vkEnumeratePhysicalDeviceGroups
Fwd_vulkan_vkEnumeratePhysicalDeviceGroups PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1320]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 165
    jmp LazyResolve_vulkan
Fwd_vulkan_vkEnumeratePhysicalDeviceGroups ENDP

PUBLIC Fwd_vulkan_vkEnumeratePhysicalDevices
Fwd_vulkan_vkEnumeratePhysicalDevices PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1328]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 166
    jmp LazyResolve_vulkan
Fwd_vulkan_vkEnumeratePhysicalDevices ENDP

PUBLIC Fwd_vulkan_vkFlushMappedMemoryRanges
Fwd_vulkan_vkFlushMappedMemoryRanges PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1336]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 167
    jmp LazyResolve_vulkan
Fwd_vulkan_vkFlushMappedMemoryRanges ENDP

PUBLIC Fwd_vulkan_vkFreeCommandBuffers
Fwd_vulkan_vkFreeCommandBuffers PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1344]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 168
    jmp LazyResolve_vulkan
Fwd_vulkan_vkFreeCommandBuffers ENDP

PUBLIC Fwd_vulkan_vkFreeDescriptorSets
Fwd_vulkan_vkFreeDescriptorSets PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1352]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 169
    jmp LazyResolve_vulkan
Fwd_vulkan_vkFreeDescriptorSets ENDP

PUBLIC Fwd_vulkan_vkFreeMemory
Fwd_vulkan_vkFreeMemory PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1360]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 170
    jmp LazyResolve_vulkan
Fwd_vulkan_vkFreeMemory ENDP

PUBLIC Fwd_vulkan_vkGetBufferDeviceAddress
Fwd_vulkan_vkGetBufferDeviceAddress PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1368]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 171
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetBufferDeviceAddress ENDP

PUBLIC Fwd_vulkan_vkGetBufferMemoryRequirements
Fwd_vulkan_vkGetBufferMemoryRequirements PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1376]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 172
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetBufferMemoryRequirements ENDP

PUBLIC Fwd_vulkan_vkGetBufferMemoryRequirements2
Fwd_vulkan_vkGetBufferMemoryRequirements2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1384]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 173
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetBufferMemoryRequirements2 ENDP

PUBLIC Fwd_vulkan_vkGetBufferOpaqueCaptureAddress
Fwd_vulkan_vkGetBufferOpaqueCaptureAddress PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1392]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 174
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetBufferOpaqueCaptureAddress ENDP

PUBLIC Fwd_vulkan_vkGetDescriptorSetLayoutSupport
Fwd_vulkan_vkGetDescriptorSetLayoutSupport PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1400]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 175
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDescriptorSetLayoutSupport ENDP

PUBLIC Fwd_vulkan_vkGetDeviceBufferMemoryRequirements
Fwd_vulkan_vkGetDeviceBufferMemoryRequirements PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1408]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 176
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceBufferMemoryRequirements ENDP

PUBLIC Fwd_vulkan_vkGetDeviceGroupPeerMemoryFeatures
Fwd_vulkan_vkGetDeviceGroupPeerMemoryFeatures PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1416]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 177
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceGroupPeerMemoryFeatures ENDP

PUBLIC Fwd_vulkan_vkGetDeviceGroupPresentCapabilitiesKHR
Fwd_vulkan_vkGetDeviceGroupPresentCapabilitiesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1424]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 178
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceGroupPresentCapabilitiesKHR ENDP

PUBLIC Fwd_vulkan_vkGetDeviceGroupSurfacePresentModesKHR
Fwd_vulkan_vkGetDeviceGroupSurfacePresentModesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1432]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 179
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceGroupSurfacePresentModesKHR ENDP

PUBLIC Fwd_vulkan_vkGetDeviceImageMemoryRequirements
Fwd_vulkan_vkGetDeviceImageMemoryRequirements PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1440]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 180
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceImageMemoryRequirements ENDP

PUBLIC Fwd_vulkan_vkGetDeviceImageSparseMemoryRequirements
Fwd_vulkan_vkGetDeviceImageSparseMemoryRequirements PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1448]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 181
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceImageSparseMemoryRequirements ENDP

PUBLIC Fwd_vulkan_vkGetDeviceImageSubresourceLayout
Fwd_vulkan_vkGetDeviceImageSubresourceLayout PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1456]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 182
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceImageSubresourceLayout ENDP

PUBLIC Fwd_vulkan_vkGetDeviceMemoryCommitment
Fwd_vulkan_vkGetDeviceMemoryCommitment PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1464]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 183
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceMemoryCommitment ENDP

PUBLIC Fwd_vulkan_vkGetDeviceMemoryOpaqueCaptureAddress
Fwd_vulkan_vkGetDeviceMemoryOpaqueCaptureAddress PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1472]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 184
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceMemoryOpaqueCaptureAddress ENDP

PUBLIC Fwd_vulkan_vkGetDeviceProcAddr
Fwd_vulkan_vkGetDeviceProcAddr PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1480]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 185
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceProcAddr ENDP

PUBLIC Fwd_vulkan_vkGetDeviceQueue
Fwd_vulkan_vkGetDeviceQueue PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1488]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 186
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceQueue ENDP

PUBLIC Fwd_vulkan_vkGetDeviceQueue2
Fwd_vulkan_vkGetDeviceQueue2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1496]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 187
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDeviceQueue2 ENDP

PUBLIC Fwd_vulkan_vkGetDisplayModeProperties2KHR
Fwd_vulkan_vkGetDisplayModeProperties2KHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1504]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 188
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDisplayModeProperties2KHR ENDP

PUBLIC Fwd_vulkan_vkGetDisplayModePropertiesKHR
Fwd_vulkan_vkGetDisplayModePropertiesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1512]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 189
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDisplayModePropertiesKHR ENDP

PUBLIC Fwd_vulkan_vkGetDisplayPlaneCapabilities2KHR
Fwd_vulkan_vkGetDisplayPlaneCapabilities2KHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1520]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 190
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDisplayPlaneCapabilities2KHR ENDP

PUBLIC Fwd_vulkan_vkGetDisplayPlaneCapabilitiesKHR
Fwd_vulkan_vkGetDisplayPlaneCapabilitiesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1528]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 191
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDisplayPlaneCapabilitiesKHR ENDP

PUBLIC Fwd_vulkan_vkGetDisplayPlaneSupportedDisplaysKHR
Fwd_vulkan_vkGetDisplayPlaneSupportedDisplaysKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1536]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 192
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetDisplayPlaneSupportedDisplaysKHR ENDP

PUBLIC Fwd_vulkan_vkGetEventStatus
Fwd_vulkan_vkGetEventStatus PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1544]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 193
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetEventStatus ENDP

PUBLIC Fwd_vulkan_vkGetFenceStatus
Fwd_vulkan_vkGetFenceStatus PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1552]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 194
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetFenceStatus ENDP

PUBLIC Fwd_vulkan_vkGetImageMemoryRequirements
Fwd_vulkan_vkGetImageMemoryRequirements PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1560]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 195
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetImageMemoryRequirements ENDP

PUBLIC Fwd_vulkan_vkGetImageMemoryRequirements2
Fwd_vulkan_vkGetImageMemoryRequirements2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1568]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 196
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetImageMemoryRequirements2 ENDP

PUBLIC Fwd_vulkan_vkGetImageSparseMemoryRequirements
Fwd_vulkan_vkGetImageSparseMemoryRequirements PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1576]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 197
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetImageSparseMemoryRequirements ENDP

PUBLIC Fwd_vulkan_vkGetImageSparseMemoryRequirements2
Fwd_vulkan_vkGetImageSparseMemoryRequirements2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1584]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 198
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetImageSparseMemoryRequirements2 ENDP

PUBLIC Fwd_vulkan_vkGetImageSubresourceLayout
Fwd_vulkan_vkGetImageSubresourceLayout PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1592]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 199
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetImageSubresourceLayout ENDP

PUBLIC Fwd_vulkan_vkGetImageSubresourceLayout2
Fwd_vulkan_vkGetImageSubresourceLayout2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1600]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 200
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetImageSubresourceLayout2 ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceDisplayPlaneProperties2KHR
Fwd_vulkan_vkGetPhysicalDeviceDisplayPlaneProperties2KHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1616]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 202
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceDisplayPlaneProperties2KHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceDisplayPlanePropertiesKHR
Fwd_vulkan_vkGetPhysicalDeviceDisplayPlanePropertiesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1624]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 203
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceDisplayPlanePropertiesKHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceDisplayProperties2KHR
Fwd_vulkan_vkGetPhysicalDeviceDisplayProperties2KHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1632]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 204
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceDisplayProperties2KHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceDisplayPropertiesKHR
Fwd_vulkan_vkGetPhysicalDeviceDisplayPropertiesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1640]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 205
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceDisplayPropertiesKHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceExternalBufferProperties
Fwd_vulkan_vkGetPhysicalDeviceExternalBufferProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1648]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 206
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceExternalBufferProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceExternalFenceProperties
Fwd_vulkan_vkGetPhysicalDeviceExternalFenceProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1656]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 207
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceExternalFenceProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceExternalSemaphoreProperties
Fwd_vulkan_vkGetPhysicalDeviceExternalSemaphoreProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1664]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 208
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceExternalSemaphoreProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceFeatures
Fwd_vulkan_vkGetPhysicalDeviceFeatures PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1672]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 209
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceFeatures ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceFeatures2
Fwd_vulkan_vkGetPhysicalDeviceFeatures2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1680]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 210
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceFeatures2 ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceFormatProperties
Fwd_vulkan_vkGetPhysicalDeviceFormatProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1688]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 211
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceFormatProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceFormatProperties2
Fwd_vulkan_vkGetPhysicalDeviceFormatProperties2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1696]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 212
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceFormatProperties2 ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceImageFormatProperties
Fwd_vulkan_vkGetPhysicalDeviceImageFormatProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1704]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 213
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceImageFormatProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceImageFormatProperties2
Fwd_vulkan_vkGetPhysicalDeviceImageFormatProperties2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1712]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 214
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceImageFormatProperties2 ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceMemoryProperties
Fwd_vulkan_vkGetPhysicalDeviceMemoryProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1720]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 215
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceMemoryProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceMemoryProperties2
Fwd_vulkan_vkGetPhysicalDeviceMemoryProperties2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1728]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 216
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceMemoryProperties2 ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDevicePresentRectanglesKHR
Fwd_vulkan_vkGetPhysicalDevicePresentRectanglesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1736]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 217
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDevicePresentRectanglesKHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceProperties
Fwd_vulkan_vkGetPhysicalDeviceProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1744]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 218
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceProperties2
Fwd_vulkan_vkGetPhysicalDeviceProperties2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1752]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 219
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceProperties2 ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceQueueFamilyProperties
Fwd_vulkan_vkGetPhysicalDeviceQueueFamilyProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1760]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 220
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceQueueFamilyProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceQueueFamilyProperties2
Fwd_vulkan_vkGetPhysicalDeviceQueueFamilyProperties2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1768]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 221
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceQueueFamilyProperties2 ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceSparseImageFormatProperties
Fwd_vulkan_vkGetPhysicalDeviceSparseImageFormatProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1776]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 222
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceSparseImageFormatProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceSparseImageFormatProperties2
Fwd_vulkan_vkGetPhysicalDeviceSparseImageFormatProperties2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1784]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 223
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceSparseImageFormatProperties2 ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceSurfaceCapabilities2KHR
Fwd_vulkan_vkGetPhysicalDeviceSurfaceCapabilities2KHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1792]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 224
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceSurfaceCapabilities2KHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceSurfaceCapabilitiesKHR
Fwd_vulkan_vkGetPhysicalDeviceSurfaceCapabilitiesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1800]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 225
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceSurfaceCapabilitiesKHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceSurfaceFormats2KHR
Fwd_vulkan_vkGetPhysicalDeviceSurfaceFormats2KHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1808]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 226
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceSurfaceFormats2KHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceSurfaceFormatsKHR
Fwd_vulkan_vkGetPhysicalDeviceSurfaceFormatsKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1816]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 227
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceSurfaceFormatsKHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceSurfacePresentModesKHR
Fwd_vulkan_vkGetPhysicalDeviceSurfacePresentModesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1824]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 228
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceSurfacePresentModesKHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceSurfaceSupportKHR
Fwd_vulkan_vkGetPhysicalDeviceSurfaceSupportKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1832]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 229
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceSurfaceSupportKHR ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceToolProperties
Fwd_vulkan_vkGetPhysicalDeviceToolProperties PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1840]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 230
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceToolProperties ENDP

PUBLIC Fwd_vulkan_vkGetPhysicalDeviceWin32PresentationSupportKHR
Fwd_vulkan_vkGetPhysicalDeviceWin32PresentationSupportKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1848]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 231
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPhysicalDeviceWin32PresentationSupportKHR ENDP

PUBLIC Fwd_vulkan_vkGetPipelineCacheData
Fwd_vulkan_vkGetPipelineCacheData PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1856]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 232
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPipelineCacheData ENDP

PUBLIC Fwd_vulkan_vkGetPrivateData
Fwd_vulkan_vkGetPrivateData PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1864]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 233
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetPrivateData ENDP

PUBLIC Fwd_vulkan_vkGetQueryPoolResults
Fwd_vulkan_vkGetQueryPoolResults PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1872]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 234
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetQueryPoolResults ENDP

PUBLIC Fwd_vulkan_vkGetRenderAreaGranularity
Fwd_vulkan_vkGetRenderAreaGranularity PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1880]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 235
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetRenderAreaGranularity ENDP

PUBLIC Fwd_vulkan_vkGetRenderingAreaGranularity
Fwd_vulkan_vkGetRenderingAreaGranularity PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1888]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 236
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetRenderingAreaGranularity ENDP

PUBLIC Fwd_vulkan_vkGetSemaphoreCounterValue
Fwd_vulkan_vkGetSemaphoreCounterValue PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1896]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 237
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetSemaphoreCounterValue ENDP

PUBLIC Fwd_vulkan_vkGetSwapchainImagesKHR
Fwd_vulkan_vkGetSwapchainImagesKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1904]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 238
    jmp LazyResolve_vulkan
Fwd_vulkan_vkGetSwapchainImagesKHR ENDP

PUBLIC Fwd_vulkan_vkInvalidateMappedMemoryRanges
Fwd_vulkan_vkInvalidateMappedMemoryRanges PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1912]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 239
    jmp LazyResolve_vulkan
Fwd_vulkan_vkInvalidateMappedMemoryRanges ENDP

PUBLIC Fwd_vulkan_vkMapMemory
Fwd_vulkan_vkMapMemory PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1920]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 240
    jmp LazyResolve_vulkan
Fwd_vulkan_vkMapMemory ENDP

PUBLIC Fwd_vulkan_vkMapMemory2
Fwd_vulkan_vkMapMemory2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1928]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 241
    jmp LazyResolve_vulkan
Fwd_vulkan_vkMapMemory2 ENDP

PUBLIC Fwd_vulkan_vkMergePipelineCaches
Fwd_vulkan_vkMergePipelineCaches PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1936]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 242
    jmp LazyResolve_vulkan
Fwd_vulkan_vkMergePipelineCaches ENDP

PUBLIC Fwd_vulkan_vkQueueBindSparse
Fwd_vulkan_vkQueueBindSparse PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1944]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 243
    jmp LazyResolve_vulkan
Fwd_vulkan_vkQueueBindSparse ENDP

PUBLIC Fwd_vulkan_vkQueuePresentKHR
Fwd_vulkan_vkQueuePresentKHR PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1952]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 244
    jmp LazyResolve_vulkan
Fwd_vulkan_vkQueuePresentKHR ENDP

PUBLIC Fwd_vulkan_vkQueueSubmit
Fwd_vulkan_vkQueueSubmit PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1960]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 245
    jmp LazyResolve_vulkan
Fwd_vulkan_vkQueueSubmit ENDP

PUBLIC Fwd_vulkan_vkQueueSubmit2
Fwd_vulkan_vkQueueSubmit2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1968]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 246
    jmp LazyResolve_vulkan
Fwd_vulkan_vkQueueSubmit2 ENDP

PUBLIC Fwd_vulkan_vkQueueWaitIdle
Fwd_vulkan_vkQueueWaitIdle PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1976]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 247
    jmp LazyResolve_vulkan
Fwd_vulkan_vkQueueWaitIdle ENDP

PUBLIC Fwd_vulkan_vkResetCommandBuffer
Fwd_vulkan_vkResetCommandBuffer PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1984]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 248
    jmp LazyResolve_vulkan
Fwd_vulkan_vkResetCommandBuffer ENDP

PUBLIC Fwd_vulkan_vkResetCommandPool
Fwd_vulkan_vkResetCommandPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 1992]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 249
    jmp LazyResolve_vulkan
Fwd_vulkan_vkResetCommandPool ENDP

PUBLIC Fwd_vulkan_vkResetDescriptorPool
Fwd_vulkan_vkResetDescriptorPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2000]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 250
    jmp LazyResolve_vulkan
Fwd_vulkan_vkResetDescriptorPool ENDP

PUBLIC Fwd_vulkan_vkResetEvent
Fwd_vulkan_vkResetEvent PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2008]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 251
    jmp LazyResolve_vulkan
Fwd_vulkan_vkResetEvent ENDP

PUBLIC Fwd_vulkan_vkResetFences
Fwd_vulkan_vkResetFences PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2016]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 252
    jmp LazyResolve_vulkan
Fwd_vulkan_vkResetFences ENDP

PUBLIC Fwd_vulkan_vkResetQueryPool
Fwd_vulkan_vkResetQueryPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2024]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 253
    jmp LazyResolve_vulkan
Fwd_vulkan_vkResetQueryPool ENDP

PUBLIC Fwd_vulkan_vkSetEvent
Fwd_vulkan_vkSetEvent PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2032]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 254
    jmp LazyResolve_vulkan
Fwd_vulkan_vkSetEvent ENDP

PUBLIC Fwd_vulkan_vkSetPrivateData
Fwd_vulkan_vkSetPrivateData PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2040]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 255
    jmp LazyResolve_vulkan
Fwd_vulkan_vkSetPrivateData ENDP

PUBLIC Fwd_vulkan_vkSignalSemaphore
Fwd_vulkan_vkSignalSemaphore PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2048]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 256
    jmp LazyResolve_vulkan
Fwd_vulkan_vkSignalSemaphore ENDP

PUBLIC Fwd_vulkan_vkTransitionImageLayout
Fwd_vulkan_vkTransitionImageLayout PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2056]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 257
    jmp LazyResolve_vulkan
Fwd_vulkan_vkTransitionImageLayout ENDP

PUBLIC Fwd_vulkan_vkTrimCommandPool
Fwd_vulkan_vkTrimCommandPool PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2064]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 258
    jmp LazyResolve_vulkan
Fwd_vulkan_vkTrimCommandPool ENDP

PUBLIC Fwd_vulkan_vkUnmapMemory
Fwd_vulkan_vkUnmapMemory PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2072]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 259
    jmp LazyResolve_vulkan
Fwd_vulkan_vkUnmapMemory ENDP

PUBLIC Fwd_vulkan_vkUnmapMemory2
Fwd_vulkan_vkUnmapMemory2 PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2080]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 260
    jmp LazyResolve_vulkan
Fwd_vulkan_vkUnmapMemory2 ENDP

PUBLIC Fwd_vulkan_vkUpdateDescriptorSetWithTemplate
Fwd_vulkan_vkUpdateDescriptorSetWithTemplate PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2088]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 261
    jmp LazyResolve_vulkan
Fwd_vulkan_vkUpdateDescriptorSetWithTemplate ENDP

PUBLIC Fwd_vulkan_vkUpdateDescriptorSets
Fwd_vulkan_vkUpdateDescriptorSets PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2096]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 262
    jmp LazyResolve_vulkan
Fwd_vulkan_vkUpdateDescriptorSets ENDP

PUBLIC Fwd_vulkan_vkWaitForFences
Fwd_vulkan_vkWaitForFences PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2104]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 263
    jmp LazyResolve_vulkan
Fwd_vulkan_vkWaitForFences ENDP

PUBLIC Fwd_vulkan_vkWaitSemaphores
Fwd_vulkan_vkWaitSemaphores PROC
    mov rax, qword ptr [g_real_vulkan_procs + 2112]
    test rax, rax
    jz @f
    jmp rax
@@:
    mov r10d, 264
    jmp LazyResolve_vulkan
Fwd_vulkan_vkWaitSemaphores ENDP

END
