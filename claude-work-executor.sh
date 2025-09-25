#!/bin/bash

# Claude Work Executor - Execute scheduled Claude Code sessions
# Part of CC AutoRenew project for automated work continuation

WORK_LOG_FILE="$HOME/.claude-work-executor.log"
WORK_CONFIG_FILE="$HOME/.claude-work-config.json"

# Function to log messages
log_work_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$WORK_LOG_FILE"
}

# Function to validate directory
validate_directory() {
    local dir="$1"
    
    if [ -z "$dir" ]; then
        log_work_message "ERROR: No directory specified"
        return 1
    fi
    
    if [ ! -d "$dir" ]; then
        log_work_message "ERROR: Directory does not exist: $dir"
        return 1
    fi
    
    if [ ! -w "$dir" ]; then
        log_work_message "ERROR: Directory is not writable: $dir"
        return 1
    fi
    
    return 0
}

# Function to validate model
validate_model() {
    local model="$1"
    
    case "$model" in
        "4-sonnet"|"4-opus"|"4-haiku"|"3.5-sonnet"|"3.5-haiku")
            return 0
            ;;
        *)
            log_work_message "ERROR: Invalid model specified: $model"
            log_work_message "Supported models: 4-sonnet, 4-opus, 4-haiku, 3.5-sonnet, 3.5-haiku"
            return 1
            ;;
    esac
}

# Function to execute claude code in specified directory
execute_claude_work() {
    local work_dir="$1"
    local model="$2"
    local command="$3"
    
    log_work_message "=== Starting Claude Work Session ==="
    log_work_message "Directory: $work_dir"
    log_work_message "Model: $model"
    log_work_message "Command: $command"
    
    # Validate inputs
    if ! validate_directory "$work_dir"; then
        return 1
    fi
    
    if ! validate_model "$model"; then
        return 1
    fi
    
    if [ -z "$command" ]; then
        log_work_message "ERROR: No command specified"
        return 1
    fi
    
    # Check if claude command exists
    if ! command -v claude &> /dev/null; then
        log_work_message "ERROR: claude command not found"
        return 1
    fi
    
    # Change to work directory
    log_work_message "Changing to directory: $work_dir"
    cd "$work_dir" || {
        log_work_message "ERROR: Failed to change to directory: $work_dir"
        return 1
    }
    
    # Prepare claude command with model selection
    local claude_cmd="claude"
    
    # Add model selection if supported
    case "$model" in
        "4-sonnet")
            claude_cmd="claude --model claude-3-5-sonnet-20241022"
            ;;
        "4-opus")
            claude_cmd="claude --model claude-3-opus-20240229"
            ;;
        "4-haiku")
            claude_cmd="claude --model claude-3-haiku-20240307"
            ;;
        "3.5-sonnet")
            claude_cmd="claude --model claude-3-5-sonnet-20241022"
            ;;
        "3.5-haiku")
            claude_cmd="claude --model claude-3-haiku-20240307"
            ;;
        *)
            log_work_message "WARNING: Using default model"
            ;;
    esac
    
    log_work_message "Executing: echo '$command' | $claude_cmd"
    
    # Execute the command with timeout
    (echo "$command" | eval "$claude_cmd" >> "$WORK_LOG_FILE" 2>&1) &
    local pid=$!
    
    # Wait up to 30 seconds for claude to start
    local count=0
    while kill -0 $pid 2>/dev/null && [ $count -lt 30 ]; do
        sleep 1
        ((count++))
    done
    
    # Check if process is still running (which is expected for interactive claude)
    if kill -0 $pid 2>/dev/null; then
        log_work_message "Claude session started successfully in directory: $work_dir"
        log_work_message "Claude PID: $pid"
        log_work_message "Session will continue interactively"
        
        # Update last activity time
        date +%s > "$HOME/.claude-last-activity"
        return 0
    else
        wait $pid
        local result=$?
        if [ $result -eq 0 ]; then
            log_work_message "Claude command completed successfully"
            date +%s > "$HOME/.claude-last-activity"
            return 0
        else
            log_work_message "ERROR: Claude command failed with exit code: $result"
            return 1
        fi
    fi
}

# Function to save work configuration
save_work_config() {
    local work_dir="$1"
    local model="$2"
    local command="$3"
    local schedule_time="$4"
    
    cat > "$WORK_CONFIG_FILE" << EOF
{
  "work_directory": "$work_dir",
  "model": "$model",
  "command": "$command",
  "schedule_time": "$schedule_time",
  "created_at": "$(date -Iseconds)",
  "last_executed": ""
}
EOF
    
    log_work_message "Work configuration saved to: $WORK_CONFIG_FILE"
}

# Function to load work configuration
load_work_config() {
    if [ ! -f "$WORK_CONFIG_FILE" ]; then
        log_work_message "ERROR: No work configuration found at: $WORK_CONFIG_FILE"
        return 1
    fi
    
    # Simple JSON parsing for bash (basic approach)
    WORK_DIR=$(grep '"work_directory"' "$WORK_CONFIG_FILE" | sed 's/.*: *"\([^"]*\)".*/\1/')
    WORK_MODEL=$(grep '"model"' "$WORK_CONFIG_FILE" | sed 's/.*: *"\([^"]*\)".*/\1/')
    WORK_COMMAND=$(grep '"command"' "$WORK_CONFIG_FILE" | sed 's/.*: *"\([^"]*\)".*/\1/')
    WORK_SCHEDULE=$(grep '"schedule_time"' "$WORK_CONFIG_FILE" | sed 's/.*: *"\([^"]*\)".*/\1/')
    
    if [ -z "$WORK_DIR" ] || [ -z "$WORK_MODEL" ] || [ -z "$WORK_COMMAND" ]; then
        log_work_message "ERROR: Invalid work configuration file"
        return 1
    fi
    
    log_work_message "Loaded work configuration:"
    log_work_message "  Directory: $WORK_DIR"
    log_work_message "  Model: $WORK_MODEL"
    log_work_message "  Command: $WORK_COMMAND"
    log_work_message "  Schedule: $WORK_SCHEDULE"
    
    return 0
}

