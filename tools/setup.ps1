# setup (Windows): installs Node.js, and MinGit if Git is missing, into .tools\ inside this folder.
# No admin rights, no system changes. Safe to re-run: it repairs a partial install.
param([string]$Offline = "")

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$Root = Split-Path -Parent $PSScriptRoot
$Tools = Join-Path $Root ".tools"
$Downloads = Join-Path $Tools "downloads"
$LogFile = Join-Path $Root "setup.log"
$LiveRepo = "https://github.com/SouthshoreTrading/AITrainingSession"

function Write-Log([string]$Message) {
  Add-Content -Path $LogFile -Value ("[{0:HH:mm:ss}] {1}" -f (Get-Date), $Message) -Encoding UTF8
  Write-Host $Message
}

function Stop-Setup([string]$Message, [string]$Fix) {
  Write-Log "FAIL: $Message"
  if ($Fix) { Write-Log "Fix: $Fix" }
  exit 1
}

# .NET is used instead of Get-FileHash and Expand-Archive, which can be missing when
# Windows PowerShell inherits a PowerShell 7 module path.
function Get-Sha256([string]$Path) {
  $stream = [IO.File]::OpenRead($Path)
  try {
    $hash = [Security.Cryptography.SHA256]::Create().ComputeHash($stream)
    return ([BitConverter]::ToString($hash) -replace "-", "").ToUpper()
  } finally { $stream.Dispose() }
}

function Get-Archive([string]$Name, [string]$Url, [string]$Sha256) {
  $target = Join-Path $Downloads $Name
  if ((Test-Path $target) -and ((Get-Sha256 $target) -eq $Sha256.ToUpper())) {
    Write-Log "  $Name already downloaded and verified."
    return $target
  }
  if ($Offline) {
    $source = Join-Path $Offline $Name
    if (-not (Test-Path $source)) {
      Stop-Setup "$Name is not in the offline folder $Offline" "Check the folder you unzipped the offline bundle into."
    }
    Copy-Item $source $target -Force
  } else {
    Write-Log "  Downloading $Name ..."
    try {
      Invoke-WebRequest -Uri $Url -OutFile $target -UseBasicParsing
    } catch {
      Stop-Setup "Download blocked: $Url" "Run setup -Offline FOLDER with the offline bundle from the link in the Teams chat."
    }
  }
  if ((Get-Sha256 $target) -ne $Sha256.ToUpper()) {
    Remove-Item $target -Force
    Stop-Setup "Checksum mismatch; the file has been deleted: $Name" "Run setup again."
  }
  Write-Log "  $Name verified."
  return $target
}

function Expand-Zip([string]$Zip, [string]$Destination) {
  New-Item -ItemType Directory -Force $Destination | Out-Null
  $tar = Join-Path $env:SystemRoot "System32\tar.exe"
  if (Test-Path $tar) {
    & $tar -xf $Zip -C $Destination
    if ($LASTEXITCODE -eq 0) { return }
  }
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::ExtractToDirectory($Zip, $Destination)
}

# The [setup-started] marker lets setup.cmd tell a blocked script from a failed one.
Set-Content -Path $LogFile -Value ("[{0:HH:mm:ss}] [setup-started]" -f (Get-Date)) -Encoding UTF8
Write-Host "Setting up the workshop tools in $Tools"
New-Item -ItemType Directory -Force $Downloads | Out-Null
$versions = Get-Content (Join-Path $PSScriptRoot "versions.json") -Raw | ConvertFrom-Json
$platform = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "win-arm64" } else { "win-x64" }
Write-Log "Platform: $platform; offline folder: $(if ($Offline) { $Offline } else { 'none' })"

# 1. Node.js
$nodeExe = Join-Path $Tools "node\node.exe"
$wanted = "v" + $versions.node.version
$installed = if (Test-Path $nodeExe) { (& $nodeExe --version) } else { "" }
if ($installed -eq $wanted) {
  Write-Log "Node.js is already installed: $wanted"
} else {
  Write-Log "Installing Node.js $wanted ..."
  $file = $versions.node.files.$platform
  $zip = Get-Archive $file.name ($versions.node.baseUrl + $file.name) $file.sha256
  $staging = Join-Path $Tools "staging"
  Remove-Item $staging, (Join-Path $Tools "node") -Recurse -Force -ErrorAction SilentlyContinue
  Expand-Zip $zip $staging
  Move-Item (Join-Path $staging ([IO.Path]::GetFileNameWithoutExtension($file.name))) (Join-Path $Tools "node")
  Remove-Item $staging -Recurse -Force
  Write-Log "Node.js installed: $((& $nodeExe --version))"
}

# 2. Git: use the installed one, otherwise MinGit inside .tools\
$gitExe = (Get-Command git -ErrorAction SilentlyContinue).Source
$minGit = Join-Path $Tools "git\cmd\git.exe"
if ($gitExe) {
  Write-Log "Using installed Git: $gitExe"
} elseif (Test-Path $minGit) {
  $gitExe = $minGit
  Write-Log "MinGit is already installed."
} else {
  Write-Log "Git is missing; installing MinGit $($versions.mingit.version) ..."
  $file = $versions.mingit.files.$platform
  $zip = Get-Archive $file.name ($versions.mingit.baseUrl + $file.name) $file.sha256
  Remove-Item (Join-Path $Tools "git") -Recurse -Force -ErrorAction SilentlyContinue
  Expand-Zip $zip (Join-Path $Tools "git")
  $gitExe = $minGit
  Write-Log "MinGit installed."
}

# 3. ZIP route: connect the folder to the course repository so sync works
if (-not (Test-Path (Join-Path $Root ".git"))) {
  Write-Log "Connecting this folder to $LiveRepo ..."
  Push-Location $Root
  try {
    & $gitExe init -q -b main
    & $gitExe remote add origin "$LiveRepo.git"
    & $gitExe fetch -q origin main
    if ($LASTEXITCODE -ne 0) { Stop-Setup "Could not reach $LiveRepo" "Check your connection; sync will not work until this succeeds." }
    & $gitExe reset -q origin/main
    & $gitExe branch -q --set-upstream-to=origin/main main
  } finally { Pop-Location }
  Write-Log "Folder connected."
}

# 4. Check
Write-Log "Running check ..."
# Captured and written as UTF-8: Tee-Object in Windows PowerShell would write UTF-16 into the log.
$checkOutput = & $nodeExe --disable-warning=ExperimentalWarning (Join-Path $PSScriptRoot "check.ts")
$checkExit = $LASTEXITCODE
$checkOutput | ForEach-Object { Write-Host $_ }
Add-Content -Path $LogFile -Value $checkOutput -Encoding UTF8
if ($checkExit -ne 0) {
  Write-Log "FAIL: check did not pass."
  Write-Log "Fix: post setup.log in the Teams chat."
  exit 1
}
Write-Log "Setup finished. Next: run show."
exit 0
