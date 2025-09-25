#!/bin/bash

# Claude Work Configuration Manager
# Handles configuration for scheduled work sessions

WORK_CONFIG_FILE="$HOME/.claude-work-config.json"
WORK_TEMPLATES_DIR="$HOME/.claude-work-templates"

# Function to create templates directory
create_templates_dir() {
    if [ ! -d "$WORK_TEMPLATES_DIR" ]; then
        mkdir -p "$WORK_TEMPLATES_DIR"
        echo "Created templates directory: $WORK_TEMPLATES_DIR"
    fi
}

# Function to validate work configuration
validate_work_config() {
    local dir="$1"
    local model="$2"
    local command="$3"
    local time="$4"
    
    # Validate directory
    if [ -z "$dir" ]; then
        echo "ERROR: Directory is required"
        return 1
    fi
    
    # Convert relative path to absolute
    if [[ "$dir" != /* ]]; then
        dir="$(pwd)/$dir"
    fi
    
    if [ ! -d "$dir" ]; then
        echo "ERROR: Directory does not exist: $dir"
        return 1
    fi
    
    # Validate model
    case "$model" in
        "4-sonnet"|"4-opus"|"4-haiku"|"3.5-sonnet"|"3.5-haiku")
            ;;
        *)
            echo "ERROR: Invalid model: $model"
            echo "Supported models: 4-sonnet, 4-opus, 4-haiku, 3.5-sonnet, 3.5-haiku"
            return 1
            ;;
    esac
    
    # Validate command
    if [ -z "$command" ]; then
        echo "ERROR: Command is required"
        return 1
    fi
    
    # Validate time format (optional)
    if [ -n "$time" ]; then
        if ! [[ "$time" =~ ^[0-9]{2}:[0-9]{2}$ ]] && ! [[ "$time" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}[[:space:]][0-9]{2}:[0-9]{2}$ ]]; then
            echo "ERROR: Invalid time format. Use HH:MM or YYYY-MM-DD HH:MM"
            return 1
        fi
    fi
    
    return 0
}

# Function to create work configuration
create_work_config() {
    local dir="$1"
    local model="$2"
    local command="$3"
    local time="$4"
    
    # Convert relative path to absolute
    if [[ "$dir" != /* ]]; then
        dir="$(cd "$dir" && pwd)"
    fi
    
    if ! validate_work_config "$dir" "$model" "$command" "$time"; then
        return 1
    fi
    
    # Create configuration JSON
    cat > "$WORK_CONFIG_FILE" << EOF
{
  "work_directory": "$dir",
  "model": "$model",
  "command": "$command",
  "schedule_time": "$time",
  "created_at": "$(date -Iseconds)",
  "last_executed": "",
  "execution_count": 0,
  "enabled": true
}
EOF
    
    echo "Work configuration created successfully:"
    echo "  Directory: $dir"
    echo "  Model: $model"
    echo "  Command: $command"
    echo "  Schedule: ${time:-'immediate'}"
    echo "  Config file: $WORK_CONFIG_FILE"
    
    return 0
}

# Function to load work configuration
load_work_config() {
    if [ ! -f "$WORK_CONFIG_FILE" ]; then
        echo "ERROR: No work configuration found at: $WORK_CONFIG_FILE"
        echo "Create one with: $0 create <directory> <model> <command> [time]"
        return 1
    fi
    
    # Parse JSON using grep and sed (bash-compatible)
    WORK_DIR=$(grep '"work_directory"' "$WORK_CONFIG_FILE" | sed 's/.*: *"\([^"]*\)".*/\1/')
    WORK_MODEL=$(grep '"model"' "$WORK_CONFIG_FILE" | sed 's/.*: *"\([^"]*\)".*/\1/')
    WORK_COMMAND=$(grep '"command"' "$WORK_CONFIG_FILE" | sed 's/.*: *"\([^"]*\)".*/\1/')
    WORK_SCHEDULE=$(grep '"schedule_time"' "$WORK_CONFIG_FILE" | sed 's/.*: *"\([^"]*\)".*/\1/')
    WORK_ENABLED=$(grep '"enabled"' "$WORK_CONFIG_FILE" | sed 's/.*: *\([^,}]*\).*/\1/')
    
    # Export for use by calling scripts
    export WORK_DIR WORK_MODEL WORK_COMMAND WORK_SCHEDULE WORK_ENABLED
    
    return 0
}

# Function to show current configuration
show_config() {
    if [ ! -f "$WORK_CONFIG_FILE" ]; then
        echo "No work configuration found"
        echo "Create one with: $0 create <directory> <model> <command> [time]"
        return 1
    fi
    
    echo "Current Work Configuration:"
    echo "=========================="
    
    if load_work_config; then
        echo "Directory: $WORK_DIR"
        echo "Model: $WORK_MODEL"
        echo "Command: $WORK_COMMAND"
        echo "Schedule: ${WORK_SCHEDULE:-'immediate'}"
        echo "Enabled: $WORK_ENABLED"
        echo ""
        echo "Full configuration:"
        cat "$WORK_CONFIG_FILE" | sed 's/^/  /'
    fi
}

# Function to update configuration field
update_config_field() {
    local field="$1"
    local value="$2"
    
    if [ ! -f "$WORK_CONFIG_FILE" ]; then
        echo "ERROR: No configuration file found"
        return 1
    fi
    
    case "$field" in
        "directory"|"work_directory")
            if [ ! -d "$value" ]; then
                echo "ERROR: Directory does not exist: $value"
                return 1
            fi
            # Convert to absolute path
            if [[ "$value" != /* ]]; then
                value="$(cd "$value" && pwd)"
            fi
            sed -i.bak 's|"work_directory": "[^"]*"|"work_directory": "'"$value"'"|' "$WORK_CONFIG_FILE"
            ;;
        "model")
            if ! validate_work_config "/tmp" "$value" "test" ""; then
                return 1
            fi
            sed -i.bak 's/"model": "[^"]*"/"model": "'"$value"'"/' "$WORK_CONFIG_FILE"
            ;;
        "command")
            if [ -z "$value" ]; then
                echo "ERROR: Command cannot be empty"
                return 1
            fi
            # Escape special characters for sed
            value=$(echo "$value" | sed 's/[[\.*^$()+?{|]/\\&/g')
            sed -i.bak 's/"command": "[^"]*"/"command": "'"$value"'"/' "$WORK_CONFIG_FILE"
            ;;
        "schedule"|"schedule_time")
            if [ -n "$value" ] && ! [[ "$value" =~ ^[0-9]{2}:[0-9]{2}$ ]] && ! [[ "$value" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}[[:space:]][0-9]{2}:[0-9]{2}$ ]]; then
                echo "ERROR: Invalid time format. Use HH:MM or YYYY-MM-DD HH:MM"
                return 1
            fi
            sed -i.bak 's/"schedule_time": "[^"]*"/"schedule_time": "'"$value"'"/' "$WORK_CONFIG_FILE"
            ;;
        "enabled")
            if [[ "$value" != "true" ]] && [[ "$value" != "false" ]]; then
                echo "ERROR: enabled must be true or false"
                return 1
            fi
            sed -i.bak 's/"enabled": [^,}]*/"enabled": '"$value"'/' "$WORK_CONFIG_FILE"
            ;;
        *)
            echo "ERROR: Unknown field: $field"
            echo "Available fields: directory, model, command, schedule, enabled"
            return 1
            ;;
    esac
    
    # Remove backup file if update was successful
    rm -f "$WORK_CONFIG_FILE.bak"
    echo "Updated $field successfully"
    return 0
}

# Function to create command template
create_template() {
    local name="$1"
    local command="$2"
    
    if [ -z "$name" ] || [ -z "$command" ]; then
        echo "ERROR: Template name and command are required"
        return 1
    fi
    
    create_templates_dir
    
    local template_file="$WORK_TEMPLATES_DIR/$name.txt"
    echo "$command" > "$template_file"
    echo "Template '$name' created: $template_file"
}

# Function to list templates
list_templates() {
    create_templates_dir
    
    echo "Available command templates:"
    if [ -d "$WORK_TEMPLATES_DIR" ] && [ "$(ls -A "$WORK_TEMPLATES_DIR" 2>/dev/null)" ]; then
        for template in "$WORK_TEMPLATES_DIR"/*.txt; do
            if [ -f "$template" ]; then
                local name=$(basename "$template" .txt)
                local command=$(cat "$template")
                echo "  $name: $command"
            fi
        done
    else
        echo "  No templates found"
        echo "  Create one with: $0 template <name> <command>"
    fi
}

# Function to use template
use_template() {
    local name="$1"
    local template_file="$WORK_TEMPLATES_DIR/$name.txt"
    
    if [ ! -f "$template_file" ]; then
        echo "ERROR: Template '$name' not found"
        list_templates
        return 1
    fi
    
    cat "$template_file"
}

# Function to remove configuration
remove_config() {
    if [ -f "$WORK_CONFIG_FILE" ]; then
        echo "Removing work configuration..."
        rm "$WORK_CONFIG_FILE"
        echo "Work configuration removed"
    else
        echo "No work configuration found"
    fi
}

# Main function
main() {
    case "$1" in
        "create")
            if [ $# -ge 4 ]; then
                create_work_config "$2" "$3" "$4" "$5"
            else
                echo "Usage: $0 create <directory> <model> <command> [schedule_time]"
                echo ""
                echo "Examples:"
                echo "  $0 create /path/to/project 4-sonnet 'continue working on the feature'"
                echo "  $0 create ./myproject 4-sonnet 'resume debugging' '09:00'"
                echo "  $0 create /work 4-sonnet 'continue development' '2025-01-28 14:30'"
                exit 1
            fi
            ;;
        "show"|"status")
            show_config
            ;;
        "update")
            if [ $# -eq 3 ]; then
                update_config_field "$2" "$3"
            else
                echo "Usage: $0 update <field> <value>"
                echo ""
                echo "Fields: directory, model, command, schedule, enabled"
                exit 1
            fi
            ;;
        "template")
            if [ $# -eq 3 ]; then
                create_template "$2" "$3"
            elif [ $# -eq 2 ]; then
                use_template "$2"
            else
                echo "Usage: $0 template <name> <command>  # Create template"
                echo "   or: $0 template <name>            # Use template"
                exit 1
            fi
            ;;
        "templates")
            list_templates
            ;;
        "remove"|"delete")
            remove_config
            ;;
        "load")
            load_work_config && echo "Configuration loaded successfully"
            ;;
        *)
            echo "Claude Work Configuration Manager"
            echo ""
            echo "Usage: $0 {create|show|update|template|templates|remove|load}"
            echo ""
            echo "Commands:"
            echo "  create <dir> <model> <cmd> [time] - Create work configuration"
            echo "  show                              - Show current configuration"
            echo "  update <field> <value>            - Update configuration field"
            echo "  template <name> <command>         - Create command template"
            echo "  template <name>                   - Show template command"
            echo "  templates                         - List all templates"
            echo "  remove                            - Remove configuration"
            echo "  load                              - Load and validate configuration"
            echo ""
            echo "Models: 4-sonnet, 4-opus, 4-haiku, 3.5-sonnet, 3.5-haiku"
            echo "Time format: HH:MM or YYYY-MM-DD HH:MM"
            ;;
    esac
}

# Export functions for use by other scripts
export -f load_work_config
export -f validate_work_config
export -f create_work_config

# Run main if called directly
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    main "$@"
fi