# Function to execute configured work
execute_configured_work() {
    if ! load_work_config; then
        return 1
    fi
    
    execute_claude_work "$WORK_DIR" "$WORK_MODEL" "$WORK_COMMAND"
    local result=$?
    
    if [ $result -eq 0 ]; then
        # Update last executed time in config
        sed -i.bak 's/"last_executed": "[^"]*"/"last_executed": "'"$(date -Iseconds)"'"/' "$WORK_CONFIG_FILE" 2>/dev/null || {
            # Fallback for systems without -i option
            local temp_file=$(mktemp)
            sed 's/"last_executed": "[^"]*"/"last_executed": "'"$(date -Iseconds)"'"/' "$WORK_CONFIG_FILE" > "$temp_file"
            mv "$temp_file" "$WORK_CONFIG_FILE"
        }
    fi
    
    return $result
}

# Function to run as daemon for scheduled work execution
run_work_daemon() {
    local pid_file="$HOME/.claude-work-daemon.pid"
    local work_config="$HOME/.claude-work-config.json"
    local start_time_file="$HOME/.claude-auto-renew-start-time"
    
    # Check if already running
    if [ -f "$pid_file" ]; then
        local old_pid=$(cat "$pid_file")
        if kill -0 "$old_pid" 2>/dev/null; then
            log_work_message "Work daemon already running with PID $old_pid"
            exit 1
        else
            log_work_message "Removing stale PID file"
            rm -f "$pid_file"
        fi
    fi
    
    # Save PID
    echo $$ > "$pid_file"
    log_work_message "=== Claude Work Daemon Started ==="
    log_work_message "PID: $$"
    log_work_message "Config: $work_config"
    
    # Signal handlers
    cleanup_daemon() {
        log_work_message "Work daemon shutting down..."
        rm -f "$pid_file"
        exit 0
    }
    trap cleanup_daemon SIGTERM SIGINT
    
    # Check if work configuration exists
    if [ ! -f "$work_config" ]; then
        log_work_message "ERROR: No work configuration found"
        rm -f "$pid_file"
        exit 1
    fi
    
    # Load configuration
    if ! load_work_config; then
        log_work_message "ERROR: Failed to load work configuration"
        rm -f "$pid_file"
        exit 1
    fi
    
    log_work_message "Loaded work configuration for directory: $WORK_DIR"
    
    # Check if start time is configured
    if [ -f "$start_time_file" ]; then
        local start_epoch=$(cat "$start_time_file")
        local current_epoch=$(date +%s)
        
        if [ "$current_epoch" -lt "$start_epoch" ]; then
            local wait_time=$((start_epoch - current_epoch))
            log_work_message "Waiting for start time: $(date -d "@$start_epoch" 2>/dev/null || date -r "$start_epoch")"
            log_work_message "Waiting $wait_time seconds..."
            
            # Wait for start time
            while [ "$(date +%s)" -lt "$start_epoch" ]; do
                sleep 30
            done
            
            log_work_message "Start time reached! Executing work..."
        fi
    fi
    
    # Execute the configured work
    if execute_configured_work; then
        log_work_message "Work execution completed successfully"
    else
        log_work_message "Work execution failed"
    fi
    
    # Clean up and exit
    rm -f "$pid_file"
    log_work_message "Work daemon finished"
}

# Main function for command line usage
main() {
    case "$1" in
        "execute")
            if [ $# -eq 4 ]; then
                execute_claude_work "$2" "$3" "$4"
            elif [ $# -eq 1 ]; then
                execute_configured_work
            else
                echo "Usage: $0 execute [directory] [model] [command]"
                echo "   or: $0 execute  (uses saved configuration)"
                exit 1
            fi
            ;;
        "daemon")
            run_work_daemon
            ;;
        "configure")
            if [ $# -eq 5 ]; then
                save_work_config "$2" "$3" "$4" "$5"
            else
                echo "Usage: $0 configure <directory> <model> <command> <schedule_time>"
                exit 1
            fi
            ;;
        "status")
            if [ -f "$WORK_CONFIG_FILE" ]; then
                echo "Work configuration found:"
                cat "$WORK_CONFIG_FILE"
            else
                echo "No work configuration found"
            fi
            ;;
        *)
            echo "Claude Work Executor"
            echo ""
            echo "Usage: $0 {execute|daemon|configure|status}"
            echo ""
            echo "Commands:"
            echo "  execute [dir] [model] [cmd] - Execute claude work"
            echo "  execute                     - Execute saved configuration"
            echo "  daemon                      - Run as daemon for scheduled execution"
            echo "  configure <dir> <model> <cmd> <time> - Save work configuration"
            echo "  status                      - Show current configuration"
            echo ""
            echo "Models: 4-sonnet, 4-opus, 4-haiku, 3.5-sonnet, 3.5-haiku"
            ;;
    esac
}

# Export functions for use by other scripts
export -f execute_claude_work
export -f save_work_config
export -f load_work_config
export -f execute_configured_work

# Run main if called directly
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    main "$@"
fi
