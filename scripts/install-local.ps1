# AgentStudio.AI.CLI Local Installation Script (PowerShell)
# This script builds and installs the CLI locally for testing

param(
    [switch]$Force,
    [switch]$SkipBuild
)

Write-Host "🚀 AgentStudio.AI.CLI Local Installation Script" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# Check if dotnet is available
try {
    $dotnetVersion = dotnet --version
    Write-Host "✅ .NET SDK found: $dotnetVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ .NET SDK not found. Please install .NET 8.0 or later." -ForegroundColor Red
    exit 1
}

# Get the script directory (where this script is located)
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SolutionDir = Split-Path -Parent $ScriptDir
$ProjectPath = Join-Path $SolutionDir "src\AgentStudio.AI.CLI\AgentStudio.AI.CLI.csproj"

Write-Host "📁 Solution Directory: $SolutionDir" -ForegroundColor Yellow
Write-Host "📁 Project Path: $ProjectPath" -ForegroundColor Yellow

# Check if project file exists
if (-not (Test-Path $ProjectPath)) {
    Write-Host "❌ Project file not found: $ProjectPath" -ForegroundColor Red
    exit 1
}

# Build the project
if (-not $SkipBuild) {
    Write-Host "🔨 Building AgentStudio.AI.CLI..." -ForegroundColor Yellow
    Set-Location $SolutionDir
    
    $buildResult = dotnet build $ProjectPath --configuration Release
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Build failed!" -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ Build completed successfully!" -ForegroundColor Green
}

# Pack the project for tool installation
Write-Host "📦 Creating NuGet package..." -ForegroundColor Yellow
$packResult = dotnet pack $ProjectPath --configuration Release --output "src\bin\Release\net8.0"
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Pack failed!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Package created successfully!" -ForegroundColor Green

# Check if already installed
$installedTools = dotnet tool list --global | Select-String "agentstudio"
if ($installedTools -and -not $Force) {
    Write-Host "⚠️  AgentStudio.AI.CLI is already installed globally." -ForegroundColor Yellow
    Write-Host "   Use -Force to reinstall or 'dotnet tool uninstall -g AgentStudio.AI.CLI' to remove first." -ForegroundColor Yellow
    exit 0
}

# Uninstall existing version if Force is specified
if ($installedTools -and $Force) {
    Write-Host "🔄 Uninstalling existing version..." -ForegroundColor Yellow
    dotnet tool uninstall -g AgentStudio.AI.CLI
    if ($LASTEXITCODE -ne 0) {
        Write-Host "⚠️  Failed to uninstall existing version, continuing anyway..." -ForegroundColor Yellow
    }
}

# Install the tool
Write-Host "📦 Installing AgentStudio.AI.CLI globally..." -ForegroundColor Yellow
Set-Location $SolutionDir

$installResult = dotnet tool install -g AgentStudio.AI.CLI --add-source "src\bin\Release\net8.0"
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Installation failed!" -ForegroundColor Red
    Write-Host "   Make sure you have built the project in Release mode first." -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ AgentStudio.AI.CLI installed successfully!" -ForegroundColor Green

# Verify installation
Write-Host "🔍 Verifying installation..." -ForegroundColor Yellow
$versionResult = agentstudio version
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Installation verified!" -ForegroundColor Green
    Write-Host ""
    Write-Host "🎉 Ready to test! Try these commands:" -ForegroundColor Cyan
    Write-Host "   agentstudio version" -ForegroundColor White
    Write-Host "   agentstudio init" -ForegroundColor White
    Write-Host "   agentstudio --help" -ForegroundColor White
} else {
    Write-Host "⚠️  Installation completed but verification failed." -ForegroundColor Yellow
    Write-Host "   You may need to restart your terminal or add the tool path to your PATH." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📋 Installation Summary:" -ForegroundColor Cyan
Write-Host "   • Tool installed globally" -ForegroundColor White
Write-Host "   • Executable location: %USERPROFILE%\.dotnet\tools\agentstudio.exe" -ForegroundColor White
Write-Host "   • Package cache: %USERPROFILE%\.nuget\packages\agentstudio.ai.core" -ForegroundColor White
Write-Host "   • Tool store: %USERPROFILE%\.dotnet\tools\.store\agentstudio.cli" -ForegroundColor White
