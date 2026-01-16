# Docker Setup Instructions

## Quick Start

1. **Navigate to the docker directory:**
   ```bash
   cd docker
   ```

2. **Start the Dgraph cluster:**
   ```bash
   docker-compose up -d
   ```

3. **Verify everything is running:**
   ```bash
   docker-compose ps
   ```

4. **Check health:**
   ```bash
   curl localhost:8080/health
   ```

5. **Access the UI:**
   Open [http://localhost:8000](http://localhost:8000) in your browser

## What's Included

This Docker Compose setup includes:

- **dgraph-zero**: Cluster management and metadata
- **dgraph-alpha**: Data server and query processor  
- **dgraph-ratel**: Web-based UI for queries and visualization
- **Persistent storage**: Data survives container restarts
- **Health checks**: Automatic service monitoring

## Management Commands

### Start Services
```bash
docker-compose up -d
```

### Stop Services
```bash
docker-compose down
```

### View Logs
```bash
# All services
docker-compose logs

# Specific service
docker-compose logs dgraph-alpha
```

### Reset Data (Caution!)
```bash
docker-compose down -v
docker-compose up -d
```

### Update Dgraph
```bash
docker-compose pull
docker-compose up -d
```

## Accessing Services

| Service | URL | Purpose |
|---------|-----|---------|
| HTTP API | http://localhost:8080 | REST queries and mutations |
| GraphQL | http://localhost:8080/graphql | GraphQL endpoint |
| Admin | http://localhost:8080/admin | Administrative operations |
| Ratel UI | http://localhost:8000 | Interactive query interface |

## Data Persistence

Data is stored in a Docker volume called `dgraph-data`. This means:
- ✅ Data survives container restarts
- ✅ Data survives system reboots
- ⚠️ Data is lost if volume is deleted (`docker-compose down -v`)

## Next Steps

Once your Dgraph cluster is running:

1. **Test the connection**: Visit http://localhost:8000
2. **Run your first query**: Try `{ q(func: has(dgraph.type)) { uid } }`
3. **Continue learning**: Go to [../02-schema-design/](../02-schema-design/)

## Troubleshooting

### Services won't start
- Check if ports are already in use: `netstat -tlnp | grep 8080`
- Ensure Docker has enough memory (2GB+ recommended)

### UI not accessible
- Wait 30 seconds for health checks to pass
- Check logs: `docker-compose logs dgraph-ratel`

### Data corruption
- Stop services: `docker-compose down`
- Remove volumes: `docker volume rm docker_dgraph-data`
- Restart: `docker-compose up -d`