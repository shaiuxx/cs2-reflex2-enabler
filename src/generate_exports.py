import os
import pefile

SRC_DIR = os.path.dirname(os.path.abspath(__file__))
SYSTEM32 = os.path.join(os.environ.get("SystemRoot", r"C:\Windows"), "System32")


def generate_proxy(sys_dll, prefix, lib_name, hooked_map):
    pe = pefile.PE(sys_dll, fast_load=True)
    pe.parse_data_directories(
        directories=[pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_EXPORT"]]
    )
    exports = []
    for sym in pe.DIRECTORY_ENTRY_EXPORT.symbols:
        name = sym.name.decode("ascii") if sym.name else None
        if not name:
            raise RuntimeError(f"Unexpected ordinal-only export @{sym.ordinal} in {sys_dll}")
        exports.append((sym.ordinal, name))
    exports.sort(key=lambda x: x[0])

    # 1. Generate .def file
    def_path = os.path.join(SRC_DIR, f"{prefix}_proxy.def")
    with open(def_path, "w", encoding="ascii", newline="\n") as f:
        f.write(f"LIBRARY {lib_name}\n")
        f.write("EXPORTS\n")
        for ordinal, name in exports:
            target = hooked_map[name] if name in hooked_map else f"Fwd_{prefix}_{name}"
            f.write(f"    {name} = {target} @{ordinal}\n")

    # 2. Generate x64 MASM forwarding thunks
    asm_path = os.path.join(SRC_DIR, f"{prefix}_forwards.asm")
    with open(asm_path, "w", encoding="ascii", newline="\n") as f:
        f.write(f"EXTERN g_real_{prefix}_procs:QWORD\n")
        f.write(f"EXTERN ResolveReal_{prefix}_Proc:PROC\n")
        f.write("\n.code\n\n")

        f.write(f"LazyResolve_{prefix} PROC\n")
        f.write("    sub rsp, 88h\n")
        f.write("    mov qword ptr [rsp + 20h], rcx\n")
        f.write("    mov qword ptr [rsp + 28h], rdx\n")
        f.write("    mov qword ptr [rsp + 30h], r8\n")
        f.write("    mov qword ptr [rsp + 38h], r9\n")
        f.write("    movdqu xmmword ptr [rsp + 40h], xmm0\n")
        f.write("    movdqu xmmword ptr [rsp + 50h], xmm1\n")
        f.write("    movdqu xmmword ptr [rsp + 60h], xmm2\n")
        f.write("    movdqu xmmword ptr [rsp + 70h], xmm3\n")
        f.write("    mov ecx, r10d\n")
        f.write(f"    call ResolveReal_{prefix}_Proc\n")
        f.write("    movdqu xmm0, xmmword ptr [rsp + 40h]\n")
        f.write("    movdqu xmm1, xmmword ptr [rsp + 50h]\n")
        f.write("    movdqu xmm2, xmmword ptr [rsp + 60h]\n")
        f.write("    movdqu xmm3, xmmword ptr [rsp + 70h]\n")
        f.write("    mov rcx, qword ptr [rsp + 20h]\n")
        f.write("    mov rdx, qword ptr [rsp + 28h]\n")
        f.write("    mov r8,  qword ptr [rsp + 30h]\n")
        f.write("    mov r9,  qword ptr [rsp + 38h]\n")
        f.write("    add rsp, 88h\n")
        f.write("    test rax, rax\n")
        f.write("    jz ret_null\n")
        f.write("    jmp rax\n")
        f.write("ret_null:\n")
        f.write("    ret\n")
        f.write(f"LazyResolve_{prefix} ENDP\n\n")

        for idx, (ordinal, name) in enumerate(exports):
            if name in hooked_map:
                continue
            sym_name = f"Fwd_{prefix}_{name}"
            f.write(f"PUBLIC {sym_name}\n")
            f.write(f"{sym_name} PROC\n")
            f.write(f"    mov rax, qword ptr [g_real_{prefix}_procs + {idx * 8}]\n")
            f.write("    test rax, rax\n")
            f.write("    jz @f\n")
            f.write("    jmp rax\n")
            f.write("@@:\n")
            f.write(f"    mov r10d, {idx}\n")
            f.write(f"    jmp LazyResolve_{prefix}\n")
            f.write(f"{sym_name} ENDP\n\n")

        f.write("END\n")

    # 3. Generate C++ export name table header
    hdr_path = os.path.join(SRC_DIR, f"{prefix}_exports_table.h")
    with open(hdr_path, "w", encoding="ascii", newline="\n") as f:
        f.write("#pragma once\n")
        f.write(f"static constexpr unsigned int k_{prefix}_ExportCount = {len(exports)};\n")
        f.write(f"static const char* const k_{prefix}_ExportNames[{len(exports)}] = {{\n")
        for idx, (ordinal, name) in enumerate(exports):
            f.write(f'    "{name}", // [{idx}] @{ordinal}\n')
        f.write("};\n")
        for idx, (ordinal, name) in enumerate(exports):
            if name in hooked_map or name in ("vkDeviceWaitIdle", "vkGetDeviceProcAddr"):
                f.write(f"static constexpr unsigned int kIdx_{prefix}_{name} = {idx};\n")

    print(f"[OK] Generated {prefix}: {len(exports)} exports in {SRC_DIR}")


if __name__ == "__main__":
    generate_proxy(
        os.path.join(SYSTEM32, "d3d11.dll"),
        "d3d11",
        "d3d11",
        {
            "D3D11CreateDevice": "Proxy_D3D11CreateDevice",
            "D3D11CreateDeviceAndSwapChain": "Proxy_D3D11CreateDeviceAndSwapChain",
        },
    )
    generate_proxy(
        os.path.join(SYSTEM32, "vulkan-1.dll"),
        "vulkan",
        "vulkan-1",
        {
            "vkGetInstanceProcAddr": "Proxy_vkGetInstanceProcAddr",
        },
    )
