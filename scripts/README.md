# AgentStudio.AI.CLI Scripts

This directory contains various scripts for building, testing, and installing the AgentStudio.AI.CLI locally.

## Scripts

### Installation Scripts

- **PowerShell**: `install-local.ps1` - Install CLI locally for testing
- **Bash**: `install-local.sh` - Cross-platform installation

### Build, Test, and Clean Scripts

- **PowerShell**: `build-test-clean.ps1` - Complete CI/CD-style workflow
- **Bash**: `build-test-clean.sh` - Cross-platform build/test/clean workflow

## Options

### Installation Scripts

- `--force` / `-Force`: Force reinstall even if already installed
- `--skip-build` / `-SkipBuild`: Skip the build step (useful if already built)
- `--help` / `-h`: Show help information

### Build, Test, and Clean Scripts

- `--skip-tests` / `-SkipTests`: Skip running tests
- `--skip-cleanup` / `-SkipCleanup`: Skip cleanup step
- `--verbose` / `-Verbose`: Show detailed output
- `--help` / `-h`: Show help information

## What the Scripts Do

### Installation Scripts

1. **Check Prerequisites**: Verify .NET SDK is installed
2. **Build Project**: Compile the CLI in Release mode
3. **Install Globally**: Install as a global .NET tool
4. **Verify Installation**: Test that the tool works correctly

### Build, Test, and Clean Scripts

1. **Clean Previous Builds**: Remove old build artifacts
2. **Restore Packages**: Download all dependencies
3. **Build Solution**: Compile the entire solution
4. **Run Tests**: Execute all unit tests (optional)
5. **Pack Tool**: Create NuGet package for installation
6. **Verify Package**: Check package structure is correct
7. **Test Installation**: Install and verify tool works
8. **Cleanup**: Remove temporary files and artifacts

## Usage Examples

### Installation Scripts

#### Windows (PowerShell)

```powershell
# Basic installation
.\scripts\install-local.ps1

# Force reinstall
.\scripts\install-local.ps1 -Force

# Skip build (if already built)
.\scripts\install-local.ps1 -SkipBuild
```

#### Linux/macOS (Bash)

```bash
# Basic installation
./scripts/install-local.sh

# Force reinstall
./scripts/install-local.sh --force

# Skip build (if already built)
./scripts/install-local.sh --skip-build
```

### Build, Test, and Clean Scripts

#### Windows (PowerShell)

```powershell
# Complete workflow
.\scripts\build-test-clean.ps1

# Skip tests
.\scripts\build-test-clean.ps1 -SkipTests

# Skip cleanup (keep artifacts)
.\scripts\build-test-clean.ps1 -SkipCleanup

# Verbose output
.\scripts\build-test-clean.ps1 -Verbose
```

#### Linux/macOS (Bash)

```bash
# Complete workflow
./scripts/build-test-clean.sh

# Skip tests
./scripts/build-test-clean.sh --skip-tests

# Skip cleanup (keep artifacts)
./scripts/build-test-clean.sh --skip-cleanup

# Verbose output
./scripts/build-test-clean.sh --verbose
```

## After Installation

Once installed, you can test the CLI:

```bash
# Check version
agentstudio version

# Initialize a project
mkdir test-project
cd test-project
agentstudio init

# Get help
agentstudio --help
```

## Troubleshooting

### Installation Fails

- Make sure .NET 8.0+ SDK is installed
- Ensure the project builds successfully first
- Try running with `--force` to reinstall

### Tool Not Found After Installation

- Restart your terminal
- Check if the tool path is in your PATH environment variable
- On Windows: `%USERPROFILE%\.dotnet\tools`
- On Linux/macOS: `~/.dotnet/tools`

### Core Package Not Found

- The CLI will automatically download the Core package on first use
- Check your internet connection
- Verify NuGet package source is accessible

## File Locations

After installation, you can find:

- **Executable**: `~/.dotnet/tools/agentstudio` (Linux/macOS) or `%USERPROFILE%\.dotnet\tools\agentstudio.exe` (Windows)
- **Tool Package**: `~/.dotnet/tools/.store/agentstudio.cli` (Linux/macOS) or `%USERPROFILE%\.dotnet\tools\.store\agentstudio.cli` (Windows)
- **Core Package Cache**: `~/.nuget/packages/agentstudio.ai.core` (Linux/macOS) or `%USERPROFILE%\.nuget\packages\agentstudio.ai.core` (Windows)
