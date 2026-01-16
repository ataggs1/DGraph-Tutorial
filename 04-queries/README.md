# Querying Data in Dgraph

Master the art of querying graph data using Dgraph's powerful query language (DQL).

## Query Fundamentals

### Basic Syntax

```graphql
{
  queryName(func: functionName(predicate, value)) {
    # Fields to retrieve
    uid
    name
    age
    
    # Nested relationships
    friends {
      uid
      name
    }
  }
}
```

### Root Functions

Functions that can start a query:

```graphql
# Exact match
func: eq(name, "Alice")

# Check if predicate exists
func: has(dgraph.type)

# Numeric comparisons
func: gt(age, 18)
func: lt(price, 100)
func: between(age, 18, 65)

# Text search
func: anyoftext(description, "graph database")
func: alloftext(title, "learning dgraph")

# Regular expressions
func: regexp(email, /.*@gmail\.com$/)

# Get by UID
func: uid(0x1, 0x2, 0x3)
```

## Basic Query Examples

### 1. Find All Users

```graphql
{
  all_users(func: type(User)) {
    uid
    username
    display_name
    email
  }
}
```

### 2. Find User by Email

```graphql
{
  user(func: eq(email, "alice@example.com")) {
    uid
    username
    display_name
    joined_at
  }
}
```

### 3. Find Users by Age Range

```graphql
{
  adults(func: between(age, 18, 65)) {
    uid
    name
    age
  }
}
```

### 4. Text Search

```graphql
{
  search_posts(func: anyoftext(content, "dgraph graph database")) {
    uid
    content
    created_at
    author {
      username
    }
  }
}
```

## Traversing Relationships

### Following Edges

```graphql
{
  user(func: eq(username, "alice123")) {
    username
    display_name
    
    # Direct relationships
    follows {
      username
      display_name
    }
    
    # Posts by this user
    posts {
      content
      created_at
      
      # Nested: likes on each post
      likes {
        username
      }
    }
  }
}
```

### Reverse Traversals

Use `~` to traverse edges in reverse:

```graphql
{
  popular_users(func: type(User)) {
    username
    
    # Users who follow this user (reverse of 'follows')
    ~follows {
      username
    }
    
    # Count followers
    follower_count: count(~follows)
  }
}
```

## Filtering and Sorting

### Filter Results

```graphql
{
  recent_posts(func: type(Post)) @filter(gt(created_at, "2024-01-01")) {
    content
    created_at
    author {
      username
    }
  }
}
```

### Complex Filters

```graphql
{
  active_users(func: type(User)) 
    @filter(
      gt(age, 18) 
      AND has(posts) 
      AND NOT eq(status, "banned")
    ) {
    username
    age
    post_count: count(posts)
  }
}
```

### Sorting Results

```graphql
{
  top_movies(func: type(Movie), orderasc: title) {
    title
    rating
    release_date
  }
}

# Or descending order
{
  top_rated(func: type(Movie), orderdesc: rating) {
    title
    rating
  }
}
```

### Pagination

```graphql
{
  movies_page(func: type(Movie), orderasc: title, first: 10, offset: 20) {
    title
    rating
  }
}
```

## Advanced Queries

### 1. Multiple Root Queries

```graphql
{
  users(func: type(User)) {
    username
  }
  
  posts(func: type(Post)) {
    content
    created_at
  }
  
  stats(func: type(User)) {
    user_count: count(uid)
  }
}
```

### 2. Variables and Aggregation

```graphql
{
  user_stats(func: type(User)) {
    username
    post_count: count(posts)
    avg_post_likes: avg(posts.likes)
    
    posts @filter(gt(created_at, "2024-01-01")) {
      content
      like_count: count(likes)
    }
  }
}
```

### 3. Query with Variables

```graphql
query getUser($email: string) {
  user(func: eq(email, $email)) {
    username
    display_name
    posts {
      content
      created_at
    }
  }
}
```

### 4. Shortest Path Queries

```graphql
{
  shortest_path(func: eq(username, "alice")) {
    username
    
    # Find path to another user
    ~follows @shortest(from: eq(username, "bob"), to: uid) {
      username
    }
  }
}
```

## Practical Examples

### E-commerce Queries

