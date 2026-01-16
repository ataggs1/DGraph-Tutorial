#!/bin/bash

# Dgraph Management Utility Script
# Provides common operations for managing your Dgraph learning environment

set -e

# Configuration
DGRAPH_ALPHA_URL="http://localhost:8080"
DGRAPH_ZERO_URL="http://localhost:6080"
RATEL_URL="http://localhost:8000"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}================================${NC}"
}

# Check if Dgraph is running
check_dgraph_health() {
    print_header "Checking Dgraph Health"
    
    # Check Alpha
    if curl -s "$DGRAPH_ALPHA_URL/health" > /dev/null 2>&1; then
        print_status "Dgraph Alpha is healthy at $DGRAPH_ALPHA_URL"
    else
        print_error "Dgraph Alpha is not responding at $DGRAPH_ALPHA_URL"
        return 1
    fi
    
    # Check Zero
    if curl -s "$DGRAPH_ZERO_URL/health" > /dev/null 2>&1; then
        print_status "Dgraph Zero is healthy at $DGRAPH_ZERO_URL"
    else
        print_error "Dgraph Zero is not responding at $DGRAPH_ZERO_URL"
        return 1
    fi
    
    print_status "All Dgraph services are running!"
    return 0
}

# Start Dgraph services
start_dgraph() {
    print_header "Starting Dgraph Services"
    
    if [ -d "../docker" ]; then
        cd ../docker
        print_status "Starting Docker Compose services..."
        docker-compose up -d
        cd - > /dev/null
        
        # Wait for services to be ready
        print_status "Waiting for services to start..."
        sleep 10
        
        check_dgraph_health
    else
        print_error "Docker directory not found. Please ensure you're in the scripts directory."
        exit 1
    fi
}

# Stop Dgraph services
stop_dgraph() {
    print_header "Stopping Dgraph Services"
    
    if [ -d "../docker" ]; then
        cd ../docker
        print_status "Stopping Docker Compose services..."
        docker-compose down
        cd - > /dev/null
    else
        print_error "Docker directory not found."
        exit 1
    fi
}

# Reset all data (DANGEROUS!)
reset_data() {
    print_header "DANGER: Resetting All Data"
    print_warning "This will DELETE ALL DATA in your Dgraph instance!"
    read -p "Are you sure? Type 'YES' to continue: " confirm
    
    if [ "$confirm" = "YES" ]; then
        print_status "Dropping all data..."
        curl -X POST "$DGRAPH_ALPHA_URL/alter" -d '{"drop_all": true}'
        print_status "All data has been dropped!"
    else
        print_status "Data reset cancelled."
    fi
}

# Apply schema from file
apply_schema() {
    local schema_file="$1"
    
    if [ -z "$schema_file" ]; then
        print_error "Usage: $0 schema <schema-file>"
        exit 1
    fi
    
    if [ ! -f "$schema_file" ]; then
        print_error "Schema file '$schema_file' not found!"
        exit 1
    fi
    
    print_header "Applying Schema"
    print_status "Applying schema from: $schema_file"
    
    curl -X POST "$DGRAPH_ALPHA_URL/admin/schema" \
        --data-binary "@$schema_file" \
        -H "Content-Type: text/plain"
    
    print_status "Schema applied successfully!"
}

# Load data from file
load_data() {
    local data_file="$1"
    
    if [ -z "$data_file" ]; then
        print_error "Usage: $0 load <data-file>"
        exit 1
    fi
    
    if [ ! -f "$data_file" ]; then
        print_error "Data file '$data_file' not found!"
        exit 1
    fi
    
    print_header "Loading Data"
    print_status "Loading data from: $data_file"
    
    # Determine content type based on file extension
    if [[ "$data_file" == *.json ]]; then
        content_type="application/json"
    elif [[ "$data_file" == *.rdf ]]; then
        content_type="application/rdf"
    else
        print_warning "Unknown file type, assuming JSON"
        content_type="application/json"
    fi
    
    curl -X POST "$DGRAPH_ALPHA_URL/mutate" \
        --data-binary "@$data_file" \
        -H "Content-Type: $content_type"
    
    print_status "Data loaded successfully!"
}

# Export data
export_data() {
    local export_dir="$1"
    
    if [ -z "$export_dir" ]; then
        export_dir="./exports/export_$(date +%Y%m%d_%H%M%S)"
    fi
    
    print_header "Exporting Data"
    print_status "Exporting to: $export_dir"
    
    curl -X POST "$DGRAPH_ALPHA_URL/admin/export" \
        -H "Content-Type: application/json" \
        -d "{\"destination\": \"$export_dir\"}"
    
    print_status "Export initiated! Check Dgraph logs for completion."
}

