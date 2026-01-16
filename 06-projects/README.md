# Real-World Dgraph Projects

Complete example projects demonstrating practical Dgraph applications.

## Project 1: Social Media Platform

A Twitter-like social media platform with users, posts, follows, and recommendations.

### Features
- User registration and profiles
- Post creation and engagement
- Follow/unfollow functionality  
- Real-time feed generation
- Friend recommendations
- Hashtag trending

### Schema
```graphql
type User {
    username: string @index(exact) @upsert
    email: string @index(exact) @upsert
    display_name: string @index(term)
    bio: string
    avatar_url: string
    verified: bool @index(bool)
    created_at: dateTime @index(year, month, day)
    
    # Relationships
    posts: [Post] @reverse @count
    follows: [User] @reverse @count
    liked_posts: [Post] @reverse
    bookmarked_posts: [Post] @reverse
}

type Post {
    content: string @index(term)
    image_urls: [string]
    created_at: dateTime @index(year, month, day)
    edited_at: dateTime
    
    # Relationships
    author: User
    likes: [User] @reverse @count
    bookmarks: [User] @reverse @count
    comments: [Comment] @reverse @count
    hashtags: [Hashtag] @reverse
    mentions: [User]
    reply_to: Post
}

type Comment {
    content: string
    created_at: dateTime @index(year, month, day)
    
    # Relationships
    author: User
    post: Post
    parent_comment: Comment
    replies: [Comment] @reverse
}

type Hashtag {
    tag: string @index(exact, term) @upsert
    posts: [Post] @reverse @count
    trending_score: float @index(float)
}
```

### Key Queries

#### User Feed Generation
```graphql
{
  user_feed(func: eq(username, "alice123")) {
    username
    
    # Posts from followed users
    follows {
      posts(orderdesc: created_at, first: 50) @filter(gt(created_at, "2024-01-20T00:00:00Z")) {
        content
        created_at
        like_count: count(likes)
        comment_count: count(comments)
        author {
          username
          display_name
          verified
        }
        hashtags {
          tag
        }
      }
    }
  }
}
```

#### Friend Recommendations
```graphql
{
  friend_suggestions(func: eq(username, "alice123")) {
    username
    
    # Friends of friends who aren't already followed
    follows {
      username
      follows @filter(NOT uid_in(follows, uid) AND NOT eq(username, "alice123")) {
        username
        display_name
        bio
        follower_count: count(~follows)
        mutual_friends: count(~follows @filter(uid_in(follows, uid)))
      }
    } (orderdesc: val(mutual_friends), first: 10)
  }
}
```

#### Trending Hashtags
```graphql
{
  trending_hashtags(func: type(Hashtag), orderdesc: trending_score, first: 10) {
    tag
    post_count: count(posts)
    recent_posts: count(posts @filter(gt(created_at, "2024-01-20T00:00:00Z")))
    trending_score
  }
}
```

### Implementation Scripts

See [social-media/](social-media/) folder for complete implementation.

---

## Project 2: E-commerce Recommendation Engine

A product catalog with intelligent recommendations based on user behavior.

### Features
- Product catalog with categories
- User browsing and purchase history
- Collaborative filtering recommendations
- Content-based recommendations
- Inventory management
- Reviews and ratings

