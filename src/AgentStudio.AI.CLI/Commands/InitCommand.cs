using System.CommandLine;
using System.Diagnostics;
using System.IO.Compression;
using Spectre.Console;

namespace AgentStudio.AI.CLI.Commands;

public static class InitCommand
{
    public static Command CreateCommand()
    {
        var initCommand = new Command("init", "Initialize .agentstudio folder structure");
        initCommand.SetHandler(async () =>
        {
            await InitializeAgentStudioAsync();
        });

        return initCommand;
    }

    private static async Task InitializeAgentStudioAsync()
    {
        try
        {
            AnsiConsole.MarkupLine("[blue]Initializing AgentStudio...[/]");

            // Check if already initialized
            if (Directory.Exists(".agentstudio"))
            {
                AnsiConsole.MarkupLine("[yellow]AgentStudio is already initialized in this directory.[/]");
                return;
            }

            // Create .agentstudio folder structure
            await CreateFolderStructureAsync();

            // Extract Core package contents
            await ExtractCorePackageAsync();

            // Add to .gitignore if it exists
            await AddToGitIgnoreAsync();

            AnsiConsole.MarkupLine("[green]✅ AgentStudio initialized successfully![/]");
            AnsiConsole.MarkupLine("[dim]Run 'agentstudio domains list' to see available domain packages.[/]");
        }
        catch (Exception ex)
        {
            AnsiConsole.MarkupLine($"[red]❌ Failed to initialize AgentStudio: {ex.Message}[/]");
        }
    }

    private static async Task CreateFolderStructureAsync()
    {
        var folders = new[]
        {
            ".agentstudio",
            ".agentstudio/agents",
            ".agentstudio/agents/cognitive",
            ".agentstudio/agents/domain",
            ".agentstudio/shared-knowledge",
            ".agentstudio/workflows",
            ".agentstudio/events",
            ".agentstudio/saved-context",
            ".agentstudio/templates"
        };

        foreach (var folder in folders)
        {
            Directory.CreateDirectory(folder);
            AnsiConsole.MarkupLine($"[dim]Created: {folder}[/]");
        }

        // Create a basic manifest file
        await CreateManifestFileAsync();
    }

    private static async Task CreateManifestFileAsync()
    {
        var manifest = new
        {
            version = "1.0.0",
            initialized = DateTime.UtcNow.ToString("yyyy-MM-ddTHH:mm:ssZ"),
            packages = new
            {
                domains = new object[0],
                cognitives = new object[0],
                sharedKnowledge = new object[0],
                workflows = new object[0]
            }
        };

        var manifestJson = System.Text.Json.JsonSerializer.Serialize(manifest, new System.Text.Json.JsonSerializerOptions
        {
            WriteIndented = true
        });

        await File.WriteAllTextAsync(".agentstudio/manifest.json", manifestJson);
        AnsiConsole.MarkupLine("[dim]Created: .agentstudio/manifest.json[/]");
    }

    private static async Task AddToGitIgnoreAsync()
    {
        const string gitIgnorePath = ".gitignore";
        const string agentStudioEntry = ".agentstudio/";

        if (!File.Exists(gitIgnorePath))
        {
            AnsiConsole.MarkupLine("[dim]No .gitignore found, skipping...[/]");
            return;
        }

        var gitIgnoreContent = await File.ReadAllTextAsync(gitIgnorePath);
        
        if (gitIgnoreContent.Contains(agentStudioEntry))
        {
            AnsiConsole.MarkupLine("[dim].agentstudio/ already in .gitignore[/]");
            return;
        }

        // Add .agentstudio/ to .gitignore
        var updatedContent = gitIgnoreContent.TrimEnd() + Environment.NewLine + agentStudioEntry + Environment.NewLine;
        await File.WriteAllTextAsync(gitIgnorePath, updatedContent);
        AnsiConsole.MarkupLine("[dim]Added .agentstudio/ to .gitignore[/]");
    }

