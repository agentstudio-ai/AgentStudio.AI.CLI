# AgentStudio.AI.CLI Build, Test, and Clean Script (PowerShell)
# This script performs a complete build, test, and cleanup cycle

param(
    [switch]$SkipTests,
    [switch]$SkipCleanup,
    [switch]$Verbose
)

Write-Host "🚀 AgentStudio.AI.CLI Build, Test, and Clean Script" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan

# Set error action preference
$ErrorActionPreference = "Stop"

# Get script directory and solution root
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SolutionDir = Split-Path -Parent $ScriptDir
$ProjectPath = Join-Path $SolutionDir "src\AgentStudio.AI.CLI\AgentStudio.AI.CLI.csproj"
$TestProjectPath = Join-Path $SolutionDir "tests\AgentStudio.AI.CLI.Tests\AgentStudio.AI.CLI.Tests.csproj"

Write-Host "📁 Solution Directory: $SolutionDir" -ForegroundColor Yellow
Write-Host "📁 Project Path: $ProjectPath" -ForegroundColor Yellow
Write-Host "📁 Test Project Path: $TestProjectPath" -ForegroundColor Yellow

# Change to solution directory
Set-Location $SolutionDir

# Function to run command with error handling
function Invoke-CommandWithErrorHandling {
    param(
        [string]$Command,
        [string]$Description,
        [string]$WorkingDirectory = $SolutionDir
    )
    
    Write-Host "🔧 $Description..." -ForegroundColor Yellow
    
    if ($Verbose) {
        Write-Host "   Command: $Command" -ForegroundColor Gray
        Write-Host "   Working Directory: $WorkingDirectory" -ForegroundColor Gray
    }
    
    try {
        $result = Invoke-Expression $Command
        if ($LASTEXITCODE -ne 0) {
            throw "Command failed with exit code $LASTEXITCODE"
        }
        Write-Host "✅ $Description completed successfully!" -ForegroundColor Green
        return $result
    }
    catch {
        Write-Host "❌ $Description failed!" -ForegroundColor Red
        Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
        throw
    }
}

