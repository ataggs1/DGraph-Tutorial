# Setting Up Dgraph

This guide will help you set up Dgraph for learning and development.

## Option 1: Docker Setup (Recommended)

### Single Node Setup

Create a simple single-node Dgraph instance for learning:

```bash
# Pull the latest Dgraph image
docker pull dgraph/dgraph:latest

# Create a directory for data persistence
mkdir dgraph-data

# Start Dgraph Zero (cluster management)
docker run -it -p 5080:5080 -p 6080:6080 -v $(pwd)/dgraph-data:/dgraph dgraph/dgraph:latest dgraph zero

# In another terminal, start Dgraph Alpha (data server)
docker run -it -p 8080:8080 -p 9080:9080 -v $(pwd)/dgraph-data:/dgraph dgraph/dgraph:latest dgraph alpha --zero=host.docker.internal:5080

# Start Ratel (UI) - Optional
docker run -it -p 8000:8000 dgraph/dgraph:latest dgraph-ratel
```

### Docker Compose Setup (Easier)

We'll create a docker-compose file for you in the next step!

## Option 2: Cloud Setup

### Dgraph Cloud
1. Visit [https://cloud.dgraph.io](https://cloud.dgraph.io)
2. Sign up for a free account
3. Create a new deployment
4. Note your GraphQL endpoint and API key

## Option 3: Binary Installation

### Linux/macOS
```bash
# Download and install
curl https://get.dgraph.io -sSf | bash

# Start Dgraph
dgraph zero &
dgraph alpha --zero=localhost:5080 &
```

### Windows
1. Download from [GitHub Releases](https://github.com/dgraph-io/dgraph/releases)
2. Extract to a folder in your PATH
3. Run `dgraph.exe zero` and `dgraph.exe alpha`

## Verification

Once Dgraph is running, verify the setup:

### Health Check
```bash
curl localhost:8080/health
```
Expected response: `{"status":"healthy"}`

### Version Check
```bash
curl localhost:8080/state
```

### Access Ratel UI
Open your browser to [http://localhost:8000](http://localhost:8000)

## Default Ports

| Service | Port | Purpose |
|---------|------|---------|
| Zero | 5080 | Cluster management |
| Alpha | 8080 | HTTP API |
| Alpha | 9080 | GRPC API |
| Ratel | 8000 | Web UI |

## Next Steps

Once you have Dgraph running:

1. **Test the connection** using the verification steps above
2. **Explore the UI** at http://localhost:8000
3. **Continue to schema design** → [../02-schema-design/README.md](../02-schema-design/README.md)

## Troubleshooting

### Common Issues:

1. **Port conflicts**: Make sure ports 5080, 8080, 9080, 8000 are available
2. **Permission issues**: Ensure Docker has proper permissions
3. **Memory issues**: Dgraph needs at least 1GB RAM for basic operations

### Useful Commands:

```bash
# Check if Dgraph is running
docker ps | grep dgraph

# View Dgraph logs
docker logs <container-id>

# Stop all Dgraph containers
docker stop $(docker ps -q --filter ancestor=dgraph/dgraph)
```

## Configuration Files

The docker-compose setup (next file) will include:
- Persistent data volumes
- Proper networking
- Environment variables
- Health checks

→ Continue to [../docker/docker-compose.yml](../docker/docker-compose.yml)