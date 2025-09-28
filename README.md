# AgentStudio.AI.CLI

![AgentStudio.AI Logo](images/logo-all-small.png)

**Human-Centric AI Agent Orchestration**

[![Version](https://img.shields.io/badge/version-0.2.0--beta-blue.svg)](https://github.com/AgentStudio.AI/AgentStudio.AI.CLI)
[![.NET](https://img.shields.io/badge/.NET-8.0-purple.svg)](https://dotnet.microsoft.com/download)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

## Overview

AgentStudio.AI.CLI is the command-line interface for the AgentStudio.AI platform, providing developers and users with powerful tools to interact with AI agents, manage workflows, and orchestrate complex AI-powered processes from the terminal.

## Features

- 🚀 **Agent Management** - Create, configure, and manage AI agents
- 🔧 **Workflow Orchestration** - Design and execute complex AI workflows
- 📊 **Monitoring & Analytics** - Track agent performance and system metrics
- 🔒 **Security & Compliance** - Enterprise-grade security and access controls
- 🌐 **Multi-Platform** - Cross-platform support for Windows, macOS, and Linux
- ⚡ **Rich Console Output** - Beautiful terminal interface with Spectre.Console
- 📦 **Automatic Package Management** - Smart Core package extraction and download
- 🔄 **Version Management** - Built-in update checking and version information
- 🛠️ **Developer Tools** - Comprehensive build, test, and installation scripts

## Quick Start

### Prerequisites

- .NET 8.0 SDK or later
- Windows 10/11, macOS 10.15+, or Linux

### Installation

```bash
# Install via .NET CLI
dotnet tool install -g AgentStudio.AI.CLI

# Or build from source
git clone https://github.com/AgentStudio.AI/AgentStudio.AI.CLI.git
cd AgentStudio.AI.CLI
.\scripts\install-local.ps1  # Windows
./scripts/install-local.sh   # Linux/macOS
```

### Basic Usage

```bash
# Check version and updates
agentstudio version

# Initialize a new project
agentstudio init

# Get help
agentstudio --help
```

## Documentation

- [User Guide](docs/user-guide.md) - Comprehensive usage instructions
- [API Reference](docs/api-reference.md) - Complete API documentation
- [Examples](docs/examples.md) - Code samples and tutorials
- [Contributing](CONTRIBUTING.md) - How to contribute to the project

## Development

### Building from Source

```bash
git clone https://github.com/AgentStudio.AI/AgentStudio.AI.CLI.git
cd AgentStudio.AI.CLI
dotnet restore
dotnet build
dotnet test
```

### Project Structure

```
AgentStudio.AI.CLI/
├── src/                    # Source code
├── tests/                  # Unit and integration tests
├── docs/                   # Documentation
├── scripts/                # Build and deployment scripts
├── .github/               # GitHub Actions workflows
└── README.md              # This file
```

## Version

Current version: **0.1.0-beta**

See [CHANGELOG.md](CHANGELOG.md) for detailed version history.

## Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details on how to get started.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- 🐛 Issues: [GitHub Issues](https://github.com/AgentStudio.AI/AgentStudio.AI.CLI/issues)

## Roadmap

- [ ] Basic CLI framework implementation

---

**AgentStudio.AI** - Empowering developers with human-centric AI agent orchestration.