### Schema
```graphql
type User {
    user_id: string @index(exact) @upsert
    email: string @index(exact) @upsert
    name: string @index(term)
    age: int @index(int)
    gender: string @index(exact)
    location: string @index(term)
    joined_at: dateTime @index(year, month)
    
    # Behavior
    viewed_products: [Product] @reverse
    purchased_products: [Product] @reverse
    cart_items: [CartItem] @reverse
    reviews: [Review] @reverse
    wishlist: [Product] @reverse
}

type Product {
    product_id: string @index(exact) @upsert
    name: string @index(term)
    description: string @index(term)
    price: float @index(float)
    cost: float
    stock_quantity: int @index(int)
    brand: string @index(exact)
    sku: string @index(exact) @upsert
    weight: float
    dimensions: string
    
    # Relationships
    category: Category
    subcategory: Category
    reviews: [Review] @reverse @count
    viewed_by: [User] @reverse @count
    purchased_by: [User] @reverse @count
    similar_products: [Product] @reverse
    
    # Computed fields
    avg_rating: float @index(float)
    review_count: int @index(int)
    popularity_score: float @index(float)
}

type Category {
    name: string @index(exact, term) @upsert
    description: string
    parent_category: Category
    subcategories: [Category] @reverse
    products: [Product] @reverse @count
}

type Review {
    rating: int @index(int)
    title: string
    content: string @index(term)
    helpful_votes: int @index(int)
    verified_purchase: bool @index(bool)
    created_at: dateTime @index(year, month, day)
    
    # Relationships
    user: User
    product: Product
}

type Order {
    order_id: string @index(exact) @upsert
    total_amount: float @index(float)
    status: string @index(exact)
    created_at: dateTime @index(year, month, day)
    shipped_at: dateTime
    delivered_at: dateTime
    
    # Relationships
    customer: User
    items: [OrderItem] @reverse
}

type OrderItem {
    quantity: int
    unit_price: float
    total_price: float
    
    # Relationships
    order: Order
    product: Product
}

type CartItem {
    quantity: int
    added_at: dateTime
    
    # Relationships
    user: User
    product: Product
}
```

### Recommendation Algorithms

#### Collaborative Filtering
```graphql
{
  # Users who bought similar products
  collaborative_recommendations(func: eq(user_id, "user123")) {
    user_id
    
    # Products this user purchased
    purchased_products {
      product_id
      
      # Other users who bought the same products
      purchased_by @filter(NOT eq(user_id, "user123")) {
        user_id
        
        # Products they bought that user123 hasn't
        purchased_products @filter(NOT uid_in(purchased_by, uid)) {
          product_id
          name
          price
          avg_rating
          recommendation_score: count(purchased_by @filter(uid_in(purchased_products, uid)))
        }
      }
    }
  } (orderdesc: val(recommendation_score), first: 20)
}
```

#### Content-Based Recommendations
```graphql
{
  content_based_recommendations(func: eq(user_id, "user123")) {
    user_id
    
    # User's purchase history to understand preferences
    purchased_products {
      product_id
      category {
        name
        
        # Other products in same category
        products @filter(NOT uid_in(purchased_by, uid)) {
          product_id
          name
          price
          avg_rating
          brand
        }
      }
      
      # Similar products
      similar_products @filter(NOT uid_in(purchased_by, uid)) {
        product_id
        name
        price
        avg_rating
      }
    }
  }
}
```

#### Trending Products
```graphql
{
  trending_products(func: type(Product), orderdesc: popularity_score, first: 50) {
    product_id
    name
    price
    avg_rating
    review_count
    view_count: count(viewed_by)
    purchase_count: count(purchased_by)
    recent_purchases: count(purchased_by @filter(gt(created_at, "2024-01-01")))
    popularity_score
  }
}
```

### Business Intelligence Queries

#### Sales Analytics
```graphql
{
  sales_analytics(func: type(Order)) @groupby(created_at) {
    date: created_at
    total_orders: count(uid)
    total_revenue: sum(total_amount)
    avg_order_value: avg(total_amount)
    
    # Top selling products
    items {
      product {
        name
        total_sold: sum(quantity)
        revenue: sum(total_price)
      }
    }
  }
}
```

### Implementation Scripts

See [e-commerce/](e-commerce/) folder for complete implementation.

---

## Project 3: Knowledge Graph

A Wikipedia-style knowledge graph with entities, relationships, and semantic search.

### Features
- Entities (Person, Organization, Location, Concept)
- Rich relationships between entities
- Full-text search capabilities
- Entity disambiguation
- Fact verification
- Knowledge inference

