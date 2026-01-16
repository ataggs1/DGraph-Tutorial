# Understanding Graph Databases

## What is a Graph Database?

A graph database is a NoSQL database that uses graph structures with nodes, edges, and properties to represent and store data. Unlike relational databases that store data in tables, graph databases store data as interconnected entities.

## Core Concepts

### 1. Nodes (Vertices)
- Represent entities in your data model
- Can have types (like Person, Company, Product)
- Contains properties (attributes)

**Example Node:**
```json
{
  "uid": "0x1",
  "name": "Alice Smith",
  "age": 30,
  "email": "alice@example.com",
  "dgraph.type": "Person"
}
```

### 2. Edges (Relationships)
- Connect nodes together
- Represent relationships between entities
- Can have properties and direction

**Example Edges:**
- Alice → WORKS_FOR → Google
- Alice → FRIENDS_WITH → Bob
- Alice → LIVES_IN → San Francisco

### 3. Properties
- Key-value pairs attached to nodes or edges
- Store additional information about entities and relationships

## Graph vs Relational Databases

| Aspect | Graph Database | Relational Database |
|--------|----------------|-------------------|
| Data Model | Nodes & Edges | Tables & Rows |
| Relationships | First-class citizens | Foreign keys |
| Traversals | Native graph traversal | Complex JOINs |
| Schema | Flexible | Rigid structure |
| Scalability | Horizontal | Vertical (primarily) |

## Why Use Dgraph?

### Advantages:
1. **Native Graph Processing**: Optimized for graph traversals
2. **Distributed**: Horizontally scalable
3. **ACID Transactions**: Ensures data consistency
4. **GraphQL Support**: Modern API interface
5. **Real-time**: Low-latency queries
6. **Open Source**: Community-driven development

### Use Cases:
- **Social Networks**: Friend connections, recommendations
- **Knowledge Graphs**: Wikipedia, enterprise data
- **Fraud Detection**: Transaction patterns
- **Recommendation Engines**: Product suggestions
- **Network Analysis**: Infrastructure monitoring
- **Content Management**: Document relationships

## Real-World Example

Let's model a simple social network:

```
    Alice ←--friends-with--→ Bob
      ↓                        ↓
   works-for              works-for
      ↓                        ↓
   Google ←----competitor----→ Meta
      ↓                        ↓
  located-in              located-in
      ↓                        ↓
  San Francisco ←--same-city--→ Menlo Park
```

In a relational database, this would require multiple tables and complex JOINs. In a graph database, it's a natural representation that's efficient to query.

## Next Steps

Now that you understand the basics, let's set up Dgraph and start building! 

→ Continue to [setup.md](setup.md)