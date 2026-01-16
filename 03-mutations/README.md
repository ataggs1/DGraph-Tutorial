# Mutations: Adding and Modifying Data

Mutations are operations that modify data in your Dgraph database. Learn how to create, update, and delete data effectively.

## Types of Mutations

1. **Set Mutations**: Add or update data
2. **Delete Mutations**: Remove data
3. **Upserts**: Insert or update based on conditions

## Basic Set Mutations

### JSON Format

```json
{
  "set": [
    {
      "uid": "_:alice",
      "dgraph.type": "Person",
      "name": "Alice Smith",
      "age": 30,
      "email": "alice@example.com"
    },
    {
      "uid": "_:bob",
      "dgraph.type": "Person", 
      "name": "Bob Johnson",
      "age": 28,
      "email": "bob@example.com"
    },
    {
      "uid": "_:alice",
      "friends": [{"uid": "_:bob"}]
    }
  ]
}
```

### RDF Format (Alternative)

```rdf
_:alice <dgraph.type> "Person" .
_:alice <name> "Alice Smith" .
_:alice <age> "30"^^<xs:int> .
_:alice <email> "alice@example.com" .
_:alice <friends> _:bob .

_:bob <dgraph.type> "Person" .
_:bob <name> "Bob Johnson" .
_:bob <age> "28"^^<xs:int> .
_:bob <email> "bob@example.com" .
```

## Working with UIDs

### Blank Nodes (New Data)
- Use `_:identifier` for new nodes
- Dgraph assigns permanent UIDs automatically

```json
{
  "set": [
    {
      "uid": "_:newuser",
      "dgraph.type": "User",
      "username": "johndoe",
      "email": "john@example.com"
    }
  ]
}
```

### Existing Nodes
- Use actual UID (e.g., `0x1`) to update existing nodes
- Query first to get the UID

```json
{
  "set": [
    {
      "uid": "0x1",
      "age": 31
    }
  ]
}
```

## Practical Examples

### Example 1: Creating a Movie Database

```json
{
  "set": [
    {
      "uid": "_:inception",
      "dgraph.type": "Movie",
      "title": "Inception",
      "release_date": "2010-07-16T00:00:00Z",
      "duration": 148,
      "rating": 8.8
    },
    {
      "uid": "_:nolan",
      "dgraph.type": "Person",
      "name": "Christopher Nolan",
      "birth_date": "1970-07-30T00:00:00Z"
    },
    {
      "uid": "_:dicaprio",
      "dgraph.type": "Person", 
      "name": "Leonardo DiCaprio",
      "birth_date": "1974-11-11T00:00:00Z"
    },
    {
      "uid": "_:action",
      "dgraph.type": "Genre",
      "name": "Action"
    },
    {
      "uid": "_:scifi",
      "dgraph.type": "Genre",
      "name": "Science Fiction"
    },
    {
      "uid": "_:inception",
      "directors": [{"uid": "_:nolan"}],
      "actors": [{"uid": "_:dicaprio"}],
      "genres": [{"uid": "_:action"}, {"uid": "_:scifi"}]
    }
  ]
}
```

### Example 2: Building a Social Network

```json
{
  "set": [
    {
      "uid": "_:alice",
      "dgraph.type": "User",
      "username": "alice123",
      "display_name": "Alice Smith",
      "email": "alice@example.com",
      "joined_at": "2024-01-15T10:00:00Z"
    },
    {
      "uid": "_:bob",
      "dgraph.type": "User",
      "username": "bob_j",
      "display_name": "Bob Johnson", 
      "email": "bob@example.com",
      "joined_at": "2024-01-20T14:30:00Z"
    },
    {
      "uid": "_:post1",
      "dgraph.type": "Post",
      "content": "Hello Dgraph world! 🌍",
      "created_at": "2024-01-25T09:00:00Z",
      "author": {"uid": "_:alice"}
    },
    {
      "uid": "_:tech",
      "dgraph.type": "Hashtag",
      "tag": "technology"
    },
    {
      "uid": "_:alice",
      "follows": [{"uid": "_:bob"}]
    },
    {
      "uid": "_:bob",
      "liked_posts": [{"uid": "_:post1"}]
    },
    {
      "uid": "_:post1",
      "hashtags": [{"uid": "_:tech"}]
    }
  ]
}
```

## Update Operations

### Adding Properties to Existing Nodes

First, find the UID:
```graphql
{
  q(func: eq(username, "alice123")) {
    uid
    username
  }
}
```

