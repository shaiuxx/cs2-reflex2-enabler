# CS2 NVIDIA Reflex 2 (LateWarp) Offline Enabler & Telemetry Toolkit

An open-source, offline (`-insecure`) research proxy and forensic telemetry suite that fixes and unlocks Valve's work-in-progress **NVIDIA Reflex 2 (Frame Warp / NGX LateWarp)** rendering pipeline inside **Counter-Strike 2** on both **DirectX 11** and **Vulkan**, with zero modification to any CS2 game file.

> [!CAUTION]
> **OFFLINE (`-insecure`) RESEARCH & TESTING ONLY: NEVER USE ON VAC / ONLINE SERVERS**
> - The launcher **strictly forces `-insecure`** and refuses to run while `cs2.exe` is already open.
> - **Zero CS2 files are ever patched or modified.** All temporary proxy files are staged only for the lifetime of the offline session and **automatically deleted** from `game\bin\win64\` as soon as CS2 exits.
> - Always verify a clean directory (or run `Cleanup_Restore_CS2.cmd`) before launching CS2 normally for VAC, Premier, or FACEIT matches.
> - `dll/nvngx_latewarp.dll` is the official, Authenticode-signed NVIDIA NGX LateWarp binary. Its `NVIDIA Corporation` signature is verified automatically before every launch.

---

## Why This Exists (Reverse-Engineered Valve / NGX Bugs Fixed)

Valve has already shipped most of an experimental **NVIDIA Reflex 2 (`NVSDK_NGX_Feature_LateWarp`, Feature ID `15`)** pipeline inside CS2 (`-rtest1`, `r_csgo_test1`, `r_test1_maximum_wait_ms`). However, enabling it in its current WIP state fails on DX11 and crashes on both DX11 and Vulkan:

| Issue in CS2 WIP Pipeline | Root Cause Found in Disassembly | Fix Implemented by This Proxy |
| :--- | :--- | :--- |
| **1. DX11 `0xbad00002` (`NVSDK_NGX_Result_FAIL_PlatformError`) on depth buffer** | `rendersystemdx11.dll` creates `"LateWarpDepthCopy"` as `R32_TYPELESS` / `R24G8_TYPELESS` with `BindFlags = 0x40` (`D3D11_BIND_DEPTH_STENCIL` only), missing `D3D11_BIND_SHADER_RESOURCE` (`0x08`) required by NGX CUDA depth sampling. | Hooks `ID3D11Device` vtable (`[5]` `CreateTexture2D`, `[7]` `CreateShaderResourceView`, `[10]` `CreateDepthStencilView`) to upgrade `0x40 -> 0x48` on depth textures while preserving typed SRV/DSV creation. |
| **2. DX11 `0xbad00002` on `Latewarp.NoWarpMask`** | CS2 binds `Latewarp.NoWarpMask` as `DXGI_FORMAT_R8_TYPELESS (60)`. `nvngx_latewarp.dll` omits format `60` from its CUDA texture-sampler format table, returning `NvAPI_D3D11_GetCudaMergedTextureSamplerObject = -1`. | Allocates a cached `DXGI_FORMAT_R8_UNORM (61)` shadow texture, runs a fast GPU-side `CopyResource` right before `EvaluateFeature`, and rebinds `Latewarp.NoWarpMask` via `NVSDK_NGX_Parameter::Set(ID3D11Resource*)`. |
| **3. Crashes / blackscreen when opening Settings or Main Menu** | CS2 spawns auxiliary 3D preview viewports (Settings menu, agent preview, `0x0` resize events) that repeatedly create/release LateWarp feature handles mid-frame. | Intercepts `_nvngx.dll` (`CreateFeature`, `EvaluateFeature`, `ReleaseFeature`, `Shutdown`) via `KERNEL32!GetProcAddress` IAT hook on `rendersystemdx11.dll` / `rendersystemvulkan.dll`, caches the main viewport handle, automatically guards smaller concurrent sub-viewports at any resolution (`800x600` 4:3 up to `3840x2160` 4K / Ultrawide), and runs `vkDeviceWaitIdle` on genuine Vulkan resizes. |
| **4. Weapon/viewmodel distortion when strafing (`A`/`D`)** | CS2 feeds full 6-DOF camera delta (rotation + translation) into LateWarp without masking the viewmodel in `NoWarpMask`, so strafing warps the weapon model relative to the world. | Live **`TranslationScale = 0.0` (Rotation-Only Warp)** mode (`F7`) zeroes positional camera delta while preserving 100% of mouse-aim angular Frame Warp, completely eliminating strafe weapon warping. |

---

## Prerequisites

1. **Windows 10 / 11 x64** and **Counter-Strike 2** installed via Steam (auto-detected across all Steam library drives via `libraryfolders.vdf`). Make sure **Steam is open and signed in** before launching.
2. **NVIDIA GeForce RTX GPU (RTX 20 / 30 / 40 / 50 Series)** with a modern NVIDIA driver supporting Reflex 2 / NGX LateWarp (`nvngx_latewarp.dll v310.7.0.0` includes native CUDA kernels for `sm_75`, `sm_86`, `sm_89`, and `sm_120` with minimum architecture Turing `0x160` on Windows 10+).
3. **Self-Contained (No Extra Game Needed):** The official NVIDIA-signed `dll/nvngx_latewarp.dll` is bundled right inside `dll/` and verified via Authenticode before staging (you can also override it with `-LateWarpDll`).
4. **In-Game Anti-Aliasing:** Set CS2's Multisampling Anti-Aliasing Mode to **None** or **CMAA2** (Valve's WIP LateWarp renderer requires non-MSAA color/depth buffers).
5. **Steam Launch Options & Permissions:** Make sure your Steam CS2 Launch Options do not force `-vulkan` when testing DX11. If Steam is installed in a restricted `C:\Program Files (x86)\Steam` folder, right-click the `.cmd` launcher and select **Run as administrator**.

---

## Quick Start

1. Close CS2 completely if it is running.
2. Double-click one of the offline launchers:
   - **`Launch_CS2_Reflex2_DX11.cmd`** *(Recommended: full DX11 fixes + in-game OSD + live telemetry)*
   - **`Launch_CS2_Reflex2_DX11_Indicator.cmd`** *(Same as above + NVIDIA's native `__NGX_SHOW_INDICATOR` overlay)*
   - **`Launch_CS2_Reflex2_Vulkan.cmd`** *(Vulkan renderer with multi-viewport crash guard + live telemetry)*
   - **`Launch_CS2_Reflex2_Vulkan_Indicator.cmd`** *(Vulkan + NVIDIA's native NGX indicator)*
3. If Steam shows an *"Allow game launch?"* prompt for the `-insecure -rtest1` launch arguments, click **Continue** (the launcher stays alive waiting for Steam's handoff).
4. Once in CS2, load any local offline map and enable Valve's LateWarp pipeline in the console (`~`):
   ```text
   map de_dust2
   r_csgo_test1 1
   ```
5. Press **`F7`** once to switch to **Rotation-Only Warp (`TranslationScale = 0.00`)** if you want mouse-aim Frame Warp without `A`/`D` strafe weapon warping.
6. When you exit CS2, the console automatically deletes all staged temporary files and confirms your CS2 folder is 100% clean.

### Advanced CLI Usage

You can also run `Launch_CS2_Reflex2_Offline.ps1` directly from PowerShell 5.1 or PowerShell 7:

```powershell
.\Launch_CS2_Reflex2_Offline.ps1 -Renderer dx11 [-ShowIndicator] [-NgxLogLevel 2] [-NoProxy] [-Cs2BinDir "D:\...\win64"] [-LateWarpDll "D:\...\nvngx_latewarp.dll"]
```

---

## Live In-Game Hotkeys & Real-Time Tuning

All settings live in [`reflex2_tuning.ini`](reflex2_tuning.ini) and hot-reload automatically every **500 ms** (edit & press `Ctrl+S` in Notepad while playing, or toggle directly in-game):

| Hotkey | Setting | Behavior |
| :---: | :--- | :--- |
| **`F6`** | `RotationScale` | Cycles `1.0 -> 2.0 -> 3.0 -> 0.5 -> 0.0` (2.0x/3.0x makes Frame Warp disocclusion & inpainting clearly visible for inspection). |
| **`F7`** | `TranslationScale` | Cycles `1.0 -> 0.0 -> 0.25 -> 0.5` (**`0.0` = Rotation-Only Warp**, eliminates `A`/`D` strafe viewmodel warping while keeping full mouse-aim warp). |
| **`F8`** | `WarpEnabled` | Instant A/B toggle: `ON` (Reflex 2 Frame Warp active) <-> `OFF` (0-delta unwarped pass-through with HUD preserved). |
| **`F9`** | `OverlayMode` | Cycles the **In-Game DX11 Technical OSD**: `Left Below Radar -> Top-Right -> Off`. |
| **`F10`** | Proof Snapshot | Writes a timestamped `[TECHNICAL PROOF SNAPSHOT]` block to `reflex2_proxy.log`. |

---

## Important Note on `r_test1_maximum_wait_ms`

Disassembly of `client.dll` shows Valve's late-input wait budget is computed as:

```text
max_wait_ms = max(r_test1_maximum_wait_ms, fps_cap > 0 ? 1000.0 / fps_cap : 0.0)
```

- **If you set `r_test1_maximum_wait_ms 0` (with `fps_max 0`):** The late-input wait expires immediately, so CS2 feeds `CurrMatrix == PrevMatrix` into `EvaluateFeature`. NGX still executes and increments warped-frame counters (and visual warp artifacts disappear), **but the actual pixel warp delta is `0.0 px`, so you get zero Frame Warp latency reduction.** You can verify this live in the `Sub-Frame Warp` row of the telemetry dashboard (`Shifted = 0%`, `Pk 0.0px`).
- **Recommended tuning for real Frame Warp with clean visuals:** Use a small positive wait budget such as `r_test1_maximum_wait_ms 1` (or `0.5` to `2`) combined with **`F7` (`TranslationScale = 0.0`)** for Rotation-Only Warp, and watch `Sub-Frame Warp` show real non-zero `px` deltas when flicking your mouse.

---

## Technical Proof & Live Telemetry

This toolkit provides two independent proof layers so anyone can verify Reflex 2 is genuinely executing in DX11/Vulkan:

1. **In-Game DX11 Technical Proof OSD (`F9`):** Drawn directly into CS2's `Latewarp.UIColorAlpha` texture via `UpdateSubresource` right before `EvaluateFeature`, meaning **NVIDIA's `nvngx_latewarp.dll` CUDA kernel itself composites the overlay onto the warped frame**. Displays `API`, `FL`, `NVSDK_NGX_Result` (`0x00000001`), `EvalUs`, `EvalOk` / `EvalFail`, `Sub-Frame Warp` (`deg`, exact `px`, `Shifted%`), and live `F6`/`F7`/`F8` states.
2. **Forensic CLI Dashboard + `reflex2_proxy.log`:** Displays live GPU PCI ID & VRAM, `nvngx_latewarp.dll` file version, NGX `FeatID=15` handle pointer, bound buffer formats (`DepthCopy`, `NoWarpMask`, `UIColorAlpha`, `OutputColor`), per-frame `EvalUs`, `FrameID`, sub-frame camera warp delta (`Now` + 2-second rolling `Peak`), and viewport guard counters. Press **`F10`** anytime to dump a full technical snapshot to `reflex2_proxy.log`.

---

## Building From Source

Pre-built, reproducible x64 binaries (`bin/d3d11_proxy.dll` and `bin/vulkan_proxy.dll`, compiled with `/O2 /MT /std:c++17 /guard:cf` and linked with `/GUARD:CF /DEBUG:NONE /BREPRO` so zero PDB or local machine paths are embedded) are included in `bin/`.

To rebuild from source yourself:

1. Install **Visual Studio Build Tools** (2019, 2022, or 2026) with the **Desktop development with C++** workload (includes `cl.exe`, `ml64.exe`, `link.exe`).
2. Run:
   ```cmd
   build_proxies.bat
   ```
3. *(Optional)* To regenerate the `System32` DLL export forwarding tables (`src/*.asm`, `src/*.def`, `src/*.inc`) from your own Windows installation, install Python 3 + `pefile` (`pip install pefile`) and run:
   ```cmd
   build_proxies.bat --regen
   ```

---

## Repository Structure

```text
cs2-reflex2-enabler/
├── Launch_CS2_Reflex2_DX11.cmd            # One-click DX11 offline launcher
├── Launch_CS2_Reflex2_DX11_Indicator.cmd  # DX11 launcher + NVIDIA NGX indicator
├── Launch_CS2_Reflex2_Vulkan.cmd          # One-click Vulkan offline launcher
├── Launch_CS2_Reflex2_Vulkan_Indicator.cmd# Vulkan launcher + NVIDIA NGX indicator
├── Launch_CS2_Reflex2_Offline.ps1         # Portable multi-drive launcher & live telemetry dashboard
├── Cleanup_Restore_CS2.cmd                # Standalone cleanup / VAC-safety verification script
├── reflex2_tuning.ini                     # Live hot-reloaded tuning config (500 ms polling)
├── build_proxies.bat                      # Reproducible MSVC x64 + MASM build script
├── bin/
│   ├── d3d11_proxy.dll                    # Pre-built clean DX11 Reflex 2 proxy (51 exports)
│   └── vulkan_proxy.dll                   # Pre-built clean Vulkan Reflex 2 proxy (265 exports)
├── dll/
│   └── nvngx_latewarp.dll                 # Official NVIDIA-signed NGX LateWarp binary (verified on launch)
├── src/
│   ├── reflex2_proxy.cpp                  # Unified DX11 + Vulkan Reflex 2 fix, guard, OSD & telemetry
│   ├── osd_font8x8.h                      # Embedded 8x8 bitmap font for DX11 NGX OSD
│   ├── generate_exports.py                # Generates MASM/DEF/INC forwarding stubs from System32
│   └── d3d11_* / vulkan_*                 # Generated MASM x64 forwarding tables & .def files
├── .gitignore
├── LICENSE                                # MIT License
└── README.md
```

---

## License & Legal Disclaimer

Released under the [MIT License](LICENSE).

This project is an independent reverse-engineering and technical research tool and is **not** affiliated with, endorsed by, or associated with **Valve Corporation** or **NVIDIA Corporation**. `dll/nvngx_latewarp.dll` is a digitally signed binary copyright NVIDIA Corporation; no Valve binaries are included in this repository. Use exclusively offline (`-insecure`) at your own discretion.
