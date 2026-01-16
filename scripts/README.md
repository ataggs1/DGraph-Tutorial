# Dgraph Management Scripts

This directory contains utility scripts to help you manage your Dgraph learning environment.

## Quick Start

### Windows (PowerShell/Command Prompt)
```cmd
# Remember to use .\ prefix in PowerShell
.\dgraph-manager.bat help

# Common commands
.\dgraph-manager.bat start
.\dgraph-manager.bat status
.\dgraph-manager.bat schema "..\02-schema-design\schemas\movie-database.graphql"
.\dgraph-manager.bat ui
```

### Linux/macOS
```bash
chmod +x dgraph-manager.sh
./dgraph-manager.sh help

# Common commands
./dgraph-manager.sh start
./dgraph-manager.sh status
./dgraph-manager.sh schema "../02-schema-design/schemas/movie-database.graphql"
./dgraph-manager.sh ui
```

## Available Commands

| Command | Description | Example |
|---------|-------------|---------|
| `start` | Start Dgraph services | `.\dgraph-manager.bat start` |
| `stop` | Stop Dgraph services | `.\dgraph-manager.bat stop` |
| `status` | Check if Dgraph is running | `.\dgraph-manager.bat status` |
| `schema <file>` | Apply schema from file | `.\dgraph-manager.bat schema "..\02-schema-design\schemas\movie-database.graphql"` |
| `load <file>` | Load data from JSON/RDF file | `.\dgraph-manager.bat load "..\03-mutations\sample-data.json"` |
| `query <file>` | Execute query from file | `.\dgraph-manager.bat query "..\04-queries\examples\basic.graphql"` |
| `reset` | Delete all data (DANGEROUS!) | `.\dgraph-manager.bat reset` |
| `ui` | Open Ratel web interface | `.\dgraph-manager.bat ui` |
| `cluster` | Show cluster status | `.\dgraph-manager.bat cluster` |
| `help` | Show help message | `.\dgraph-manager.bat help` |

## Windows PowerShell Notes

- **Always use `.\` prefix**: `.\dgraph-manager.bat command`
- **Use quotes for paths with spaces**: `"C:\path with spaces\file.graphql"`
- **The script automatically uses `curl.exe`** instead of PowerShell's curl alias

## Troubleshooting

### Common Issues

1. **"Command not found"**
   - Use `.\dgraph-manager.bat` not `dgraph-manager.bat` in PowerShell

2. **"curl not found"**
   - Install curl: `winget install cURL.cURL`
   - Or use Windows 10/11 built-in curl

3. **"Docker not found"**
   - Install Docker Desktop
   - Make sure Docker service is running

4. **"Schema error"**
   - Check schema syntax in the `.graphql` file
   - Ensure proper Dgraph schema format (not GraphQL type definitions)

### File Locations

- **Schema files**: `../02-schema-design/schemas/`
- **Sample data**: `../03-mutations/sample-data.json`
- **Example queries**: `../04-queries/examples/`
- **Docker config**: `../docker/docker-compose.yml`

### Prerequisites

- Docker and Docker Compose
- curl (usually included with Windows 10/11)
- PowerShell 5.0+ or Command Prompt

## Example Workflow

```cmd
# 1. Start Dgraph
.\dgraph-manager.bat start

# 2. Apply a schema
.\dgraph-manager.bat schema "..\02-schema-design\schemas\movie-database.graphql"

# 3. Load sample data (if available)
.\dgraph-manager.bat load "..\03-mutations\movie-sample-data.json"

# 4. Open UI to explore
.\dgraph-manager.bat ui

# 5. Run queries
.\dgraph-manager.bat query "..\04-queries\examples\find-movies.graphql"
```