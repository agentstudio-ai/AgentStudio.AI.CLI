using System.CommandLine;
using Spectre.Console;

namespace AgentStudio.AI.CLI.Commands;

public static class VersionCommand
{
    public static Command CreateCommand(string version)
    {
        var versionCommand = new Command("version", "Display version information");
        versionCommand.SetHandler(async () =>
        {
            // Use provided version
            var cliVersion = version;
            AnsiConsole.MarkupLine($"[green]AgentStudio CLI v{cliVersion}[/]");

            // Check if a new version is available
            var newVersionAvailable = await CheckForNewVersionAsync(cliVersion);
            
            if (newVersionAvailable)
            {
                AnsiConsole.MarkupLine("[yellow]A new version is available![/]");
                AnsiConsole.MarkupLine("[blue]To update, run:[/] [white]dotnet tool update -g AgentStudio.AI.CLI[/]");
            }
            else
            {
                AnsiConsole.MarkupLine("[green]You are using the latest version[/]");
            }
        });

        return versionCommand;
    }

    private static async Task<bool> CheckForNewVersionAsync(string currentVersion)
    {
        try
        {
            using var httpClient = new HttpClient();
            httpClient.DefaultRequestHeaders.Add("User-Agent", "AgentStudio.AI.CLI");
            
            // Get the latest release from GitHub
            var response = await httpClient.GetStringAsync("https://api.github.com/repos/AgentStudio.AI/AgentStudio.AI.CLI/releases/latest");
            
            // Parse the JSON to get the tag_name (version)
            var latestVersion = ExtractVersionFromJson(response);
            
            if (string.IsNullOrEmpty(latestVersion))
                return false;

            // Compare versions (simple string comparison for now)
            return !string.Equals(currentVersion, latestVersion, StringComparison.OrdinalIgnoreCase);
        }
        catch
        {
            // If we can't check for updates, assume we're up to date
            return false;
        }
    }

    private static string ExtractVersionFromJson(string json)
    {
        // Simple JSON parsing to extract tag_name
        // In a production app, you'd want to use a proper JSON library
        var tagNameIndex = json.IndexOf("\"tag_name\"", StringComparison.OrdinalIgnoreCase);
        if (tagNameIndex == -1) return string.Empty;

        var colonIndex = json.IndexOf(':', tagNameIndex);
        if (colonIndex == -1) return string.Empty;

        var quoteStart = json.IndexOf('"', colonIndex);
        if (quoteStart == -1) return string.Empty;

        var quoteEnd = json.IndexOf('"', quoteStart + 1);
        if (quoteEnd == -1) return string.Empty;

        return json.Substring(quoteStart + 1, quoteEnd - quoteStart - 1);
    }
}
