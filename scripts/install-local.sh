#!/bin/bash
# AgentStudio.AI.CLI Local Installation Script (Bash)
# This script builds and installs the CLI locally for testing

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Parse command line arguments
FORCE=false
SKIP_BUILD=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --force)
            FORCE=true
            shift
            ;;
        --skip-build)
            SKIP_BUILD=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [--force] [--skip-build]"
            echo "  --force      Force reinstall even if already installed"
            echo "  --skip-build Skip the build step"
            exit 0
            ;;
        *)
            echo "Unknown option $1"
            exit 1
            ;;
    esac
done

echo -e "${CYAN}🚀 AgentStudio.AI.CLI Local Installation Script${NC}"
echo -e "${CYAN}===============================================${NC}"

# Check if dotnet is available
if ! command -v dotnet &> /dev/null; then
    echo -e "${RED}❌ .NET SDK not found. Please install .NET 8.0 or later.${NC}"
    exit 1
fi

DOTNET_VERSION=$(dotnet --version)
echo -e "${GREEN}✅ .NET SDK found: $DOTNET_VERSION${NC}"

# Get the script directory (where this script is located)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOLUTION_DIR="$(dirname "$SCRIPT_DIR")"
PROJECT_PATH="$SOLUTION_DIR/src/AgentStudio.AI.CLI/AgentStudio.AI.CLI.csproj"

echo -e "${YELLOW}📁 Solution Directory: $SOLUTION_DIR${NC}"
echo -e "${YELLOW}📁 Project Path: $PROJECT_PATH${NC}"

# Check if project file exists
if [ ! -f "$PROJECT_PATH" ]; then
    echo -e "${RED}❌ Project file not found: $PROJECT_PATH${NC}"
    exit 1
fi

# Build the project
if [ "$SKIP_BUILD" = false ]; then
    echo -e "${YELLOW}🔨 Building AgentStudio.AI.CLI...${NC}"
    cd "$SOLUTION_DIR"
    
    if ! dotnet build "$PROJECT_PATH" --configuration Release; then
        echo -e "${RED}❌ Build failed!${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ Build completed successfully!${NC}"
fi

# Pack the project for tool installation
echo -e "${YELLOW}📦 Creating NuGet package...${NC}"
if ! dotnet pack "$PROJECT_PATH" --configuration Release --output "src/bin/Release/net8.0"; then
    echo -e "${RED}❌ Pack failed!${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Package created successfully!${NC}"

# Check if already installed
if dotnet tool list --global | grep -q "agentstudio"; then
    if [ "$FORCE" = false ]; then
        echo -e "${YELLOW}⚠️  AgentStudio.AI.CLI is already installed globally.${NC}"
        echo -e "${YELLOW}   Use --force to reinstall or 'dotnet tool uninstall -g AgentStudio.AI.CLI' to remove first.${NC}"
        exit 0
    else
        echo -e "${YELLOW}🔄 Uninstalling existing version...${NC}"
        dotnet tool uninstall -g AgentStudio.AI.CLI || true
    fi
fi

# Install the tool
echo -e "${YELLOW}📦 Installing AgentStudio.AI.CLI globally...${NC}"
cd "$SOLUTION_DIR"

if ! dotnet tool install -g AgentStudio.AI.CLI --add-source "src/bin/Release/net8.0"; then
    echo -e "${RED}❌ Installation failed!${NC}"
    echo -e "${YELLOW}   Make sure you have built the project in Release mode first.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ AgentStudio.AI.CLI installed successfully!${NC}"

# Verify installation
echo -e "${YELLOW}🔍 Verifying installation...${NC}"
if agentstudio version > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Installation verified!${NC}"
    echo ""
    echo -e "${CYAN}🎉 Ready to test! Try these commands:${NC}"
    echo -e "${WHITE}   agentstudio version${NC}"
    echo -e "${WHITE}   agentstudio init${NC}"
    echo -e "${WHITE}   agentstudio --help${NC}"
else
    echo -e "${YELLOW}⚠️  Installation completed but verification failed.${NC}"
    echo -e "${YELLOW}   You may need to restart your terminal or add the tool path to your PATH.${NC}"
fi

echo ""
echo -e "${CYAN}📋 Installation Summary:${NC}"
echo -e "${WHITE}   • Tool installed globally${NC}"
echo -e "${WHITE}   • Executable location: ~/.dotnet/tools/agentstudio${NC}"
echo -e "${WHITE}   • Package cache: ~/.nuget/packages/agentstudio.ai.core${NC}"
echo -e "${WHITE}   • Tool store: ~/.dotnet/tools/.store/agentstudio.cli${NC}"
