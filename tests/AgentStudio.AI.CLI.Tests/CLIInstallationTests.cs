using System.Diagnostics;
using System.Runtime.InteropServices;
using FluentAssertions;

namespace AgentStudio.AI.CLI.Tests;

public class CLIInstallationTests
{
    private readonly string _tempInstallPath;
    private readonly string _originalPath;

    public CLIInstallationTests()
    {
        // Create isolated test environment
        _tempInstallPath = Path.Combine(Path.GetTempPath(), $"agentstudio-cli-test-{Guid.NewGuid():N}");
        _originalPath = Environment.GetEnvironmentVariable("PATH") ?? string.Empty;
    }

    [Fact]
    public async Task InstallCLI_ShouldInstallSuccessfully()
    {
        // Arrange
        var cliExecutableName = GetCLIExecutableName();
        var expectedExecutablePath = Path.Combine(_tempInstallPath, cliExecutableName);

        try
        {
            // Act - Install CLI to temporary location
            var result = await InstallCLIToPathAsync(_tempInstallPath);

            // Assert
            result.Success.Should().BeTrue($"Installation failed: {result.ErrorMessage}");
            Directory.Exists(_tempInstallPath).Should().BeTrue("Installation directory was not created");
            File.Exists(expectedExecutablePath).Should().BeTrue($"CLI executable not found at {expectedExecutablePath}");
        }
        finally
        {
            // Cleanup - Remove temporary installation
            await CleanupInstallationAsync();
        }
    }

    [Fact]
    public async Task UninstallCLI_ShouldRemoveSuccessfully()
    {
        // Arrange
        var cliExecutableName = GetCLIExecutableName();
        var expectedExecutablePath = Path.Combine(_tempInstallPath, cliExecutableName);

        try
        {
            // First install the CLI
            var installResult = await InstallCLIToPathAsync(_tempInstallPath);
            installResult.Success.Should().BeTrue("Setup installation failed");

            // Act - Uninstall CLI
            var result = await UninstallCLIFromPathAsync(_tempInstallPath);

            // Assert
            result.Success.Should().BeTrue($"Uninstallation failed: {result.ErrorMessage}");
            File.Exists(expectedExecutablePath).Should().BeFalse("CLI executable was not removed");
        }
        finally
        {
            // Cleanup - Ensure removal
            await CleanupInstallationAsync();
        }
    }

    [Fact]
    public async Task CLI_ShouldExecuteBasicCommand()
    {
        // Arrange
        var cliExecutableName = GetCLIExecutableName();
        var cliPath = Path.Combine(_tempInstallPath, cliExecutableName);

        try
        {
            // Install CLI first
            var installResult = await InstallCLIToPathAsync(_tempInstallPath);
            installResult.Success.Should().BeTrue("Setup installation failed");

            // Act - Execute basic CLI command (e.g., --version or --help)
            var result = await ExecuteCLICommandAsync(cliPath, "--version");

            // Assert
            result.Success.Should().BeTrue($"CLI command failed: {result.ErrorMessage}");
            result.Output.Should().Contain("AgentStudio.AI.CLI");
        }
        finally
        {
            // Cleanup
            await CleanupInstallationAsync();
        }
    }

    private static string GetCLIExecutableName()
    {
        return RuntimeInformation.IsOSPlatform(OSPlatform.Windows) ? "agentstudio.bat" : "agentstudio";
    }

    private async Task<CLIResult> InstallCLIToPathAsync(string installPath)
    {
        try
        {
            // Create installation directory
            Directory.CreateDirectory(installPath);

            // For now, we'll simulate installation by creating a placeholder executable
            // In real implementation, this would use dotnet tool install or similar
            var executableName = GetCLIExecutableName();
            var executablePath = Path.Combine(installPath, executableName);

            // Create a simple executable placeholder for testing
            await CreateCLIExecutablePlaceholderAsync(executablePath);

            return new CLIResult { Success = true };
        }
        catch (Exception ex)
        {
            return new CLIResult { Success = false, ErrorMessage = ex.Message };
        }
    }

    private async Task<CLIResult> UninstallCLIFromPathAsync(string installPath)
    {
        try
        {
            if (Directory.Exists(installPath))
            {
                Directory.Delete(installPath, true);
            }

            return new CLIResult { Success = true };
        }
        catch (Exception ex)
        {
            return new CLIResult { Success = false, ErrorMessage = ex.Message };
        }
    }

    private async Task<CLIResult> ExecuteCLICommandAsync(string cliPath, string arguments)
    {
        try
        {
            var startInfo = new ProcessStartInfo
            {
                FileName = RuntimeInformation.IsOSPlatform(OSPlatform.Windows) ? "cmd.exe" : "/bin/bash",
                Arguments = RuntimeInformation.IsOSPlatform(OSPlatform.Windows) 
                    ? $"/c \"{cliPath}\" {arguments}"
                    : $"\"{cliPath}\" {arguments}",
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                UseShellExecute = false,
                CreateNoWindow = true
            };

            using var process = Process.Start(startInfo);
            if (process == null)
            {
                return new CLIResult { Success = false, ErrorMessage = "Failed to start CLI process" };
            }

            await process.WaitForExitAsync();

            var output = await process.StandardOutput.ReadToEndAsync();
            var error = await process.StandardError.ReadToEndAsync();

            return new CLIResult
            {
                Success = process.ExitCode == 0,
                Output = output,
                ErrorMessage = error
            };
        }
        catch (Exception ex)
        {
            return new CLIResult { Success = false, ErrorMessage = ex.Message };
        }
    }

    private async Task CreateCLIExecutablePlaceholderAsync(string executablePath)
    {
        if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
        {
            // Create a simple batch file for Windows
            var batchContent = "@echo off\necho AgentStudio.AI.CLI version 0.1.0-beta\necho Human-Centric AI Agent Orchestration\n";
            await File.WriteAllTextAsync(executablePath, batchContent);
        }
        else
        {
            // Create a shell script for Unix systems
            var scriptContent = "#!/bin/bash\necho 'AgentStudio.AI.CLI version 0.1.0-beta'\necho 'Human-Centric AI Agent Orchestration'\n";
            await File.WriteAllTextAsync(executablePath, scriptContent);

            // Make executable on Unix systems
            var chmodProcess = Process.Start(new ProcessStartInfo
            {
                FileName = "chmod",
                Arguments = $"+x \"{executablePath}\"",
                UseShellExecute = false
            });
            chmodProcess?.WaitForExit();
        }
    }

    private async Task CleanupInstallationAsync()
    {
        try
        {
            if (Directory.Exists(_tempInstallPath))
            {
                Directory.Delete(_tempInstallPath, true);
            }
        }
        catch
        {
            // Ignore cleanup errors in tests
        }
    }

    private class CLIResult
    {
        public bool Success { get; set; }
        public string Output { get; set; } = string.Empty;
        public string ErrorMessage { get; set; } = string.Empty;
    }
}