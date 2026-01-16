# Advanced Dgraph Features

Explore powerful advanced features that make Dgraph suitable for production applications.

## Table of Contents

1. [Transactions](#transactions)
2. [Access Control](#access-control)
3. [Graph Algorithms](#graph-algorithms)
4. [Performance Optimization](#performance-optimization)
5. [Backup and Recovery](#backup-and-recovery)
6. [Clustering](#clustering)

## Transactions

### ACID Properties

Dgraph provides ACID transactions:
- **Atomicity**: All operations succeed or fail together
- **Consistency**: Data integrity is maintained
- **Isolation**: Concurrent transactions don't interfere
- **Durability**: Committed changes persist

### Read-Write Transactions

```bash
curl -X POST localhost:8080/txn/start
# Returns transaction ID

curl -X POST localhost:8080/mutate?startTs=<txn_id> \
  -H "Content-Type: application/json" \
  -d '{
    "set": [{
      "uid": "_:user",
      "dgraph.type": "User",
      "username": "newuser",
      "email": "new@example.com"
    }]
  }'

curl -X POST localhost:8080/txn/commit?startTs=<txn_id>
```

### Conditional Upserts

```json
{
  "query": "query { user as var(func: eq(email, \"user@example.com\")) }",
  "mutations": [
    {
      "set": {
        "uid": "uid(user)",
        "dgraph.type": "User",
        "email": "user@example.com",
        "last_login": "2024-01-25T10:00:00Z"
      },
      "cond": "@if(eq(len(user), 1))"
    },
    {
      "set": {
        "uid": "_:newuser",
        "dgraph.type": "User",
        "email": "user@example.com",
        "created_at": "2024-01-25T10:00:00Z"
      },
      "cond": "@if(eq(len(user), 0))"
    }
  ]
}
```

## Access Control

### User Management

```graphql
# Create users
mutation {
  addUser(input: {
    name: "alice",
    password: "secretpassword"
  }) {
    user {
      name
    }
  }
}

# Create groups
mutation {
  addGroup(input: {
    name: "developers"
  }) {
    group {
      name
    }
  }
}

# Add user to group
mutation {
  updateUser(input: {
    filter: { name: { eq: "alice" } },
    set: {
      groups: [{ name: "developers" }]
    }
  }) {
    user {
      name
      groups {
        name
      }
    }
  }
}
```

### ACL Rules

Define access control rules:

```graphql
# Grant permissions
mutation {
  updateGroup(input: {
    filter: { name: { eq: "developers" } },
    set: {
      rules: [
        {
          predicate: "name",
          permission: 7  # READ(4) + WRITE(2) + MODIFY(1)
        },
        {
          predicate: "email", 
          permission: 4   # READ only
        }
      ]
    }
  }) {
    group {
      name
      rules {
        predicate
        permission
      }
    }
  }
}
```

### Authentication

```bash
# Login to get JWT token
curl -X POST localhost:8080/login \
  -H "Content-Type: application/json" \
  -d '{
    "userid": "alice",
    "password": "secretpassword"
  }'

# Use token in requests
curl -X POST localhost:8080/query \
  -H "Content-Type: application/graphql+-" \
  -H "X-Dgraph-AccessToken: <jwt_token>" \
  -d '{ users(func: type(User)) { name } }'
```

## Graph Algorithms

### Shortest Path

```graphql
{
  shortest_path(func: eq(name, "Alice")) {
    name
    
    # Find shortest path to Bob
    friends @shortest(from: uid, to: eq(name, "Bob")) {
      name
    }
  }
}
```

### K-Shortest Paths

```graphql
{
  k_shortest(func: eq(name, "Alice")) {
    name
    
    # Find 3 shortest paths to Bob
    friends @shortest(from: uid, to: eq(name, "Bob"), numpaths: 3) {
      name
    }
  }
}
```

### Recursive Queries

```graphql
{
  hierarchy(func: eq(name, "CEO")) @recurse(depth: 10) {
    name
    reports_to
    manages
  }
}
```

### PageRank-style Queries

```graphql
{
  influential_users(func: type(User)) {
    name
    follower_count: count(~follows)
    following_count: count(follows)
    influence_score: math(follower_count / (following_count + 1))
  } (orderdesc: val(influence_score), first: 10)
}
```

## Performance Optimization

### Query Optimization

#### 1. Use Proper Indexes

```graphql
# Schema with indexes
type User {
  username: string @index(exact) .
  email: string @index(exact) @upsert .
  name: string @index(term) .
  age: int @index(int) .
  created_at: dateTime @index(year, month, day) .
}
```

#### 2. Limit Results

```graphql
{
  users(func: type(User), first: 100) {
    username
    posts(first: 10) {
      content
      likes(first: 20) {
        username
      }
    }
  }
}
```

#### 3. Use Variables for Complex Queries

```graphql
{
  # Define variables first
  user_posts as var(func: type(User)) {
    posts {
      like_count as count(likes)
    }
    total_likes as sum(val(like_count))
  }
  
  # Use variables in main query
  top_users(func: uid(user_posts), orderdesc: val(total_likes), first: 10) {
    username
    total_likes: val(total_likes)
  }
}
```

### Index Strategies

#### Composite Indexes

```graphql
# For queries like: func: eq(status, "active") AND gt(created_at, "2024-01-01")
type Post {
  status: string @index(exact) .
  created_at: dateTime @index(year, month, day) .
  status_date: string @index(exact) .  # Composite: "active_2024-01-25"
}
```

#### Geographic Indexes

```graphql
type Location {
  name: string @index(term) .
  coordinates: geo @index(geo) .
}

# Query nearby locations
{
  nearby(func: near(coordinates, [37.7749, -122.4194], 1000)) {
    name
    coordinates
  }
}
```

## Backup and Recovery

### Export Data

```bash
# Export entire database
curl localhost:8080/admin/export

# Export specific predicates
curl -X POST localhost:8080/admin/export \
  -d '{"format": "json", "predicates": ["name", "email", "friends"]}'
```

### Import Data

```bash
# Import RDF data
dgraph live -f data.rdf -a localhost:9080 -z localhost:5080

# Import JSON data
dgraph live -f data.json -a localhost:9080 -z localhost:5080
```

### Binary Backups

```bash
# Create binary backup
curl -X POST localhost:8080/admin/backup \
  -d '{"destination": "/backup/folder"}'

# Restore from backup
dgraph restore -p /backup/folder -z localhost:5080
```

### Incremental Backups

```bash
# Full backup
curl -X POST localhost:8080/admin/backup \
  -d '{"destination": "s3://backup-bucket/full"}'

# Incremental backup (since last backup)
curl -X POST localhost:8080/admin/backup \
  -d '{
    "destination": "s3://backup-bucket/incremental",
    "since": 12345  // Last backup timestamp
  }'
```

## Clustering

### Multi-Node Setup

#### docker-compose for 3-node cluster

```yaml
version: "3.5"
services:
  zero1:
    image: dgraph/dgraph:latest
    command: dgraph zero --my=zero1:5080 --replicas=3
    ports: ["5080:5080", "6080:6080"]
    
  zero2:
    image: dgraph/dgraph:latest  
    command: dgraph zero --my=zero2:5080 --peer=zero1:5080 --replicas=3
    ports: ["5081:5080", "6081:6080"]
    
  zero3:
    image: dgraph/dgraph:latest
    command: dgraph zero --my=zero3:5080 --peer=zero1:5080 --replicas=3  
    ports: ["5082:5080", "6082:6080"]

  alpha1:
    image: dgraph/dgraph:latest
    command: dgraph alpha --my=alpha1:7080 --zero=zero1:5080,zero2:5080,zero3:5080
    ports: ["8080:8080", "9080:9080"]
    
  alpha2:
    image: dgraph/dgraph:latest
    command: dgraph alpha --my=alpha2:7080 --zero=zero1:5080,zero2:5080,zero3:5080
    ports: ["8081:8080", "9081:9080"]
    
  alpha3:
    image: dgraph/dgraph:latest
    command: dgraph alpha --my=alpha3:7080 --zero=zero1:5080,zero2:5080,zero3:5080  
    ports: ["8082:8080", "9082:9080"]
```

### Sharding

Dgraph automatically shards data across nodes:

```bash
# Check cluster status
curl localhost:6080/state

# Move tablet to different group
curl -X POST localhost:6080/moveTablet \
  -d '{"tablet": "name", "dstGroup": 2}'
```

### Replication

```bash
# Set replication factor
curl -X POST localhost:6080/assign \
  -d '{"what": "uids", "num": 1000, "replicas": 3}'
```

## Monitoring and Metrics

### Health Checks

```bash
# Alpha health
curl localhost:8080/health

# Zero health  
curl localhost:6080/health

# Cluster state
curl localhost:6080/state
```

### Prometheus Metrics

```yaml
# prometheus.yml
scrape_configs:
  - job_name: 'dgraph-alpha'
    static_configs:
      - targets: ['localhost:8080']
    metrics_path: /debug/prometheus_metrics
    
  - job_name: 'dgraph-zero'
    static_configs:
      - targets: ['localhost:6080']
    metrics_path: /debug/prometheus_metrics
```

### Custom Metrics

Query performance metrics:

```graphql
{
  stats(func: type(User)) @profile {
    count(uid)
  }
}
```

## Security Best Practices

### 1. Enable TLS

```bash
dgraph alpha \
  --tls_cert_file=server.crt \
  --tls_private_key_file=server.key \
  --tls_client_auth=REQUIRE
```

### 2. Network Security

```yaml
# docker-compose with network isolation
networks:
  dgraph-internal:
    driver: bridge
    internal: true
  dgraph-external:
    driver: bridge
```

### 3. Access Control

```graphql
# Principle of least privilege
mutation {
  updateGroup(input: {
    filter: { name: { eq: "readonly" } },
    set: {
      rules: [
        { predicate: "*", permission: 4 }  # READ only
      ]
    }
  })
}
```

### 4. Audit Logging

```bash
dgraph alpha --audit_file=/var/log/dgraph/audit.log
```

## Next Steps

You now have comprehensive knowledge of Dgraph! Ready to build real projects?

→ Continue to [../06-projects/](../06-projects/) for complete example applications
→ Check out [performance-tuning.md](performance-tuning.md) for optimization tips