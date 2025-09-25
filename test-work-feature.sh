#!/bin/bash

# Comprehensive Test Script for Claude Work Scheduler Feature
# Tests all work-related functionality

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Test results
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TOTAL=0

# Scripts
DAEMON_MANAGER="./claude-daemon-manager.sh"
WORK_EXECUTOR="./claude-work-executor.sh"
WORK_CONFIG="./claude-work-config.sh"

print_header() {
    echo -e "\n${PURPLE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║${NC}                ${BLUE}Claude Work Scheduler Test Suite${NC}                ${PURPLE}║${NC}"
    echo -e "${PURPLE}╚════════════════════════════════════════════════════════════════╝${NC}\n"
}

print_test() {
    ((TESTS_TOTAL++))
    echo -e "\n${BLUE}[TEST $TESTS_TOTAL]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((TESTS_PASSED++))
}

print_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((TESTS_FAILED++))
}

print_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

# Test 1: File existence and permissions
test_file_setup() {
    print_test "Checking work feature files"
    
    local files=("$WORK_EXECUTOR" "$WORK_CONFIG")
    for file in "${files[@]}"; do
        if [ -f "$file" ] && [ -x "$file" ]; then
            print_success "$(basename "$file") exists and is executable"
        else
            print_fail "$(basename "$file") missing or not executable"
        fi
    done
}

# Test 2: Work configuration management
test_work_config() {
    print_test "Testing work configuration management"
    
    # Clean up any existing config
    rm -f "$HOME/.claude-work-config.json" 2>/dev/null
    
    # Test creating configuration
    local test_dir="/tmp"
    if "$WORK_CONFIG" create "$test_dir" "4-sonnet" "test command" "09:00" >/dev/null 2>&1; then
        print_success "Work configuration creation works"
        
        # Test showing configuration
        if "$WORK_CONFIG" show | grep -q "test command"; then
            print_success "Work configuration display works"
        else
            print_fail "Work configuration display failed"
        fi
        
        # Test updating configuration
        if "$WORK_CONFIG" update "model" "4-haiku" >/dev/null 2>&1; then
            print_success "Work configuration update works"
        else
            print_fail "Work configuration update failed"
        fi
        
    else
        print_fail "Work configuration creation failed"
    fi
    
    # Clean up
    rm -f "$HOME/.claude-work-config.json" 2>/dev/null
}

# Test 3: Work executor basic functionality
test_work_executor() {
    print_test "Testing work executor functionality"
    
    # Test help message
    if "$WORK_EXECUTOR" | grep -q "Claude Work Executor"; then
        print_success "Work executor shows help correctly"
    else
        print_fail "Work executor help not working"
    fi
    
    # Test status when no config
    if "$WORK_EXECUTOR" status | grep -q "No work configuration found"; then
        print_success "Work executor reports no config correctly"
    else
        print_fail "Work executor status reporting issue"
    fi
}

# Test 4: Daemon manager work mode integration
test_daemon_work_integration() {
    print_test "Testing daemon manager work mode integration"
    
    # Test help message includes work options
    if "$DAEMON_MANAGER" | grep -q "Work Mode"; then
        print_success "Daemon manager includes work mode in help"
    else
        print_fail "Daemon manager missing work mode help"
    fi
    
    # Test work parameter validation
    if "$DAEMON_MANAGER" start --work 2>&1 | grep -q "requires"; then
        print_success "Daemon manager validates work parameters"
    else
        print_fail "Daemon manager doesn't validate work parameters"
    fi
}

# Test 5: Template system
test_template_system() {
    print_test "Testing command template system"
    
    # Clean up existing templates
    rm -rf "$HOME/.claude-work-templates" 2>/dev/null
    
    # Create a template
    if "$WORK_CONFIG" template "test-template" "continue working on the feature" >/dev/null 2>&1; then
        print_success "Template creation works"
        
        # List templates
        if "$WORK_CONFIG" templates | grep -q "test-template"; then
            print_success "Template listing works"
        else
            print_fail "Template listing failed"
        fi
        
        # Use template
        if "$WORK_CONFIG" template "test-template" | grep -q "continue working"; then
            print_success "Template usage works"
        else
            print_fail "Template usage failed"
        fi
    else
        print_fail "Template creation failed"
    fi
    
    # Clean up
    rm -rf "$HOME/.claude-work-templates" 2>/dev/null
}

# Test 6: Model validation
test_model_validation() {
    print_test "Testing model validation"
    
    # Test valid model
    if "$WORK_CONFIG" create "/tmp" "4-sonnet" "test" >/dev/null 2>&1; then
        print_success "Valid model accepted"
        rm -f "$HOME/.claude-work-config.json" 2>/dev/null
    else
        print_fail "Valid model rejected"
    fi
    
    # Test invalid model
    if "$WORK_CONFIG" create "/tmp" "invalid-model" "test" 2>&1 | grep -q "Invalid model"; then
        print_success "Invalid model rejected correctly"
    else
        print_fail "Invalid model not rejected"
    fi
}

