# Aplix Harness installer for Windows (PowerShell).
# Usage: irm https://raw.githubusercontent.com/STIFLEUR390/aplix-harness/main/install/install.ps1 | iex

$ErrorActionPreference = "Stop"

$Repo = "STIFLEUR390/aplix-harness"
$InstallDir = if ($env:APLIX_INSTALL_DIR) { $env:APLIX_INSTALL_DIR } else { "$env:USERPROFILE\.aplix-harness" }
$BinDir = if ($env:APLIX_BIN_DIR) { $env:APLIX_BIN_DIR } else { "$env:USERPROFILE\.local\bin" }

Write-Host "=== Aplix Harness Installer (Windows) ==="

# Check git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "git is required but not installed."
    exit 1
}

# Check cargo
if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    Write-Host "Rust is not installed. Please install Rust from https://rustup.rs"
    exit 1
}

# Check blood
if (-not (Get-Command blood -ErrorAction SilentlyContinue)) {
    Write-Host "Blood is not installed. Please install Blood first:"
    Write-Host "  https://github.com/anomalyco/blood/releases"
    Write-Host "  Then re-run this installer."
    exit 1
}

# Clone or update
if (Test-Path "$InstallDir\.git") {
    Write-Host "Updating existing installation..."
    Set-Location $InstallDir
    git pull --ff-only
} else {
    Write-Host "Cloning repository..."
    git clone "https://github.com/$Repo.git" $InstallDir
    Set-Location $InstallDir
}

# Build Rust
Write-Host "Building Rust backend..."
Set-Location "$InstallDir\rustcore"
cargo build --release
Set-Location $InstallDir

# Build Blood
Write-Host "Building Blood core..."
blood check
blood build --release

# Ensure bin dir
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

Write-Host ""
Write-Host "=== Installation complete ==="
Write-Host "Add $BinDir to your PATH if not already present."
