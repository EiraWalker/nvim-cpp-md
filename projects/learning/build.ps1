param(
    [string]$name = "main"
)

$name = [System.IO.Path]::GetFileNameWithoutExtension($name)

$ErrorActionPreference = "Stop"

Push-Location $PSScriptRoot

try {
    New-Item -ItemType Directory -Force -Path build, bin | Out-Null

    if (-not (Test-Path "src/$name.cpp")) {
        throw "Source file not found: src/$name.cpp"
    }

    # 初始化MSVC 编译环境
    if (-not (Get-Command cl.exe -ErrorAction SilentlyContinue)) {

    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"

    if (-not (Test-Path $vswhere)) {
        throw "Visual Studio Installer not found."
    }

    $vsPath = & $vswhere `
        -latest `
        -products '*' `
        -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
        -property installationPath

    if (-not $vsPath) {
        throw "MSVC Build Tools not installed."
    }

    & "$vsPath\Common7\Tools\Launch-VsDevShell.ps1" `
        -Arch amd64 `
        -HostArch amd64 `
        -SkipAutomaticLocation

    if (-not (Get-Command cl.exe -ErrorAction SilentlyContinue)) {
        throw "Failed to initialize MSVC."
    }
}

# 执行编译命令
    cl.exe `
        /nologo `
        /std:c++20 `
        /EHsc `
        /W4 `
        /Zi `
        /Od `
        /utf-8 `
        /permissive- `
        /fsanitize=address `
        "src/$name.cpp" `
        "/Fo:build/$name.obj" `
        "/Fd:build/$name-compiler.pdb" `
        "/Fe:bin/$name.exe" `
        /link `
        /DEBUG `
        /INCREMENTAL:NO `
        "/PDB:build/$name.pdb"

    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    $env:ASAN_OPTIONS = "alloc_dealloc_mismatch=1"

    & ".\bin\$name.exe"
}
finally {
    Pop-Location
}
