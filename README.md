# QuietLock Native — Phase 1 prototype

QuietLock Native replaces the earlier .NET experiment with a native Windows application and a Rust encryption library.

- **C++20 / Win32**: small Windows desktop manager, folder dialogs, password entry, and calls into the Rust library.
- **Rust**: encrypted-vault engine exposed through a small C ABI (`quietlock_core.dll`).
- **No .NET runtime or SDK is required.**

## What this prototype does

1. Select one existing folder.
2. Create a separate encrypted vault under `%LOCALAPPDATA%\QuietLock\Vaults`.
3. Encrypt file contents in authenticated 1 MiB AES-256-GCM chunks.
4. Encrypt the directory tree and original file/folder names in an authenticated manifest.
5. Derive the vault key from the password using Argon2id (64 MiB, 3 iterations, 1 lane).
6. Verify a vault by authenticating every encrypted file.
7. Restore a vault into a new folder chosen under a parent directory.
8. Leave the source folder unchanged. Passwords are not written into the vault.

The UI intentionally says **Create encrypted copy**, not **Lock folder**. This phase does not yet provide the seamless Explorer experience.

## What is not implemented yet

- No password prompt when double-clicking an actual physical folder.
- No Windows Shell Namespace Extension / virtual Explorer folder yet.
- No live in-place editing of encrypted data from File Explorer.
- No mount/unmount drive workflow.
- No ZIP archive workflow.
- No secure deletion of the original folder or other plaintext copies.
- No protection against other applications reading the original source folder.
- No automatic inactivity lock or password recovery key.

The next major phase is a native Windows Shell Namespace Extension that presents vault contents as virtual folders. This needs its own COM/Explorer implementation and dedicated compatibility testing; the current manager is not that extension.

## Requirements to build on Windows 11

Install:

- Visual Studio 2022 Build Tools or Visual Studio with **Desktop development with C++** and a Windows 10/11 SDK.
- CMake 3.24 or newer.
- Rust stable with the `x86_64-pc-windows-msvc` target.

For Rust, use the MSVC toolchain. From PowerShell, run once if needed:

```powershell
rustup default stable-x86_64-pc-windows-msvc
rustup target add x86_64-pc-windows-msvc
```

## Build

Open PowerShell in the repository root and run:

```powershell
.\build.ps1
```

The script builds the Rust DLL in release mode, configures the native C++ project with CMake, builds the Windows application, and copies `quietlock_core.dll` beside `QuietLock.exe`.

You can also build the components separately:

```powershell
cargo build --release -p quietlock_core --target x86_64-pc-windows-msvc
cmake -S .\native -B .\build -A x64
cmake --build .\build --config Release
```

When building manually, copy `target\x86_64-pc-windows-msvc\release\quietlock_core.dll` beside `QuietLock.exe`.

## Safe first test

1. Make a disposable test folder with copied text files, pictures, large files, an empty file, and nested folders.
2. Run `QuietLock.exe` and choose **Create encrypted copy**.
3. Use a strong, unique passphrase of at least 12 characters.
4. Confirm a `.qlvault` directory is created under `%LOCALAPPDATA%\QuietLock\Vaults`.
5. Choose **Verify encrypted vault** and select that `.qlvault` folder.
6. Choose **Restore from vault** and restore under a different parent folder.
7. Compare the restored files against the disposable originals.
8. Test an incorrect password and a copy of the vault with a modified/truncated object.

Do not delete the original folder. The source remains plaintext and this prototype does not lock it.

## Vault format overview

- `header.json`: public format/KDF settings, random salt, and vault identifier. It does not contain file names.
- `manifest.qlm`: authenticated encrypted file/folder names, structure, sizes, timestamps, and per-file object identifiers.
- `objects\`: random object names; each file's contents are encrypted in independent authenticated chunks.

The password is processed by Argon2id to derive a master key. HKDF-SHA-256 derives separate keys for the manifest and individual file objects. AES-256-GCM authenticates each chunk and the manifest. The exact format is versioned; do not edit vault internals manually.

## Known prototype limitations

- No independent security audit or Windows build/test has been completed in this environment.
- The C++ app and Rust DLL must be built and tested on Windows 11 before use with real data.
- The vault does not preserve NTFS ACLs, ownership, alternate data streams, sparse-file layout, hard-link relationships, or every Windows file attribute.
- Symbolic links, junctions, and other reparse points are rejected rather than followed.
- The manifest has a 256 MiB limit.
- Large files are streamed in chunks, but verification/restoration still needs disk space appropriate to the restored data.
- File/folder names must be representable as Unicode and as safe relative paths. Some unusual Windows names may not restore.
- The encrypted objects reveal approximate file sizes through their lengths.
- A wrong password and authenticated vault tampering produce an authentication failure; there is no password-reset mechanism.

See [SECURITY.md](SECURITY.md) before testing.
