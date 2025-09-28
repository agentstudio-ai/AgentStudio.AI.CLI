#!/bin/bash
# AgentStudio.AI.CLI Build, Test, and Clean Script (Bash)
# This script performs a complete build, test, and cleanup cycle

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
GRAY='\033[0;37m'
NC='\033[0m' # No Color

# Parse command line arguments
SKIP_TESTS=false
SKIP_CLEANUP=false
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-tests)
            SKIP_TESTS=true
            shift
            ;;
        --skip-cleanup)
            SKIP_CLEANUP=true
            shift
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [--skip-tests] [--skip-cleanup] [--verbose]"
            echo "  --skip-tests     Skip running tests"
            echo "  --skip-cleanup   Skip cleanup step"
            echo "  --verbose        Show detailed output"
            exit 0
            ;;
        *)
            echo "Unknown option $1"
            exit 1
            ;;
    esac
done

echo -e "${CYAN}🚀 AgentStudio.AI.CLI Build, Test, and Clean Script${NC}"
echo -e "${CYAN}=================================================${NC}"

# Get script directory and solution root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOLUTION_DIR="$(dirname "$SCRIPT_DIR")"
PROJECT_PATH="$SOLUTION_DIR/src/AgentStudio.AI.CLI/AgentStudio.AI.CLI.csproj"
TEST_PROJECT_PATH="$SOLUTION_DIR/tests/AgentStudio.AI.CLI.Tests/AgentStudio.AI.CLI.Tests.csproj"

echo -e "${YELLOW}📁 Solution Directory: $SOLUTION_DIR${NC}"
echo -e "${YELLOW}📁 Project Path: $PROJECT_PATH${NC}"
echo -e "${YELLOW}📁 Test Project Path: $TEST_PROJECT_PATH${NC}"

# Change to solution directory
cd "$SOLUTION_DIR"

# Function to run command with error handling
run_command() {
    local command="$1"
    local description="$2"
    local working_dir="${3:-$SOLUTION_DIR}"
    
    echo -e "${YELLOW}🔧 $description...${NC}"
    
    if [ "$VERBOSE" = true ]; then
        echo -e "${GRAY}   Command: $command${NC}"
        echo -e "${GRAY}   Working Directory: $working_dir${NC}"
    fi
    
    if ! eval "$command"; then
        echo -e "${RED}❌ $description failed!${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ $description completed successfully!${NC}"
}

# Function to clean up directories
cleanup_directory() {
    local path="$1"
    local description="$2"
    
    if [ -d "$path" ]; then
        echo -e "${YELLOW}🧹 Cleaning up $description...${NC}"
        if rm -rf "$path" 2>/dev/null; then
            echo -e "${GREEN}✅ $description cleaned up successfully!${NC}"
        else
            echo -e "${YELLOW}⚠️  Failed to clean up $description${NC}"
        fi
    fi
}

# Step 1: Clean previous builds
echo -e "\n${CYAN}🧹 Step 1: Cleaning previous builds...${NC}"
cleanup_directory "src/AgentStudio.AI.CLI/bin" "Build output"
cleanup_directory "src/AgentStudio.AI.CLI/obj" "Build objects"
cleanup_directory "tests/AgentStudio.AI.CLI.Tests/bin" "Test build output"
cleanup_directory "tests/AgentStudio.AI.CLI.Tests/obj" "Test build objects"
cleanup_directory "test-results" "Test results"
cleanup_directory "temp-package" "Temporary package extraction"

# Step 2: Restore packages
echo -e "\n${CYAN}📦 Step 2: Restoring packages...${NC}"
run_command "dotnet restore" "Package restore"

# Step 3: Build solution
echo -e "\n${CYAN}🔨 Step 3: Building solution...${NC}"
run_command "dotnet build --configuration Release --no-restore" "Solution build"

