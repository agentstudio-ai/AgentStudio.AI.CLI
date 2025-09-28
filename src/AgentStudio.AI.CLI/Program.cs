using System.CommandLine;
using System.Reflection;
using AgentStudio.AI.CLI.Commands;

namespace AgentStudio.AI.CLI;

class Program
{
    private static readonly string Version = Assembly.GetExecutingAssembly().GetName().Version?.ToString() ?? "0.0.0";


    static async Task<int> Main(string[] args)
    {
        // Create root command
        var rootCommand = new RootCommand("AgentStudio.AI.CLI - Human-Centric AI Agent Orchestration")
        { 
            Name = "agentstudio"
        };

        rootCommand.AddCommand(VersionCommand.CreateCommand(Version));
        rootCommand.AddCommand(InitCommand.CreateCommand());

        // Parse and execute
        return await rootCommand.InvokeAsync(args);
    }
}