### Schema
```graphql
type Entity {
    name: string @index(term, exact, trigram)
    description: string @index(term)
    entity_type: string @index(exact)
    aliases: [string] @index(term)
    created_at: dateTime @index(year, month, day)
    updated_at: dateTime
    confidence_score: float @index(float)
    
    # Relationships
    related_to: [Entity] @reverse
    part_of: [Entity] @reverse
    categories: [Category] @reverse
    facts: [Fact] @reverse
    sources: [Source] @reverse
}

type Person {
    # Inherits from Entity
    birth_date: dateTime @index(year, month, day)
    death_date: dateTime @index(year, month, day)
    birth_place: Location
    nationality: string @index(exact)
    occupation: [string] @index(exact)
    
    # Relationships
    spouse: [Person] @reverse
    children: [Person] @reverse
    parents: [Person] @reverse
    works_for: [Organization] @reverse
    founded: [Organization] @reverse
    educated_at: [Organization] @reverse
    lived_in: [Location] @reverse
}

type Organization {
    # Inherits from Entity
    founded_date: dateTime @index(year, month, day)
    dissolved_date: dateTime @index(year, month, day)
    headquarters: Location
    industry: string @index(exact)
    org_type: string @index(exact)  # company, university, government, ngo
    
    # Relationships
    founder: [Person] @reverse
    employees: [Person] @reverse
    subsidiaries: [Organization] @reverse
    parent_company: Organization
    located_in: [Location] @reverse
}

type Location {
    # Inherits from Entity
    coordinates: geo @index(geo)
    country: string @index(exact)
    region: string @index(exact)
    population: int @index(int)
    area_km2: float @index(float)
    
    # Relationships
    part_of: Location
    contains: [Location] @reverse
    people_from: [Person] @reverse
    organizations: [Organization] @reverse
}

type Concept {
    # Inherits from Entity
    domain: string @index(exact)
    broader_concept: [Concept] @reverse
    narrower_concept: [Concept] @reverse
    related_concepts: [Concept] @reverse
}

type Fact {
    statement: string @index(term)
    confidence_score: float @index(float)
    verified: bool @index(bool)
    created_at: dateTime @index(year, month, day)
    
    # Relationships
    subject: Entity
    predicate: string @index(exact)
    object: Entity
    sources: [Source] @reverse
}

type Source {
    url: string @index(exact) @upsert
    title: string @index(term)
    author: string @index(term)
    publication_date: dateTime @index(year, month, day)
    reliability_score: float @index(float)
    source_type: string @index(exact)  # website, book, academic, news
    
    # Relationships
    entities: [Entity] @reverse
    facts: [Fact] @reverse
}

type Category {
    name: string @index(exact, term) @upsert
    description: string
    parent_category: Category
    subcategories: [Category] @reverse
    entities: [Entity] @reverse @count
}
```

### Knowledge Queries

#### Entity Discovery
```graphql
{
  find_entity(func: anyoftext(name, "Albert Einstein")) {
    name
    entity_type
    description
    
    # Direct relationships
    related_to {
      name
      entity_type
    }
    
    # As a person
    ... on Person {
      birth_date
      birth_place {
        name
      }
      occupation
      works_for {
        name
      }
    }
    
    # Facts about this entity
    facts {
      statement
      confidence_score
      sources {
        title
        url
        reliability_score
      }
    }
  }
}
```

#### Knowledge Path Discovery
```graphql
{
  # Find connection between two entities
  knowledge_path(func: anyoftext(name, "Albert Einstein")) {
    name
    
    # Multi-hop traversal to find Marie Curie
    related_to @recurse(depth: 4) @filter(anyoftext(name, "Marie Curie")) {
      name
      entity_type
    }
    
    # Shortest path query
    related_to @shortest(from: uid, to: anyoftext(name, "Marie Curie")) {
      name
      entity_type
    }
  }
}
```

