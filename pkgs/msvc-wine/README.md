# msvc-wine

A Nix port of the AUR package [`msvc-wine-git`](https://aur.archlinux.org/packages/msvc-wine-git),
including its CMake toolchains, vcpkg triplets and `msvc-*-cmake` / `msvc-vcpkg` wrappers.

- `sdk.nix`: MSVC and the Windows SDK, from upstream `vsdownload.py` + `install.sh`. This is a fixed-output
  derivation pinned to one Visual Studio installer manifest. It is never substituted, only built locally.
- `default.nix`: the wrappers. The `cl`/`link`/… wrappers are pinned to absolute paths and run through
  `msvc-wine` (Wine with defaults). `msvctricks.exe` is built natively with clang-cl. The AUR toolchains and
  triplets are generated with `/opt/msvc` and `/usr/bin` rewritten to store paths.
- `aur/`: the AUR template files, verbatim (AUR commit `60c001e`, 2026-08-17).

## Usage

```sh
msvc-x64-cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release   # also msvc-x86-cmake, msvc-arm64-cmake
cmake --build build

# Or the bare tools:
export PATH=/opt/msvc/bin/x64:$PATH
cl /EHsc hello.cpp

# Other toolchains, as in the AUR package:
#   -DCMAKE_TOOLCHAIN_FILE=/opt/msvc/cmake/toolchain-x64-lld.cmake    cl.exe + lld-link (link.exe hang workaround)
#   -DCMAKE_TOOLCHAIN_FILE=/opt/msvc/cmake/toolchain-x64-clang.cmake  clang-cl + lld-link, no Wine for C/C++
#   /opt/msvc/cmake/ide/toolchain-x64.cmake                           for IDEs / clangd include resolution
msvc-vcpkg install zlib:x64-windows        # needs vcpkg on PATH; also :x64-windows-lld, :x64-windows-clang
```

- Wine prefix: `~/.local/share/msvc-wine/prefix`. An exported `WINEPREFIX` takes precedence.
- To use a different Wine, set `MSVC_WINE_DIR` to a directory containing `wine` and `wineserver`.
- For faster builds, keep a wineserver running: `msvc-wineserver -p`. Then run `msvc-wine wineboot` once.
- `ntlm_auth` (from samba) is put on Wine's PATH. `mspdbsrv.exe` needs it for `/Zi` debug info.
- Wine comes from nixpkgs-unstable (see `programs/msvc-wine.nix`). Stable 26.05 pairs Wine 11.0 with the wrong
  wine-mono, and creating a prefix then hangs on a "download Mono?" dialog.
- clang-cl, lld and llvm-* come from LLVM 22, because the MSVC 14.5x STL rejects older Clang.
- Debug builds compile and produce PDBs. Running a Debug `.exe` needs the debug CRT DLLs (`ucrtbased.dll`,
  `vcruntime140d.dll`), which are not included. Release builds run fine.

## Updating

1. Upstream scripts: bump `rev`/`hash` of `src` in `default.nix` (`nix run nixpkgs#nix-prefetch-github -- mstorsjo msvc-wine`).
2. MSVC/SDK: get the current installer manifest URL:
   ```sh
   curl -sL https://aka.ms/vs/18/stable/channel | jq -r '.info.productDisplayVersion, (.channelItems[] | select(.type=="Manifest") | .payloads[0].url)'
   ```
   Put the version and URL into `sdk.nix`, then update the manifest `hash` (`nix store prefetch-file <url>`).
3. Set `outputHash` in `sdk.nix` to `lib.fakeHash`, rebuild, and copy the reported hash in.
   Repeat the same step any time you change the upstream rev or `architectures`, since both change the SDK output.
4. If the AUR package changes, copy its files into `aur/` and port any `package()` changes to `default.nix`.
