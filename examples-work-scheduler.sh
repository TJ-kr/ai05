#!/bin/bash

# Claude Work Scheduler - Usage Examples
# Demonstrates how to use the new work scheduling functionality

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
NC='\033[0m'

print_header() {
    echo -e "${PURPLE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║${NC}                ${BLUE}Claude Work Scheduler - Examples${NC}                 ${PURPLE}║${NC}"
    echo -e "${PURPLE}╚════════════════════════════════════════════════════════════════╝${NC}\n"
}

print_example() {
    echo -e "\n${BLUE}[EXAMPLE $1]${NC} $2"
    echo -e "${YELLOW}Description:${NC} $3"
    echo -e "${GREEN}Command:${NC}"
}

show_usage_examples() {
    print_header
    
    echo "This script demonstrates various ways to use the Claude Work Scheduler feature."
    echo "The work scheduler allows you to:"
    echo "• Execute Claude Code at specific times and directories"
    echo "• Choose specific Claude models (4-sonnet, 4-opus, 4-haiku, etc.)"
    echo "• Send custom commands to resume previous work"
    echo "• Perfect for continuing work after hitting token limits"
    
    print_example "1" "Basic Work Scheduling" "Execute Claude Code immediately in current directory"
    echo "  ./claude-daemon-manager.sh start --work --dir . --model 4-sonnet --command 'continue working on the feature'"
    
    print_example "2" "Scheduled Work Execution" "Start Claude Code at 9 AM in a specific project directory"
    echo "  ./claude-daemon-manager.sh start --work --at '09:00' --dir /path/to/project --model 4-sonnet --command 'resume debugging the login issue'"
    
    print_example "3" "Specific Date and Time" "Schedule for a specific date and time"
    echo "  ./claude-daemon-manager.sh start --work --at '2025-01-29 14:30' --dir ~/myproject --model 4-opus --command 'continue implementing the API endpoint'"
    
    print_example "4" "Different Models" "Use different Claude models for different tasks"
    echo "  # For coding tasks (most capable)"
    echo "  ./claude-daemon-manager.sh start --work --dir ~/code --model 4-sonnet --command 'continue refactoring the authentication system'"
    echo ""
    echo "  # For quick tasks (faster)"
    echo "  ./claude-daemon-manager.sh start --work --dir ~/docs --model 4-haiku --command 'continue writing the documentation'"
    
    print_example "5" "Pre-configure and Execute Later" "Create work configuration first, then execute"
    echo "  # Step 1: Create configuration"
    echo "  ./claude-work-config.sh create /path/to/project 4-sonnet 'continue working on the React component' '10:00'"
    echo ""
    echo "  # Step 2: Start daemon using existing configuration"
    echo "  ./claude-daemon-manager.sh start --work"
    
    print_example "6" "Command Templates" "Create reusable command templates"
    echo "  # Create templates for common tasks"
    echo "  ./claude-work-config.sh template \"debug-session\" \"help me debug the current issue step by step\""
    echo "  ./claude-work-config.sh template \"code-review\" \"please review the recent changes and suggest improvements\""
    echo "  ./claude-work-config.sh template \"continue-feature\" \"continue working on the feature we were developing\""
    echo ""
    echo "  # List available templates"
    echo "  ./claude-work-config.sh templates"
    echo ""
    echo "  # Use a template in configuration"
    echo "  COMMAND=\$(./claude-work-config.sh template \"debug-session\")"
    echo "  ./claude-work-config.sh create ~/project 4-sonnet \"\$COMMAND\""
    
    print_example "7" "Managing Work Configuration" "Update and manage work settings"
    echo "  # Show current configuration"
    echo "  ./claude-work-config.sh show"
    echo ""
    echo "  # Update specific fields"
    echo "  ./claude-work-config.sh update directory ~/new-project"
    echo "  ./claude-work-config.sh update model 4-opus"
    echo "  ./claude-work-config.sh update command 'new task description'"
    echo "  ./claude-work-config.sh update schedule '15:30'"
    echo ""
    echo "  # Remove configuration"
    echo "  ./claude-work-config.sh remove"
    
    print_example "8" "Monitoring and Status" "Check status and view logs"
    echo "  # Check daemon status"
    echo "  ./claude-daemon-manager.sh status"
    echo ""
    echo "  # View recent logs"
    echo "  ./claude-daemon-manager.sh logs"
    echo ""
    echo "  # Follow logs in real-time"
    echo "  ./claude-daemon-manager.sh logs -f"
    echo ""
    echo "  # Live dashboard"
    echo "  ./claude-daemon-manager.sh dash"
    
    print_example "9" "Stopping and Restarting" "Control the daemon lifecycle"
    echo "  # Stop the daemon"
    echo "  ./claude-daemon-manager.sh stop"
    echo ""
    echo "  # Restart with new settings"
    echo "  ./claude-daemon-manager.sh restart --work --dir ~/newproject --model 4-haiku --command 'start new task'"
    
    print_example "10" "Real-World Scenarios" "Common use cases"
    echo "  # Scenario 1: Daily morning coding session"
    echo "  ./claude-daemon-manager.sh start --work --at '09:00' --dir ~/workspace --model 4-sonnet --command 'Good morning! Continue working on yesterday's feature implementation'"
    echo ""
    echo "  # Scenario 2: Resume after lunch break"
    echo "  ./claude-daemon-manager.sh start --work --at '13:00' --dir ~/project --model 4-sonnet --command 'Resume the debugging session from this morning'"
    echo ""
    echo "  # Scenario 3: Token limit recovery"
    echo "  ./claude-daemon-manager.sh start --work --at '$(date -d '+5 hours' '+%H:%M')' --dir \$PWD --model 4-sonnet --command 'Continue from where we left off due to token limit'"
    echo ""
    echo "  # Scenario 4: Different projects different times"
    echo "  ./claude-daemon-manager.sh start --work --at '09:00' --dir ~/work-project --model 4-sonnet --command 'Work on client project'"
    echo "  ./claude-daemon-manager.sh start --work --at '17:00' --dir ~/personal-project --model 4-haiku --command 'Work on personal side project'"
    
    echo -e "\n${PURPLE}═══════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}Available Models:${NC}"
    echo "• 4-sonnet    - Claude 3.5 Sonnet (recommended for coding)"
    echo "• 4-opus      - Claude 3 Opus (most capable)"
    echo "• 4-haiku     - Claude 3 Haiku (fastest)"
    echo "• 3.5-sonnet  - Claude 3.5 Sonnet"
    echo "• 3.5-haiku   - Claude 3 Haiku"
    
    echo -e "\n${BLUE}Time Formats:${NC}"
    echo "• HH:MM           - Today at specified time (e.g., '09:00', '14:30')"
    echo "• YYYY-MM-DD HH:MM - Specific date and time (e.g., '2025-01-29 09:00')"
    
    echo -e "\n${BLUE}Directory Formats:${NC}"
    echo "• Absolute path   - /full/path/to/project"
    echo "• Relative path   - ./myproject or ~/workspace"
    echo "• Current dir     - . (dot for current directory)"
    
    echo -e "\n${BLUE}Command Examples:${NC}"
    echo "• 'continue working on the feature'"
    echo "• 'help me debug the authentication issue'"
    echo "• 'resume implementing the API endpoints'"
    echo "• 'review and improve the code we wrote earlier'"
    echo "• 'continue refactoring the database layer'"
    
    echo -e "\n${YELLOW}💡 Pro Tips:${NC}"
    echo "• Use descriptive commands to maintain context"
    echo "• Set up templates for frequently used commands"
    echo "• Choose appropriate models based on task complexity"
    echo "• Use absolute paths for better reliability"
    echo "• Monitor logs to ensure successful execution"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════════${NC}\n"
}

