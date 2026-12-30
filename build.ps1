$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

Write-Host '[1/3] Building Rust encryption library...'
cargo build --release -p quietlock_core --target x86_64-pc-windows-msvc

Write-Host '[2/3] Configuring and building the native Windows app...'
cmake -S .\native -B .\build -A x64
cmake --build .\build --config Release

Write-Host '[3/3] Copying Rust DLL next to QuietLock.exe...'
$dll = Join-Path $root 'target\x86_64-pc-windows-msvc\release\quietlock_core.dll'
if (-not (Test-Path $dll)) {
    throw "Rust DLL not found at $dll"
}
$exe = Get-ChildItem (Join-Path $root 'build') -Filter 'QuietLock.exe' -Recurse | Select-Object -First 1
if ($null -eq $exe) {
    throw 'QuietLock.exe was not produced by the CMake build.'
}
Copy-Item -LiteralPath $dll -Destination $exe.DirectoryName -Force
Write-Host "Build complete: $($exe.FullName)"