#### Semantic Search
```graphql
{
  semantic_search(func: anyoftext(description, "quantum physics relativity")) {
    name
    entity_type
    description
    confidence_score
    
    # Related entities
    related_to(first: 10) {
      name
      entity_type
      relevance: count(related_to @filter(anyoftext(description, "quantum physics relativity")))
    } (orderdesc: val(relevance))
    
    # Supporting facts
    facts @filter(anyoftext(statement, "quantum physics relativity")) {
      statement
      confidence_score
    }
  }
}
```

### Implementation Scripts

See [knowledge-graph/](knowledge-graph/) folder for complete implementation.

---

## Project 4: IoT Device Management

Manage IoT devices, sensors, and telemetry data with real-time monitoring.

### Features
- Device registration and management
- Sensor data collection
- Real-time monitoring
- Anomaly detection
- Device grouping and hierarchies
- Maintenance scheduling

### Schema
```graphql
type Device {
    device_id: string @index(exact) @upsert
    name: string @index(term)
    device_type: string @index(exact)
    model: string @index(exact)
    manufacturer: string @index(exact)
    firmware_version: string @index(exact)
    ip_address: string @index(exact)
    mac_address: string @index(exact) @upsert
    status: string @index(exact)  # active, inactive, maintenance, error
    last_seen: dateTime @index(year, month, day, hour)
    created_at: dateTime @index(year, month, day)
    
    # Relationships
    location: Location
    group: DeviceGroup
    sensors: [Sensor] @reverse
    telemetry: [TelemetryData] @reverse @count
    alerts: [Alert] @reverse @count
    maintenance_records: [MaintenanceRecord] @reverse
}

type Sensor {
    sensor_id: string @index(exact) @upsert
    sensor_type: string @index(exact)
    unit: string @index(exact)
    min_value: float
    max_value: float
    precision: int
    calibration_date: dateTime @index(year, month, day)
    
    # Relationships
    device: Device
    readings: [SensorReading] @reverse @count
}

type SensorReading {
    value: float @index(float)
    timestamp: dateTime @index(year, month, day, hour)
    quality: string @index(exact)  # good, poor, error
    
    # Relationships
    sensor: Sensor
    device: Device
}

type TelemetryData {
    metric_name: string @index(exact)
    value: float @index(float)
    unit: string @index(exact)
    timestamp: dateTime @index(year, month, day, hour)
    
    # Relationships
    device: Device
}

type DeviceGroup {
    name: string @index(exact, term) @upsert
    description: string
    group_type: string @index(exact)  # floor, building, zone, type
    
    # Relationships
    parent_group: DeviceGroup
    child_groups: [DeviceGroup] @reverse
    devices: [Device] @reverse @count
    location: Location
}

type Location {
    name: string @index(term, exact)
    building: string @index(exact)
    floor: string @index(exact)
    room: string @index(exact)
    coordinates: geo @index(geo)
    
    # Relationships
    devices: [Device] @reverse @count
    device_groups: [DeviceGroup] @reverse
}

type Alert {
    alert_id: string @index(exact) @upsert
    severity: string @index(exact)  # low, medium, high, critical
    message: string @index(term)
    created_at: dateTime @index(year, month, day, hour)
    resolved_at: dateTime
    status: string @index(exact)  # open, acknowledged, resolved
    
    # Relationships
    device: Device
    triggered_by: Sensor
    assigned_to: User
}

type MaintenanceRecord {
    record_id: string @index(exact) @upsert
    maintenance_type: string @index(exact)  # preventive, corrective, emergency
    description: string @index(term)
    scheduled_date: dateTime @index(year, month, day)
    completed_date: dateTime @index(year, month, day)
    cost: float @index(float)
    
    # Relationships
    device: Device
    technician: User
}

type User {
    user_id: string @index(exact) @upsert
    name: string @index(term)
    email: string @index(exact) @upsert
    role: string @index(exact)
    department: string @index(exact)
    
    # Relationships
    assigned_alerts: [Alert] @reverse
    maintenance_records: [MaintenanceRecord] @reverse
}
```