# Function to run interactive demo
run_interactive_demo() {
    echo -e "${BLUE}Would you like to run an interactive demo? (y/n):${NC} "
    read -r response
    
    if [[ "$response" =~ ^[Yy]$ ]]; then
        echo -e "\n${GREEN}Starting interactive demo...${NC}"
        
        # Get current directory
        current_dir=$(pwd)
        echo -e "Current directory: ${YELLOW}$current_dir${NC}"
        
        # Ask for model preference
        echo -e "\n${BLUE}Choose a model:${NC}"
        echo "1) 4-sonnet (recommended)"
        echo "2) 4-haiku (faster)" 
        echo "3) 4-opus (most capable)"
        read -p "Enter choice (1-3): " model_choice
        
        case $model_choice in
            1) model="4-sonnet" ;;
            2) model="4-haiku" ;;
            3) model="4-opus" ;;
            *) model="4-sonnet" ;;
        esac
        
        # Ask for command
        echo -e "\n${BLUE}Enter command to send to Claude:${NC}"
        read -p "> " user_command
        
        if [ -z "$user_command" ]; then
            user_command="continue working on the current project"
        fi
        
        # Ask for execution time
        echo -e "\n${BLUE}When should this execute?${NC}"
        echo "1) Now"
        echo "2) In 2 minutes (for testing)"
        echo "3) Custom time"
        read -p "Enter choice (1-3): " time_choice
        
        case $time_choice in
            1) schedule_time="" ;;
            2) schedule_time=$(date -d "+2 minutes" "+%H:%M" 2>/dev/null || date -v+2M "+%H:%M" 2>/dev/null) ;;
            3) 
                read -p "Enter time (HH:MM): " schedule_time
                ;;
            *) schedule_time="" ;;
        esac
        
        # Build command
        cmd="./claude-daemon-manager.sh start --work --dir \"$current_dir\" --model \"$model\" --command \"$user_command\""
        if [ -n "$schedule_time" ]; then
            cmd="$cmd --at \"$schedule_time\""
        fi
        
        echo -e "\n${GREEN}Demo Configuration:${NC}"
        echo "Directory: $current_dir"
        echo "Model: $model"
        echo "Command: $user_command"
        echo "Schedule: ${schedule_time:-'immediate'}"
        echo ""
        echo -e "${YELLOW}Command to execute:${NC}"
        echo "$cmd"
        
        echo -e "\n${BLUE}Execute this command? (y/n):${NC} "
        read -r execute_response
        
        if [[ "$execute_response" =~ ^[Yy]$ ]]; then
            echo -e "\n${GREEN}Executing demo command...${NC}"
            eval "$cmd"
            
            echo -e "\n${BLUE}Check status with:${NC} ./claude-daemon-manager.sh status"
            echo -e "${BLUE}View logs with:${NC} ./claude-daemon-manager.sh logs"
            echo -e "${BLUE}Stop daemon with:${NC} ./claude-daemon-manager.sh stop"
        else
            echo "Demo cancelled."
        fi
    fi
}

# Main function
main() {
    case "$1" in
        "demo"|"interactive")
            print_header
            echo "Interactive Demo Mode"
            run_interactive_demo
            ;;
        *)
            show_usage_examples
            echo -e "${BLUE}For an interactive demo, run:${NC} $0 demo"
            ;;
    esac
}

# Run main function
main "$@"