# Query data
query_data() {
    local query_file="$1"
    
    if [ -z "$query_file" ]; then
        print_error "Usage: $0 query <query-file>"
        exit 1
    fi
    
    if [ ! -f "$query_file" ]; then
        print_error "Query file '$query_file' not found!"
        exit 1
    fi
    
    print_header "Executing Query"
    print_status "Running query from: $query_file"
    
    curl -X POST "$DGRAPH_ALPHA_URL/query" \
        --data-binary "@$query_file" \
        -H "Content-Type: application/graphql+-" \
        | python3 -m json.tool 2>/dev/null || cat
}

# Get cluster status
cluster_status() {
    print_header "Cluster Status"
    
    print_status "Zero cluster state:"
    curl -s "$DGRAPH_ZERO_URL/state" | python3 -m json.tool 2>/dev/null || curl -s "$DGRAPH_ZERO_URL/state"
    
    echo ""
    print_status "Alpha cluster state:"
    curl -s "$DGRAPH_ALPHA_URL/state" | python3 -m json.tool 2>/dev/null || curl -s "$DGRAPH_ALPHA_URL/state"
}

# Setup a project
setup_project() {
    local project_name="$1"
    
    if [ -z "$project_name" ]; then
        print_error "Usage: $0 setup <project-name>"
        print_status "Available projects:"
        ls -1 ../06-projects/ | grep -v README.md
        exit 1
    fi
    
    local project_dir="../06-projects/$project_name"
    
    if [ ! -d "$project_dir" ]; then
        print_error "Project '$project_name' not found!"
        print_status "Available projects:"
        ls -1 ../06-projects/ | grep -v README.md
        exit 1
    fi
    
    print_header "Setting up Project: $project_name"
    
    # Check if Dgraph is running
    if ! check_dgraph_health > /dev/null 2>&1; then
        print_status "Starting Dgraph services first..."
        start_dgraph
    fi
    
    # Apply schema if it exists
    if [ -f "$project_dir/schema.graphql" ]; then
        print_status "Applying project schema..."
        apply_schema "$project_dir/schema.graphql"
    fi
    
    # Load sample data if it exists
    if [ -f "$project_dir/sample-data.json" ]; then
        print_status "Loading sample data..."
        load_data "$project_dir/sample-data.json"
    fi
    
    print_status "Project setup complete!"
    print_status "You can now:"
    echo "  - Open Ratel UI: $RATEL_URL"
    echo "  - Run queries from: $project_dir/queries/"
    echo "  - View documentation: $project_dir/README.md"
}

# Open Ratel UI
open_ui() {
    print_header "Opening Dgraph Ratel UI"
    
    if command -v xdg-open > /dev/null; then
        xdg-open "$RATEL_URL"
    elif command -v open > /dev/null; then
        open "$RATEL_URL"
    elif command -v start > /dev/null; then
        start "$RATEL_URL"
    else
        print_status "Please open $RATEL_URL in your browser"
    fi
}

# Show help
show_help() {
    echo "Dgraph Learning Project Management Script"
    echo ""
    echo "Usage: $0 <command> [options]"
    echo ""
    echo "Commands:"
    echo "  start                   - Start Dgraph services"
    echo "  stop                    - Stop Dgraph services"
    echo "  status                  - Check Dgraph health"
    echo "  cluster                 - Show cluster status"
    echo "  reset                   - Reset all data (DANGEROUS!)"
    echo "  schema <file>           - Apply schema from file"
    echo "  load <file>             - Load data from file"
    echo "  export [dir]            - Export data to directory"
    echo "  query <file>            - Execute query from file"
    echo "  setup <project>         - Setup and initialize a project"
    echo "  ui                      - Open Ratel UI in browser"
    echo "  help                    - Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 start"
    echo "  $0 setup social-media"
    echo "  $0 schema ../02-schema-design/schema-examples/movie-schema.graphql"
    echo "  $0 load ../03-mutations/sample-data.json"
    echo "  $0 query ../04-queries/examples/user-feed.graphql"
}

# Main script logic
case "${1:-help}" in
    "start")
        start_dgraph
        ;;
    "stop")
        stop_dgraph
        ;;
    "status")
        check_dgraph_health
        ;;
    "cluster")
        cluster_status
        ;;
    "reset")
        reset_data
        ;;
    "schema")
        apply_schema "$2"
        ;;
    "load")
        load_data "$2"
        ;;
    "export")
        export_data "$2"
        ;;
    "query")
        query_data "$2"
        ;;
    "setup")
        setup_project "$2"
        ;;
    "ui")
        open_ui
        ;;
    "help"|*)
        show_help
        ;;
esac