### Monitoring Queries

#### Device Status Dashboard
```graphql
{
  device_dashboard(func: type(Device)) @groupby(status) {
    status
    device_count: count(uid)
    
    # Recent alerts by status
    devices {
      alerts @filter(eq(status, "open")) {
        severity
        count_by_severity: count(uid)
      }
    }
  }
}

# Active devices with recent data
{
  active_devices(func: eq(status, "active")) {
    device_id
    name
    location {
      name
      building
      floor
    }
    last_seen
    recent_readings: count(telemetry @filter(gt(timestamp, "2024-01-25T00:00:00Z")))
    
    # Latest sensor readings
    sensors {
      sensor_type
      unit
      readings(orderdesc: timestamp, first: 1) {
        value
        timestamp
        quality
      }
    }
  }
}
```

#### Anomaly Detection
```graphql
{
  anomaly_detection(func: type(SensorReading)) 
    @filter(gt(timestamp, "2024-01-25T00:00:00Z")) {
    
    # Group readings by sensor
    @groupby(sensor) {
      sensor_id: sensor.sensor_id
      sensor_type: sensor.sensor_type
      avg_value: avg(value)
      min_value: min(value)
      max_value: max(value)
      std_dev: math((max_value - min_value) / 6)  # Rough std dev
      
      # Anomalous readings (beyond 2 standard deviations)
      anomalous_readings: count(value @filter(
        or(
          gt(value, avg_value + 2 * std_dev),
          lt(value, avg_value - 2 * std_dev)
        )
      ))
    }
  }
}
```

#### Maintenance Scheduling
```graphql
{
  maintenance_schedule(func: type(Device)) {
    device_id
    name
    device_type
    
    # Last maintenance
    maintenance_records(orderdesc: completed_date, first: 1) {
      maintenance_type
      completed_date
      days_since: math((now() - completed_date) / 86400)
    }
    
    # Devices needing maintenance (>90 days since last)
    needs_maintenance: math(days_since > 90)
    
    # Upcoming scheduled maintenance
    maintenance_records @filter(and(has(scheduled_date), not(has(completed_date)))) {
      maintenance_type
      scheduled_date
      description
    }
  }
}
```

### Implementation Scripts

See [iot-management/](iot-management/) folder for complete implementation.

---

## Getting Started with Projects

### 1. Choose a Project

Pick the project that most closely matches your use case:
- **Social Media**: User interactions, recommendations, content
- **E-commerce**: Product catalogs, recommendations, analytics
- **Knowledge Graph**: Complex relationships, semantic search
- **IoT Management**: Time-series data, monitoring, device hierarchies

### 2. Setup Steps

```bash
# 1. Start Dgraph (from docker folder)
cd docker && docker-compose up -d

# 2. Navigate to project folder
cd ../06-projects/social-media

# 3. Apply schema
curl -X POST localhost:8080/admin/schema --data-binary '@schema.graphql'

# 4. Load sample data
curl -X POST localhost:8080/mutate --data-binary '@sample-data.json'

# 5. Try example queries
curl -X POST localhost:8080/query --data-binary '@queries/user-feed.graphql'
```

### 3. Project Structure

Each project includes:
- `schema.graphql` - Complete schema definition
- `sample-data.json` - Sample data for testing
- `queries/` - Example queries for common use cases
- `mutations/` - Example mutations for data operations
- `README.md` - Project-specific documentation
- `scripts/` - Helper scripts for data generation and management

### 4. Customization

Modify the schemas and queries to match your specific requirements:
- Add new entity types
- Extend existing types with additional fields
- Create custom indexes for your query patterns
- Implement additional business logic

### Next Steps

1. **Explore the projects** that interest you
2. **Modify and extend** them for your use cases  
3. **Build your own** projects using these as templates
4. **Scale and optimize** for production use

Each project folder contains detailed implementation guides and advanced examples!