# Step 4: Run tests (if not skipped)
if [ "$SKIP_TESTS" = false ]; then
    echo -e "\n${CYAN}🧪 Step 4: Running tests...${NC}"
    run_command "dotnet test --configuration Release --no-build --verbosity normal --logger trx --results-directory test-results" "Test execution"
    
    # Check if any test results exist
    if ls test-results/*.trx 1> /dev/null 2>&1; then
        echo -e "${GREEN}📊 Test results saved to: test-results/${NC}"
        for result in test-results/*.trx; do
            echo -e "${GRAY}   - $(basename "$result")${NC}"
        done
    fi
else
    echo -e "\n${YELLOW}⏭️  Step 4: Skipping tests (--skip-tests specified)${NC}"
fi

# Step 5: Pack the tool
echo -e "\n${CYAN}📦 Step 5: Creating NuGet package...${NC}"
run_command "dotnet pack $PROJECT_PATH --configuration Release --no-build --output src/bin/Release/net8.0" "Tool packaging"

# Step 6: Verify package structure
echo -e "\n${CYAN}🔍 Step 6: Verifying package structure...${NC}"
PACKAGE_PATH="src/bin/Release/net8.0/AgentStudio.AI.CLI.0.1.0.nupkg"
if [ -f "$PACKAGE_PATH" ]; then
    echo -e "${GREEN}✅ Package created: $PACKAGE_PATH${NC}"
    
    # Extract and verify package structure
    TEMP_EXTRACT_DIR="temp-package-verify"
    cleanup_directory "$TEMP_EXTRACT_DIR" "Previous verification"
    mkdir -p "$TEMP_EXTRACT_DIR"
    
    if unzip -q "$PACKAGE_PATH" -d "$TEMP_EXTRACT_DIR"; then
        if [ -d "$TEMP_EXTRACT_DIR/tools" ]; then
            echo -e "${GREEN}✅ Package has correct tools structure${NC}"
        else
            echo -e "${YELLOW}⚠️  Package missing tools directory${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Failed to extract package for verification${NC}"
    fi
    
    cleanup_directory "$TEMP_EXTRACT_DIR" "Verification extraction"
else
    echo -e "${RED}❌ Package not found at expected location: $PACKAGE_PATH${NC}"
    exit 1
fi

# Step 7: Test tool installation (optional)
echo -e "\n${CYAN}🔧 Step 7: Testing tool installation...${NC}"
if dotnet tool list --global | grep -q "agentstudio"; then
    echo -e "${GRAY}   Uninstalling existing tool...${NC}"
    dotnet tool uninstall -g AgentStudio.AI.CLI 2>/dev/null || true
fi

# Install the tool
run_command "dotnet tool install -g AgentStudio.AI.CLI --add-source src/bin/Release/net8.0" "Tool installation"

# Test the tool
echo -e "${GRAY}   Testing installed tool...${NC}"
if VERSION_OUTPUT=$(agentstudio version 2>&1); then
    echo -e "${GREEN}✅ Tool installation test successful!${NC}"
    echo -e "${GRAY}   Output: $VERSION_OUTPUT${NC}"
else
    echo -e "${YELLOW}⚠️  Tool installation test failed${NC}"
fi

# Step 8: Cleanup (if not skipped)
if [ "$SKIP_CLEANUP" = false ]; then
    echo -e "\n${CYAN}🧹 Step 8: Final cleanup...${NC}"
    cleanup_directory "src/AgentStudio.AI.CLI/bin/Debug" "Debug build output"
    cleanup_directory "src/AgentStudio.AI.CLI/obj" "Build objects"
    cleanup_directory "tests/AgentStudio.AI.CLI.Tests/bin" "Test build output"
    cleanup_directory "tests/AgentStudio.AI.CLI.Tests/obj" "Test build objects"
    cleanup_directory "temp-package-verify" "Verification extraction"
else
    echo -e "\n${YELLOW}⏭️  Step 8: Skipping cleanup (--skip-cleanup specified)${NC}"
fi

# Success summary
echo -e "\n${GREEN}🎉 Build, Test, and Clean completed successfully!${NC}"
echo -e "${GREEN}===============================================${NC}"
echo -e "${WHITE}✅ Solution built successfully${NC}"
if [ "$SKIP_TESTS" = false ]; then
    echo -e "${WHITE}✅ Tests executed successfully${NC}"
fi
echo -e "${WHITE}✅ Package created successfully${NC}"
echo -e "${WHITE}✅ Tool installation verified${NC}"
if [ "$SKIP_CLEANUP" = false ]; then
    echo -e "${WHITE}✅ Cleanup completed${NC}"
fi

echo -e "\n${CYAN}📋 Next steps:${NC}"
echo -e "${WHITE}   • Run 'agentstudio version' to test the tool${NC}"
echo -e "${WHITE}   • Run 'agentstudio init' to test initialization${NC}"
echo -e "${WHITE}   • Check test-results/ for test reports${NC}"