```graphql
# Find products in a price range
{
  affordable_products(func: between(price, 10, 100)) {
    name
    price
    category {
      name
    }
    reviews {
      rating
      comment
      user {
        username
      }
    }
    avg_rating: avg(reviews.rating)
  }
}

# Find user's order history
{
  user_orders(func: eq(email, "customer@example.com")) {
    username
    orders {
      order_id
      total
      created_at
      items {
        quantity
        price
        product {
          name
        }
      }
    }
    total_spent: sum(orders.total)
  }
}
```

### Social Media Queries

```graphql
# Find trending posts
{
  trending_posts(func: type(Post), orderdesc: val(like_count)) {
    content
    created_at
    like_count: count(likes)
    comment_count: count(comments)
    author {
      username
      display_name
    }
    hashtags {
      tag
    }
  }
}

# Friend recommendations
{
  user(func: eq(username, "alice123")) {
    username
    
    # Friends of friends who aren't already friends
    follows {
      follows @filter(NOT uid_in(follows, uid)) {
        username
        display_name
        mutual_friends: count(~follows @filter(uid_in(follows, "0x1")))
      }
    }
  }
}
```

### Movie Database Queries

```graphql
# Find movies by actor and genre
{
  action_movies_with_dicaprio(func: type(Movie)) 
    @filter(
      uid_in(actors, eq(name, "Leonardo DiCaprio"))
      AND uid_in(genres, eq(name, "Action"))
    ) {
    title
    release_date
    rating
    directors {
      name
    }
  }
}

# Actor collaboration network
{
  actor_collaborations(func: eq(name, "Leonardo DiCaprio")) {
    name
    acted_in_movies {
      title
      actors @filter(NOT eq(name, "Leonardo DiCaprio")) {
        name
        collaboration_count: count(acted_in_movies @filter(uid_in(actors, uid)))
      }
    }
  }
}
```

## Aggregation Functions

```graphql
{
  statistics(func: type(User)) {
    total_users: count(uid)
    avg_age: avg(age)
    min_age: min(age)
    max_age: max(age)
    total_posts: sum(val(post_count))
  }
  
  post_stats as var(func: type(User)) {
    post_count: count(posts)
  }
}
```

## Performance Optimization

### 1. Use Indexes Effectively

```graphql
# Good - uses index
{
  user(func: eq(email, "alice@example.com")) {
    username
  }
}

# Bad - no index on description
{
  posts(func: eq(description, "long text")) {
    content
  }
}
```

### 2. Limit Deep Traversals

```graphql
# Good - limited depth
{
  user(func: eq(username, "alice")) {
    friends (first: 10) {
      username
      posts (first: 5) {
        content
      }
    }
  }
}
```

### 3. Use Filters Wisely

```graphql
# Good - filter early
{
  recent_posts(func: gt(created_at, "2024-01-01")) 
    @filter(type(Post)) {
    content
  }
}

# Better - use type in func
{
  recent_posts(func: type(Post)) 
    @filter(gt(created_at, "2024-01-01")) {
    content
  }
}
```

## Query Execution

### Using cURL

```bash
curl -X POST localhost:8080/query \
  -H "Content-Type: application/graphql+-" \
  -d '{
    users(func: type(User)) {
      username
      email
    }
  }'
```

### Using Ratel UI

1. Open http://localhost:8000
2. Go to "Query" tab
3. Write your query
4. Click "Run"

### Query with Variables

```bash
curl -X POST localhost:8080/query \
  -H "Content-Type: application/json" \
  -d '{
    "query": "query getUser($email: string) { user(func: eq(email, $email)) { username } }",
    "variables": {"$email": "alice@example.com"}
  }'
```

## Debugging Queries

### Explain Query Plan

Add `@explain` to see execution plan:

```graphql
{
  users(func: eq(email, "alice@example.com")) @explain {
    username
  }
}
```

### Profile Performance

Add `@profile` to see performance metrics:

```graphql
{
  users(func: type(User)) @profile {
    username
    posts {
      content
    }
  }
}
```

## Next Steps

Now that you've mastered querying, let's explore advanced Dgraph features!

→ Continue to [query-examples.md](query-examples.md) for more examples
→ Then go to [../05-advanced/](../05-advanced/) for advanced topics