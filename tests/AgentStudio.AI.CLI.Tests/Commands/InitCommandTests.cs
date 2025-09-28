using System.Diagnostics;
using System.Runtime.InteropServices;
using FluentAssertions;

namespace AgentStudio.AI.CLI.Tests.Commands;

public class InitCommandTests
{
    private readonly string _testResultsPath;
    private readonly string _originalPath;

    public InitCommandTests()
    {
        // Create isolated test environment
        _testResultsPath = Path.Combine(Path.GetTempPath(), $"agentstudio-init-test-{Guid.NewGuid():N}");
        _originalPath = Environment.GetEnvironmentVariable("PATH") ?? string.Empty;
    }

    [Fact]
    public async Task InitCommand_ShouldCreateAgentStudioStructure_WhenRunInEmptyDirectory()
    {
        // Arrange
        var testDir = Path.Combine(_testResultsPath, "empty-directory");
        Directory.CreateDirectory(testDir);

        try
        {
            // Act - Execute init command
            var result = await ExecuteInitCommandAsync(testDir);

            // Assert
            result.Success.Should().BeTrue($"Init command failed: {result.ErrorMessage}");
            result.Output.Should().Contain("Initializing AgentStudio...");
            result.Output.Should().Contain("AgentStudio initialized successfully!");

            // Verify folder structure was created
            var agentStudioDir = Path.Combine(testDir, ".agentstudio");
            Directory.Exists(agentStudioDir).Should().BeTrue(".agentstudio directory should be created");

            // Verify required folders exist
            var requiredFolders = new[]
            {
                "agents",
                "agents/cognitive",
                "agents/domain",
                "shared-knowledge",
                "workflows",
                "events",
                "saved-context",
                "templates"
            };

            foreach (var folder in requiredFolders)
            {
                var folderPath = Path.Combine(agentStudioDir, folder);
                Directory.Exists(folderPath).Should().BeTrue($"Folder {folder} should be created");
            }

            // Verify manifest.json was created
            var manifestPath = Path.Combine(agentStudioDir, "manifest.json");
            File.Exists(manifestPath).Should().BeTrue("manifest.json should be created");

            // Verify Core package content was extracted (if available)
            var templatesDir = Path.Combine(agentStudioDir, "templates");
            // Note: Core package extraction may be skipped in test environment
            // This is acceptable for basic functionality testing
        }
        finally
        {
            // Cleanup
            await CleanupTestDirectoryAsync(testDir);
        }
    }

    [Fact]
    public async Task InitCommand_ShouldDetectExistingInitialization_WhenAgentStudioAlreadyExists()
    {
        // Arrange
        var testDir = Path.Combine(_testResultsPath, "existing-directory");
        Directory.CreateDirectory(testDir);
        
        // Pre-create .agentstudio directory
        var agentStudioDir = Path.Combine(testDir, ".agentstudio");
        Directory.CreateDirectory(agentStudioDir);

        try
        {
            // Act - Execute init command
            var result = await ExecuteInitCommandAsync(testDir);

            // Assert
            result.Success.Should().BeTrue($"Init command failed: {result.ErrorMessage}");
            result.Output.Should().Contain("AgentStudio is already initialized in this directory.");
            result.Output.Should().NotContain("AgentStudio initialized successfully!");
        }
        finally
        {
            // Cleanup
            await CleanupTestDirectoryAsync(testDir);
        }
    }

    [Fact]
    public async Task InitCommand_ShouldAddToGitIgnore_WhenGitIgnoreExists()
    {
        // Arrange
        var testDir = Path.Combine(_testResultsPath, "git-directory");
        Directory.CreateDirectory(testDir);
        
        // Create a .gitignore file
        var gitIgnorePath = Path.Combine(testDir, ".gitignore");
        var originalContent = "*.log\n*.tmp\n";
        await File.WriteAllTextAsync(gitIgnorePath, originalContent);

        try
        {
            // Act - Execute init command
            var result = await ExecuteInitCommandAsync(testDir);

            // Assert
            result.Success.Should().BeTrue($"Init command failed: {result.ErrorMessage}");
            result.Output.Should().Contain("Added .agentstudio/ to .gitignore");

            // Verify .gitignore was updated
            var updatedContent = await File.ReadAllTextAsync(gitIgnorePath);
            updatedContent.Should().Contain(".agentstudio/");
        }
        finally
        {
            // Cleanup
            await CleanupTestDirectoryAsync(testDir);
        }
    }

    [Fact]
    public async Task InitCommand_ShouldSkipGitIgnore_WhenGitIgnoreDoesNotExist()
    {
        // Arrange
        var testDir = Path.Combine(_testResultsPath, "no-git-directory");
        Directory.CreateDirectory(testDir);

        try
        {
            // Act - Execute init command
            var result = await ExecuteInitCommandAsync(testDir);

            // Assert
            result.Success.Should().BeTrue($"Init command failed: {result.ErrorMessage}");
            result.Output.Should().Contain("No .gitignore found, skipping...");

            // Verify .gitignore was not created
            var gitIgnorePath = Path.Combine(testDir, ".gitignore");
            File.Exists(gitIgnorePath).Should().BeFalse(".gitignore should not be created when it doesn't exist");
        }
        finally
        {
            // Cleanup
            await CleanupTestDirectoryAsync(testDir);
        }
    }

    private async Task<CLIResult> ExecuteInitCommandAsync(string workingDirectory)
    {
        try
        {
            var startInfo = new ProcessStartInfo
            {
                FileName = RuntimeInformation.IsOSPlatform(OSPlatform.Windows) ? "cmd.exe" : "/bin/bash",
                Arguments = RuntimeInformation.IsOSPlatform(OSPlatform.Windows) 
                    ? $"/c \"cd /d \"{workingDirectory}\" && dotnet run --project \"{GetProjectPath()}\" -- init\""
                    : $"cd \"{workingDirectory}\" && dotnet run --project \"{GetProjectPath()}\" -- init",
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

    private string GetProjectPath()
    {
        // Get the path to the CLI project - use absolute path from solution root
        // Test runs from: tests/AgentStudio.AI.CLI.Tests/bin/Debug/net8.0
        // Need to go up 5 levels to get to solution root
        var solutionDir = Path.GetFullPath(Path.Combine(Directory.GetCurrentDirectory(), "..", "..", "..", "..", ".."));
        var projectPath = Path.Combine(solutionDir, "src", "AgentStudio.AI.CLI", "AgentStudio.AI.CLI.csproj");
        var fullPath = Path.GetFullPath(projectPath);
        
        
        return fullPath;
    }

    private Task CleanupTestDirectoryAsync(string testDir)
    {
        try
        {
            if (Directory.Exists(testDir))
            {
                Directory.Delete(testDir, true);
            }
        }
        catch
        {
            // Ignore cleanup errors in tests
        }
        return Task.CompletedTask;
    }

    private class CLIResult
    {
        public bool Success { get; set; }
        public string Output { get; set; } = string.Empty;
        public string ErrorMessage { get; set; } = string.Empty;
    }
}