    private static async Task ExtractCorePackageAsync()
    {
        try
        {
            AnsiConsole.MarkupLine("[blue]Setting up Core package contents...[/]");

            // Try to find Core package in NuGet cache first
            var corePackagePath = await FindCorePackageInCacheAsync();
            
            if (string.IsNullOrEmpty(corePackagePath))
            {
                // Core package not found in cache, try to download it
                AnsiConsole.MarkupLine("[yellow]Core package not found in cache. Attempting to download...[/]");
                corePackagePath = await DownloadCorePackageAsync();
            }

            if (string.IsNullOrEmpty(corePackagePath))
            {
                AnsiConsole.MarkupLine("[yellow]⚠️  Could not locate Core package. Skipping core package content extraction.[/]");
                AnsiConsole.MarkupLine("[dim]Continuing with basic initialization...[/]");
                return;
            }

            AnsiConsole.MarkupLine("[blue]Extracting Core package contents...[/]");

            // Extract the NuGet package
            using var archive = ZipFile.OpenRead(corePackagePath);
            
            foreach (var entry in archive.Entries)
            {
                // Skip directories and non-content files
                if (entry.FullName.EndsWith("/") || 
                    !entry.FullName.StartsWith("content/") ||
                    entry.FullName.Contains("_rels/") ||
                    entry.FullName.Contains("[Content_Types].xml"))
                    continue;

                // Extract content files to .agentstudio folder
                var relativePath = entry.FullName.Substring("content/".Length);
                var targetPath = Path.Combine(".agentstudio", relativePath);
                
                // Ensure target directory exists
                var targetDir = Path.GetDirectoryName(targetPath);
                if (!string.IsNullOrEmpty(targetDir))
                {
                    Directory.CreateDirectory(targetDir);
                }

                // Extract the file
                entry.ExtractToFile(targetPath, overwrite: true);
                AnsiConsole.MarkupLine($"[dim]Extracted: {relativePath}[/]");
            }

            AnsiConsole.MarkupLine("[green]✅ Core package contents extracted successfully![/]");
        }
        catch (Exception ex)
        {
            AnsiConsole.MarkupLine($"[yellow]⚠️  Failed to extract Core package contents: {ex.Message}[/]");
            AnsiConsole.MarkupLine("[dim]Continuing with basic initialization...[/]");
        }
    }

    private static Task<string> FindCorePackageInCacheAsync()
    {
        try
        {
            var userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
            var nugetCache = Path.Combine(userProfile, ".nuget", "packages", "agentstudio.ai.core");
            
            if (!Directory.Exists(nugetCache))
                return Task.FromResult(string.Empty);

            // Find the latest version directory
            var versionDirs = Directory.GetDirectories(nugetCache);
            if (versionDirs.Length == 0)
                return Task.FromResult(string.Empty);

            var latestVersion = versionDirs
                .Select(Path.GetFileName)
                .Where(v => !string.IsNullOrEmpty(v))
                .OrderByDescending(v => 
                {
                    // Parse version, handling pre-release versions
                    var cleanVersion = v?.Replace("-beta", "").Replace("-alpha", "").Replace("-rc", "") ?? "";
                    return Version.TryParse(cleanVersion, out var version) ? version : new Version(0, 0, 0);
                })
                .FirstOrDefault();

            if (string.IsNullOrEmpty(latestVersion))
                return Task.FromResult(string.Empty);

            var packageDir = Path.Combine(nugetCache, latestVersion);
            var nupkgFile = Directory.GetFiles(packageDir, "*.nupkg").FirstOrDefault();
            
            if (string.IsNullOrEmpty(nupkgFile))
                return Task.FromResult(string.Empty);

            AnsiConsole.MarkupLine($"[dim]Found Core package in cache: {latestVersion}[/]");
            return Task.FromResult(nupkgFile);
        }
        catch
        {
            return Task.FromResult(string.Empty);
        }
    }

    private static async Task<string> DownloadCorePackageAsync()
    {
        try
        {
            AnsiConsole.MarkupLine("[blue]Downloading Core package from NuGet...[/]");
            
            // Create a temporary directory for the download
            var tempDir = Path.Combine(Path.GetTempPath(), $"agentstudio-core-{Guid.NewGuid():N}");
            Directory.CreateDirectory(tempDir);

            // Use dotnet add package to download the Core package
            var processInfo = new ProcessStartInfo
            {
                FileName = "dotnet",
                Arguments = "add package AgentStudio.AI.Core --version 0.*-* --no-restore",
                WorkingDirectory = tempDir,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                UseShellExecute = false,
                CreateNoWindow = true
            };

            using var process = Process.Start(processInfo);
            if (process == null)
            {
                AnsiConsole.MarkupLine("[red]Failed to start dotnet process[/]");
                return string.Empty;
            }

            await process.WaitForExitAsync();

            if (process.ExitCode != 0)
            {
                var error = await process.StandardError.ReadToEndAsync();
                AnsiConsole.MarkupLine($"[red]Failed to download Core package: {error}[/]");
                return string.Empty;
            }

            // Find the downloaded package in the user's NuGet cache
            var downloadedPath = await FindCorePackageInCacheAsync();
            if (!string.IsNullOrEmpty(downloadedPath))
            {
                AnsiConsole.MarkupLine("[green]✅ Core package downloaded successfully![/]");
            }

            return downloadedPath;
        }
        catch (Exception ex)
        {
            AnsiConsole.MarkupLine($"[red]Error downloading Core package: {ex.Message}[/]");
            return string.Empty;
        }
    }

}
