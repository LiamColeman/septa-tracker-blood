# Builds the app on Windows into dist\septa.exe.
#   .\build.ps1         build
#   .\build.ps1 -Run    build and start it
#   .\build.ps1 -Test   run the tests
#   .\build.ps1 -Shots DIR      save screenshots from the sample answers
#   .\build.ps1 -Schedule DIR   remake data\rail.txt from SEPTA's unpacked google_rail.zip
# Needs git, LLVM (clang 19+ and lld-link), and the Visual Studio C++ Build Tools with a Windows SDK.
param([switch]$Run, [switch]$Test, [string]$Shots, [string]$Schedule)
$ErrorActionPreference = 'Stop'
$ver = '0.0.26'
$root = $PSScriptRoot
$src = Join-Path $root ".build\blood-$ver"
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Check($what) { if ($LASTEXITCODE -ne 0) { throw "$what failed (exit $LASTEXITCODE)" } }
function Need($cmd, $how) { if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) { throw "$cmd isn't on PATH. $how" } }

$bloodBin = Join-Path $env:LOCALAPPDATA 'Programs\Blood\bin'
if (Test-Path $bloodBin) { $env:PATH = "$bloodBin;$env:PATH" }
$llvm = Join-Path $env:ProgramFiles 'LLVM\bin'
if (Test-Path $llvm) { $env:PATH = "$env:PATH;$llvm" }

Need git 'Get it with: winget install Git.Git'
Need clang 'Get it with: winget install LLVM.LLVM'

if (-not (Test-Path $src)) {
    git clone -q --depth 1 --branch "v$ver" -c core.autocrlf=false -c core.eol=lf -c core.symlinks=false -c advice.detachedHead=false https://github.com/anomalyco/blood.git $src
    Check 'git clone'
}
if (-not (Get-Command blood -ErrorAction SilentlyContinue)) {
    throw "Blood isn't installed. Its official installer is now at $src\tools\install\install.ps1. Read it, then run:`n  powershell -ExecutionPolicy Bypass -File `"$src\tools\install\install.ps1`" -Version $ver"
}
$have = ("$(blood --version)" -split ' ')[1]
if ($have -ne $ver) { throw "This needs Blood $ver, but $((Get-Command blood).Source) is $have. Run: blood update" }

[IO.File]::WriteAllText("$src\workspace.blood", 'Workspace { members: ["std", "pkg/verify", "pkg/abi", "pkg/color", "pkg/gpu", "pkg/motion", "pkg/ui", "pkg/ui/tokens", "pkg/ui/authority", "pkg/ui/doc", "pkg/ui/handoff", "pkg/ui/render_plan", "pkg/septa"] }' + "`n", $utf8)
$pkg = Join-Path $src 'pkg\septa'
if (Test-Path $pkg) { Remove-Item -Recurse -Force $pkg }
New-Item -ItemType Directory -Force $pkg | Out-Null
Copy-Item -Recurse (Join-Path $root 'app') $pkg
Copy-Item -Recurse (Join-Path $root 'theme') $pkg
Copy-Item -Recurse (Join-Path $root 'dev') $pkg
$manifest = [IO.File]::ReadAllText((Join-Path $root 'package.blood'))
$manifest = $manifest -replace 'source: \.Blood, ', '' -replace ', allow_callbacks: \[[^\]]*\]', ''
[IO.File]::WriteAllText("$pkg\package.blood", $manifest, $utf8)

$env:BLOOD_STD_STORE = '0'
if ($Schedule) { $Schedule = (Resolve-Path $Schedule).Path }
if ($Shots) { New-Item -ItemType Directory -Force $Shots | Out-Null; $Shots = (Resolve-Path $Shots).Path }
Push-Location $src
try {
    if ($Test) { blood test pkg/septa; Check 'blood test'; return }
    if ($Schedule) {
        New-Item -ItemType Directory -Force (Join-Path $root 'data') | Out-Null
        $tool = Join-Path $root '.build\schedule.exe'
        blood build septa.schedule.main -o $tool; Check 'blood build'
        & $tool $Schedule (Join-Path $root 'data\rail.txt'); Check 'schedule'
        return
    }
    if ($Shots) {
        $tool = Join-Path $root '.build\shots.exe'
        blood build septa.shots.main -o $tool; Check 'blood build'
        Push-Location $root
        try { & $tool $Shots; Check 'shots' } finally { Pop-Location }
        return
    }
    $dist = Join-Path $root 'dist'
    New-Item -ItemType Directory -Force $dist | Out-Null
    blood build septa.main -o (Join-Path $dist 'septa.exe'); Check 'blood build'
    Copy-Item -Recurse -Force (Join-Path $root 'fonts') $dist
    Copy-Item -Recurse -Force (Join-Path $root 'data') $dist
    Write-Host "Built $dist\septa.exe"
} finally { Pop-Location }
if ($Run) { & (Join-Path $root 'dist\septa.exe') }