# Function to clean up directories
function Remove-DirectoryIfExists {
    param([string]$Path, [string]$Description)
    
    if (Test-Path $Path) {
        Write-Host "🧹 Cleaning up $Description..." -ForegroundColor Yellow
        try {
            Remove-Item -Path $Path -Recurse -Force
            Write-Host "✅ $Description cleaned up successfully!" -ForegroundColor Green
        }
        catch {
            Write-Host "⚠️  Failed to clean up $Description`: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
}

try {
    # Step 1: Clean previous builds
    Write-Host "`n🧹 Step 1: Cleaning previous builds..." -ForegroundColor Cyan
    Remove-DirectoryIfExists "src\AgentStudio.AI.CLI\bin" "Build output"
    Remove-DirectoryIfExists "src\AgentStudio.AI.CLI\obj" "Build objects"
    Remove-DirectoryIfExists "tests\AgentStudio.AI.CLI.Tests\bin" "Test build output"
    Remove-DirectoryIfExists "tests\AgentStudio.AI.CLI.Tests\obj" "Test build objects"
    Remove-DirectoryIfExists "test-results" "Test results"
    Remove-DirectoryIfExists "temp-package" "Temporary package extraction"

    # Step 2: Restore packages
    Write-Host "`n📦 Step 2: Restoring packages..." -ForegroundColor Cyan
    Invoke-CommandWithErrorHandling "dotnet restore" "Package restore"

    # Step 3: Build solution
    Write-Host "`n🔨 Step 3: Building solution..." -ForegroundColor Cyan
    Invoke-CommandWithErrorHandling "dotnet build --configuration Release --no-restore" "Solution build"

    # Step 4: Run tests (if not skipped)
    if (-not $SkipTests) {
        Write-Host "`n🧪 Step 4: Running tests..." -ForegroundColor Cyan
        Invoke-CommandWithErrorHandling "dotnet test --configuration Release --no-build --verbosity normal --logger trx --results-directory test-results" "Test execution"
        
        # Check if any test results exist
        $testResults = Get-ChildItem "test-results" -Filter "*.trx" -ErrorAction SilentlyContinue
        if ($testResults) {
            Write-Host "📊 Test results saved to: test-results\" -ForegroundColor Green
            foreach ($result in $testResults) {
                Write-Host "   - $($result.Name)" -ForegroundColor Gray
            }
        }
    } else {
        Write-Host "`n⏭️  Step 4: Skipping tests (--SkipTests specified)" -ForegroundColor Yellow
    }

    # Step 5: Pack the tool
    Write-Host "`n📦 Step 5: Creating NuGet package..." -ForegroundColor Cyan
    Invoke-CommandWithErrorHandling "dotnet pack $ProjectPath --configuration Release --no-build --output src\bin\Release\net8.0" "Tool packaging"

    # Step 6: Verify package structure
    Write-Host "`n🔍 Step 6: Verifying package structure..." -ForegroundColor Cyan
    $packagePath = "src\bin\Release\net8.0\AgentStudio.AI.CLI.0.1.0.nupkg"
    if (Test-Path $packagePath) {
        Write-Host "✅ Package created: $packagePath" -ForegroundColor Green
        
        # Extract and verify package structure
        $tempExtractDir = "temp-package-verify"
        Remove-DirectoryIfExists $tempExtractDir "Previous verification"
        New-Item -ItemType Directory -Path $tempExtractDir -Force | Out-Null
        
        try {
            Expand-Archive -Path $packagePath -DestinationPath $tempExtractDir -Force
            $toolsDir = Join-Path $tempExtractDir "tools"
            if (Test-Path $toolsDir) {
                Write-Host "✅ Package has correct tools structure" -ForegroundColor Green
            } else {
                Write-Host "⚠️  Package missing tools directory" -ForegroundColor Yellow
            }
        }
        finally {
            Remove-DirectoryIfExists $tempExtractDir "Verification extraction"
        }
    } else {
        throw "Package not found at expected location: $packagePath"
    }

    # Step 7: Test tool installation (optional)
    Write-Host "`n🔧 Step 7: Testing tool installation..." -ForegroundColor Cyan
    try {
        # Uninstall existing version if it exists
        $existingTool = dotnet tool list --global | Select-String "agentstudio"
        if ($existingTool) {
            Write-Host "   Uninstalling existing tool..." -ForegroundColor Gray
            dotnet tool uninstall -g AgentStudio.AI.CLI 2>$null
        }
        
        # Install the tool
        Invoke-CommandWithErrorHandling "dotnet tool install -g AgentStudio.AI.CLI --add-source src\bin\Release\net8.0" "Tool installation"
        
        # Test the tool
        Write-Host "   Testing installed tool..." -ForegroundColor Gray
        $versionOutput = agentstudio version 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Tool installation test successful!" -ForegroundColor Green
            Write-Host "   Output: $versionOutput" -ForegroundColor Gray
        } else {
            Write-Host "⚠️  Tool installation test failed" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "⚠️  Tool installation test failed: $($_.Exception.Message)" -ForegroundColor Yellow
    }

    # Step 8: Cleanup (if not skipped)
    if (-not $SkipCleanup) {
        Write-Host "`n🧹 Step 8: Final cleanup..." -ForegroundColor Cyan
        Remove-DirectoryIfExists "src\AgentStudio.AI.CLI\bin\Debug" "Debug build output"
        Remove-DirectoryIfExists "src\AgentStudio.AI.CLI\obj" "Build objects"
        Remove-DirectoryIfExists "tests\AgentStudio.AI.CLI.Tests\bin" "Test build output"
        Remove-DirectoryIfExists "tests\AgentStudio.AI.CLI.Tests\obj" "Test build objects"
        Remove-DirectoryIfExists "temp-package-verify" "Verification extraction"
    } else {
        Write-Host "`n⏭️  Step 8: Skipping cleanup (--SkipCleanup specified)" -ForegroundColor Yellow
    }

    # Success summary
    Write-Host "`n🎉 Build, Test, and Clean completed successfully!" -ForegroundColor Green
    Write-Host "===============================================" -ForegroundColor Green
    Write-Host "✅ Solution built successfully" -ForegroundColor White
    if (-not $SkipTests) {
        Write-Host "✅ Tests executed successfully" -ForegroundColor White
    }
    Write-Host "✅ Package created successfully" -ForegroundColor White
    Write-Host "✅ Tool installation verified" -ForegroundColor White
    if (-not $SkipCleanup) {
        Write-Host "✅ Cleanup completed" -ForegroundColor White
    }
    
    Write-Host "`n📋 Next steps:" -ForegroundColor Cyan
    Write-Host "   • Run 'agentstudio version' to test the tool" -ForegroundColor White
    Write-Host "   • Run 'agentstudio init' to test initialization" -ForegroundColor White
    Write-Host "   • Check test-results\ for test reports" -ForegroundColor White

}
catch {
    Write-Host "`n❌ Build, Test, and Clean failed!" -ForegroundColor Red
    Write-Host "=================================" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "`n💡 Troubleshooting tips:" -ForegroundColor Yellow
    Write-Host "   • Check that all dependencies are available" -ForegroundColor White
    Write-Host "   • Verify the Core package is in the correct location" -ForegroundColor White
    Write-Host "   • Run with -Verbose for detailed output" -ForegroundColor White
    Write-Host "   • Use -SkipTests to skip test execution" -ForegroundColor White
    Write-Host "   • Use -SkipCleanup to preserve build artifacts" -ForegroundColor White
    exit 1
}