Then update:
```json
{
  "set": [
    {
      "uid": "0x2",
      "bio": "Software engineer passionate about graph databases",
      "location": "San Francisco"
    }
  ]
}
```

### Adding Relationships

```json
{
  "set": [
    {
      "uid": "0x2",
      "follows": [{"uid": "0x3"}, {"uid": "0x4"}]
    }
  ]
}
```

### Appending to Lists

To add to existing lists without removing current values:
```json
{
  "set": [
    {
      "uid": "0x2",
      "hobbies": ["photography", "hiking"]
    }
  ]
}
```

## Delete Operations

### Delete Specific Properties

```json
{
  "delete": [
    {
      "uid": "0x2",
      "bio": null
    }
  ]
}
```

### Delete Relationships

```json
{
  "delete": [
    {
      "uid": "0x2",
      "follows": [{"uid": "0x3"}]
    }
  ]
}
```

### Delete Entire Node

```json
{
  "delete": [
    {
      "uid": "0x2"
    }
  ]
}
```

## Upserts

Upserts allow you to insert if not exists, or update if exists:

```json
{
  "query": "query { q(func: eq(email, \"alice@example.com\")) { v as uid } }",
  "set": {
    "uid": "uid(v)",
    "dgraph.type": "User",
    "email": "alice@example.com",
    "last_login": "2024-01-25T10:00:00Z"
  },
  "cond": "@if(eq(len(v), 0))"
}
```

## Execution Methods

### Using cURL

```bash
# JSON mutation
curl -X POST localhost:8080/mutate \
  -H "Content-Type: application/json" \
  -d @mutation.json

# RDF mutation  
curl -X POST localhost:8080/mutate \
  -H "Content-Type: application/rdf" \
  -d @mutation.rdf
```

### Using Ratel UI

1. Open http://localhost:8000
2. Go to "Mutate" tab
3. Choose JSON or RDF format
4. Paste your mutation
5. Click "Run"

### Using GraphQL

```graphql
mutation {
  addUser(input: {
    username: "charlie",
    email: "charlie@example.com",
    display_name: "Charlie Brown"
  }) {
    user {
      uid
      username
    }
  }
}
```

## Best Practices

### 1. Use Transactions
```json
{
  "mutations": [
    {
      "set": [
        {
          "uid": "_:user",
          "dgraph.type": "User",
          "username": "newuser"
        }
      ]
    },
    {
      "set": [
        {
          "uid": "_:profile",
          "dgraph.type": "Profile", 
          "user": {"uid": "_:user"}
        }
      ]
    }
  ]
}
```

### 2. Validate Input Data
```javascript
function validateUser(user) {
  if (!user.email || !user.username) {
    throw new Error("Email and username required");
  }
  if (user.age && (user.age < 0 || user.age > 150)) {
    throw new Error("Invalid age");
  }
  return true;
}
```

### 3. Handle Errors Gracefully
```javascript
try {
  const response = await fetch('http://localhost:8080/mutate', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(mutation)
  });
  
  if (!response.ok) {
    throw new Error(`Mutation failed: ${response.status}`);
  }
  
  const result = await response.json();
  console.log('Created UIDs:', result.data.uids);
} catch (error) {
  console.error('Mutation error:', error);
}
```

### 4. Batch Operations
```json
{
  "set": [
    {"uid": "_:user1", "dgraph.type": "User", "username": "user1"},
    {"uid": "_:user2", "dgraph.type": "User", "username": "user2"},
    {"uid": "_:user3", "dgraph.type": "User", "username": "user3"}
  ]
}
```

## Common Patterns

### Creating Hierarchical Data

```json
{
  "set": [
    {
      "uid": "_:company",
      "dgraph.type": "Company",
      "name": "TechCorp"
    },
    {
      "uid": "_:engineering",
      "dgraph.type": "Department",
      "name": "Engineering",
      "company": {"uid": "_:company"}
    },
    {
      "uid": "_:alice",
      "dgraph.type": "Employee",
      "name": "Alice Smith",
      "department": {"uid": "_:engineering"},
      "company": {"uid": "_:company"}
    }
  ]
}
```

### Time-series Data

```json
{
  "set": [
    {
      "uid": "_:metric1",
      "dgraph.type": "Metric",
      "timestamp": "2024-01-25T10:00:00Z",
      "value": 95.5,
      "metric_name": "cpu_usage",
      "server": {"uid": "0x1"}
    }
  ]
}
```

## Next Steps

Now that you can add and modify data, let's learn how to query it effectively!

→ Continue to [../04-queries/](../04-queries/) to master Dgraph queries