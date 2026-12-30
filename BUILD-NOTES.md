# Build and implementation notes

## Languages and boundaries

- `native/`: C++20 Win32 desktop manager. It uses `IFileDialog` for folder selection and a small native password dialog.
- `rust/quietlock_core/`: Rust `cdylib` containing the encrypted-copy engine.
- `native/src/quietlock_core.h`: C ABI shared by the two components.
- `build.ps1`: builds Rust first, then C++ with CMake, then places the DLL beside the EXE.

There is no .NET project or .NET runtime dependency in this native starter.

## Why this split

The Windows Explorer integration will use native Shell/COM interfaces. A C++ COM in-process component is a conventional fit for Shell integration. Rust is used for the file-format and encryption core so that memory-safe code owns the sensitive file-handling logic. The current project does not yet implement the Shell Namespace Extension.

## Before any real data is used

- Build on a clean Windows 11 VM.
- Review all Rust dependencies and lock exact resolved versions in `Cargo.lock` after the first trusted build.
- Run create/verify/restore tests with empty files, 1-byte files, exact-chunk-size files, multi-chunk files, Unicode names, deeply nested folders, read-only files, and files modified during copying.
- Test wrong passwords, truncated files, modified tags, modified headers, missing objects, duplicate paths, path traversal strings, and malformed manifests.
- Run static analysis, dependency auditing, fuzz the vault parser, and perform an independent security review.
- Verify that all failure paths remove incomplete temporary directories without touching source data.
- Keep the future Explorer extension out-of-process where possible for password UI and keep the in-process COM DLL minimal.

## Current verification status

This environment does not have Rust/Cargo or the Windows SDK/MSVC toolchain installed. The code has therefore **not been compiled or executed here**. The archive contains source and build instructions, not a verified Windows binary.
