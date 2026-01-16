# Schema Design in Dgraph

Understanding how to design effective schemas is crucial for building performant and maintainable graph databases.

## What is a Schema?

A schema defines:
- **Types**: Categories of nodes (e.g., Person, Company)
- **Predicates**: Properties and relationships
- **Indexes**: How data should be indexed for queries
- **Constraints**: Rules for data integrity

## Schema Definition Language

Dgraph uses a GraphQL-like schema definition syntax:

```graphql
type Person {
    name: string @index(exact, term) .
    age: int @index(int) .
    email: string @index(exact) @upsert .
    friends: [Person] .
    works_for: Company .
}

type Company {
    name: string @index(exact, term) .
    founded: dateTime .
    employees: [Person] .
    industry: string @index(term) .
}
```

## Core Components

### 1. Types

Define entity categories in your graph:

```graphql
type User {
    username: string
    email: string
    posts: [Post]
}

type Post {
    title: string
    content: string
    author: User
    tags: [Tag]
}

type Tag {
    name: string
    posts: [Post]
}
```

### 2. Predicates (Properties)

#### Scalar Properties
```graphql
name: string
age: int
salary: float
active: bool
created_at: dateTime
```

#### Relationship Properties
```graphql
friends: [Person]          # One-to-many
spouse: Person             # One-to-one
authored: [Book]           # Many-to-many
```

### 3. Indexes

Indexes enable efficient querying:

```graphql
# Text indexes
name: string @index(exact)      # Exact match
name: string @index(term)       # Full-text search
name: string @index(trigram)    # Fuzzy search

# Numeric indexes
age: int @index(int)
price: float @index(float)

# Date indexes
created: dateTime @index(year, month, day)

# Geographic indexes
location: geo @index(geo)
```

### 4. Directives

Special annotations for predicates:

```graphql
# Unique constraint
email: string @index(exact) @upsert

# Count index (for efficient counting)
posts: [Post] @count

# Reverse edge (bidirectional)
friends: [Person] @reverse

# List type
tags: [string]

# Password (hashed automatically)
password: password
```

## Best Practices

### 1. Use Meaningful Types
```graphql
# ✅ Good
type BlogPost {
    title: string
    author: User
}

# ❌ Avoid
type Node {
    data: string
    links: [Node]
}
```

### 2. Index Strategically
```graphql
# ✅ Index fields you'll query
email: string @index(exact) @upsert
name: string @index(term)
age: int @index(int)

# ❌ Don't index everything (performance cost)
description: string  # Large text, rarely searched
```

### 3. Design for Your Queries
```graphql
# If you need to find posts by author and date
type Post {
    title: string
    content: string
    author: User
    published_at: dateTime @index(year, month, day)
    status: string @index(exact)  # draft, published, archived
}
```

### 4. Use Reverse Relationships
```graphql
type User {
    posts: [Post] @reverse
}

type Post {
    author: User
}

# Enables bidirectional traversal:
# User → posts → Post
# Post → author → User (via ~author)
```

## Example Schemas

### E-commerce Schema
```graphql
type User {
    username: string @index(exact) @upsert
    email: string @index(exact) @upsert
    name: string @index(term)
    created_at: dateTime @index(year)
    orders: [Order] @reverse
}

type Product {
    name: string @index(term)
    description: string
    price: float @index(float)
    category: Category
    in_stock: int @index(int)
    reviews: [Review] @reverse @count
}

type Category {
    name: string @index(exact)
    products: [Product] @reverse
}

type Order {
    order_id: string @index(exact) @upsert
    user: User
    items: [OrderItem]
    total: float
    created_at: dateTime @index(year, month, day)
}

type OrderItem {
    product: Product
    quantity: int
    price: float
}

type Review {
    rating: int @index(int)
    comment: string
    user: User
    product: Product
    created_at: dateTime @index(year, month)
}
```

### Social Network Schema
```graphql
type User {
    username: string @index(exact) @upsert
    display_name: string @index(term)
    email: string @index(exact) @upsert
    bio: string
    joined_at: dateTime @index(year)
    
    # Relationships
    follows: [User] @reverse
    posts: [Post] @reverse @count
    liked_posts: [Post] @reverse
}

type Post {
    content: string
    image_url: string
    created_at: dateTime @index(year, month, day)
    
    # Relationships
    author: User
    likes: [User] @reverse @count
    comments: [Comment] @reverse @count
    hashtags: [Hashtag] @reverse
}

type Comment {
    content: string
    created_at: dateTime @index(year, month)
    
    # Relationships
    author: User
    post: Post
    parent_comment: Comment
    replies: [Comment] @reverse
}

type Hashtag {
    tag: string @index(exact, term) @upsert
    posts: [Post] @reverse @count
}
```

## Working with Schemas

### Apply Schema
```bash
curl -X POST localhost:8080/admin/schema --data-binary '@schema.graphql'
```

### Query Current Schema
```graphql
{
  schema {
    type
    predicate
    index
  }
}
```

### Drop Schema (Caution!)
```bash
curl -X POST localhost:8080/alter -d '{"drop_all": true}'
```

## Next Steps

Now that you understand schema design, let's apply a schema and start adding data!

→ Continue to [schema-examples.md](schema-examples.md)
→ Then go to [../03-mutations/](../03-mutations/)