# Test 7: Directory validation
test_directory_validation() {
    print_test "Testing directory validation"
    
    # Test valid directory
    if "$WORK_CONFIG" create "/tmp" "4-sonnet" "test" >/dev/null 2>&1; then
        print_success "Valid directory accepted"
        rm -f "$HOME/.claude-work-config.json" 2>/dev/null
    else
        print_fail "Valid directory rejected"
    fi
    
    # Test invalid directory
    if "$WORK_CONFIG" create "/non/existent/directory" "4-sonnet" "test" 2>&1 | grep -q "does not exist"; then
        print_success "Invalid directory rejected correctly"
    else
        print_fail "Invalid directory not rejected"
    fi
}

# Test 8: Integration test - create and execute work configuration
test_integration_basic() {
    print_test "Testing basic integration (configuration + execution)"
    
    # Create temporary test directory
    local test_dir="/tmp/claude-work-test-$$"
    mkdir -p "$test_dir" 2>/dev/null
    
    if [ -d "$test_dir" ]; then
        # Create work configuration
        if "$WORK_CONFIG" create "$test_dir" "4-sonnet" "echo 'test integration'" >/dev/null 2>&1; then
            print_success "Integration: configuration created"
            
            # Test loading configuration (without executing claude)
            if "$WORK_EXECUTOR" status | grep -q "test integration"; then
                print_success "Integration: configuration loaded correctly"
            else
                print_fail "Integration: configuration loading failed"
            fi
        else
            print_fail "Integration: configuration creation failed"
        fi
        
        # Clean up
        rm -f "$HOME/.claude-work-config.json" 2>/dev/null
        rm -rf "$test_dir" 2>/dev/null
    else
        print_fail "Integration: could not create test directory"
    fi
}

# Test 9: JSON parsing functionality
test_json_parsing() {
    print_test "Testing JSON configuration parsing"
    
    # Create a test configuration
    cat > "$HOME/.claude-work-config.json" << 'EOF'
{
  "work_directory": "/tmp",
  "model": "4-sonnet",
  "command": "test json parsing",
  "schedule_time": "09:00",
  "created_at": "2025-01-28T10:00:00Z",
  "last_executed": "",
  "execution_count": 0,
  "enabled": true
}
EOF
    
    # Test parsing
    if "$WORK_CONFIG" load >/dev/null 2>&1; then
        print_success "JSON parsing works"
        
        # Test showing parsed config
        if "$WORK_CONFIG" show | grep -q "test json parsing"; then
            print_success "JSON data displayed correctly"
        else
            print_fail "JSON data display failed"
        fi
    else
        print_fail "JSON parsing failed"
    fi
    
    # Clean up
    rm -f "$HOME/.claude-work-config.json" 2>/dev/null
}

# Test 10: Cleanup and error handling
test_cleanup() {
    print_test "Testing cleanup and error handling"
    
    # Test removing configuration
    echo '{"test": "data"}' > "$HOME/.claude-work-config.json"
    if "$WORK_CONFIG" remove >/dev/null 2>&1; then
        if [ ! -f "$HOME/.claude-work-config.json" ]; then
            print_success "Configuration removal works"
        else
            print_fail "Configuration not removed"
        fi
    else
        print_fail "Configuration removal failed"
    fi
    
    # Clean up any test files
    rm -f "$HOME/.claude-work-config.json" 2>/dev/null
    rm -f "$HOME/.claude-work-executor.log" 2>/dev/null
    rm -rf "$HOME/.claude-work-templates" 2>/dev/null
    
    print_info "Test cleanup completed"
}

# Main test execution
main() {
    print_header
    
    print_info "Testing Claude Work Scheduler Feature"
    print_info "Test timestamp: $(date)"
    print_info "Current directory: $(pwd)"
    
    # Run all tests
    test_file_setup
    test_work_config
    test_work_executor
    test_daemon_work_integration
    test_template_system
    test_model_validation
    test_directory_validation
    test_integration_basic
    test_json_parsing
    test_cleanup
    
    # Summary
    echo -e "\n${PURPLE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║${NC}                         ${BLUE}TEST SUMMARY${NC}                             ${PURPLE}║${NC}"
    echo -e "${PURPLE}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "Total Tests: ${BLUE}$TESTS_TOTAL${NC}"
    echo -e "${GREEN}Passed:${NC} $TESTS_PASSED"
    echo -e "${RED}Failed:${NC} $TESTS_FAILED"
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "\n${GREEN}🎉 All work feature tests passed! Claude Work Scheduler is ready to use.${NC}"
        echo ""
        echo "Example usage:"
        echo "  # Create work configuration"
        echo "  ./claude-work-config.sh create /path/to/project 4-sonnet 'continue working on the feature'"
        echo ""
        echo "  # Start work scheduler"
        echo "  ./claude-daemon-manager.sh start --work --at '09:00' --dir /path/to/project --model 4-sonnet --command 'resume debugging'"
        echo ""
        echo "  # Check status"
        echo "  ./claude-daemon-manager.sh status"
        echo ""
        echo "  # Stop daemon"
        echo "  ./claude-daemon-manager.sh stop"
        
        exit 0
    else
        echo -e "\n${RED}❌ Some tests failed. Please check the errors above.${NC}"
        exit 1
    fi
}

# Handle Ctrl+C gracefully
trap 'echo -e "\n${YELLOW}Test interrupted. Cleaning up...${NC}"; test_cleanup; exit 1' INT

# Run tests
main "$@"
