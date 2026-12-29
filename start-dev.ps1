<#
.SYNOPSIS
    Starts the CecilGo backend API (port 5000) and launches the Flutter web app.
.DESCRIPTION
    Ensures cecilgo-backend dependencies are installed, starts the Node/Express API
    on port 5000 if not already listening, and runs cecilgo-mobile in Chrome.
#>
param(
    [int]$WebPort = 8085,
    [string]$Device = 'chrome'
)

$ErrorActionPreference = 'Stop'
$rootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendDir = Join-Path $rootDir 'cecilgo-backend'
$mobileDir = Join-Path $rootDir 'cecilgo-mobile'

# 1. Install backend dependencies if missing
if (-not (Test-Path (Join-Path $backendDir 'node_modules'))) {
    Write-Host '[CecilGo] Installing cecilgo-backend dependencies...' -ForegroundColor Yellow
    Push-Location $backendDir
    try {
        npm install
    } finally {
        Pop-Location
    }
}

# 2. Start backend API on port 5000 if not already running
$backendListening = Get-NetTCPConnection -LocalPort 5000 -State Listen -ErrorAction SilentlyContinue
if (-not $backendListening) {
    Write-Host '[CecilGo] Starting cecilgo-backend on http://localhost:5000...' -ForegroundColor Cyan
    Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', 'npm start' -WorkingDirectory $backendDir
    Start-Sleep -Seconds 2
} else {
    Write-Host '[CecilGo] cecilgo-backend is already listening on port 5000.' -ForegroundColor Green
}

# 3. Launch Flutter web app
Write-Host "[CecilGo] Launching cecilgo-mobile on $Device (port $WebPort)..." -ForegroundColor Cyan
Push-Location $mobileDir
try {
    flutter pub get
    flutter run -d $Device --web-port $WebPort --web-hostname localhost
} finally {
    Pop-Location
}
