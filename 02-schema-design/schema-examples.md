# Practical Schema Examples

This file contains complete, ready-to-use schema examples for common use cases.

## Example 1: Personal Knowledge Base

Perfect for organizing notes, documents, and research.

```graphql
type Note {
    title: string @index(term, exact)
    content: string @index(term)
    created_at: dateTime @index(year, month, day)
    updated_at: dateTime
    
    # Relationships
    author: Person
    tags: [Tag] @reverse
    related_notes: [Note] @reverse
    references: [Source] @reverse
}

type Tag {
    name: string @index(exact, term) @upsert
    color: string
    notes: [Note] @reverse @count
}

type Person {
    name: string @index(term, exact)
    email: string @index(exact) @upsert
    notes: [Note] @reverse
}

type Source {
    url: string @index(exact) @upsert
    title: string @index(term)
    type: string @index(exact)  # website, book, paper
    accessed_date: dateTime
    notes: [Note] @reverse
}
```

## Example 2: Movie Database

Great for entertainment data and recommendation systems.

```graphql
type Movie {
    title: string @index(term, exact)
    release_date: dateTime @index(year)
    duration: int @index(int)  # minutes
    rating: float @index(float)
    plot: string @index(term)
    poster_url: string
    
    # Relationships
    directors: [Person] @reverse
    actors: [Person] @reverse
    genres: [Genre] @reverse
    studio: Studio
    reviews: [Review] @reverse @count
}

type Person {
    name: string @index(term, exact)
    birth_date: dateTime @index(year)
    biography: string
    photo_url: string
    
    # Relationships  
    directed_movies: [Movie] @reverse
    acted_in_movies: [Movie] @reverse
}

type Genre {
    name: string @index(exact) @upsert
    movies: [Movie] @reverse @count
}

type Studio {
    name: string @index(exact, term)
    founded: dateTime @index(year)
    headquarters: string
    movies: [Movie] @reverse
}

type Review {
    rating: int @index(int)
    comment: string @index(term)
    created_at: dateTime @index(year, month)
    
    # Relationships
    reviewer: User
    movie: Movie
}

type User {
    username: string @index(exact) @upsert
    email: string @index(exact) @upsert
    joined_at: dateTime @index(year)
    reviews: [Review] @reverse
    favorite_genres: [Genre]
}
```

## Example 3: Software Project Management

Perfect for tracking development projects, tasks, and team collaboration.

```graphql
type Project {
    name: string @index(term, exact)
    description: string @index(term)
    created_at: dateTime @index(year, month)
    status: string @index(exact)  # active, completed, archived
    due_date: dateTime @index(year, month, day)
    
    # Relationships
    owner: Developer
    team: [Developer] @reverse
    tasks: [Task] @reverse @count
    repositories: [Repository] @reverse
}

type Developer {
    username: string @index(exact) @upsert
    name: string @index(term)
    email: string @index(exact) @upsert
    role: string @index(exact)  # frontend, backend, fullstack, devops
    hire_date: dateTime @index(year)
    
    # Relationships
    projects: [Project] @reverse
    assigned_tasks: [Task] @reverse
    commits: [Commit] @reverse @count
}

type Task {
    title: string @index(term, exact)
    description: string @index(term)
    priority: string @index(exact)  # low, medium, high, critical
    status: string @index(exact)    # todo, in_progress, review, done
    created_at: dateTime @index(year, month, day)
    due_date: dateTime @index(year, month, day)
    estimated_hours: int @index(int)
    
    # Relationships
    project: Project
    assignee: Developer
    reporter: Developer
    dependencies: [Task] @reverse
    subtasks: [Task] @reverse
}

type Repository {
    name: string @index(exact, term)
    url: string @index(exact) @upsert
    language: string @index(exact)
    created_at: dateTime @index(year)
    
    # Relationships
    project: Project
    commits: [Commit] @reverse @count
    contributors: [Developer] @reverse
}

type Commit {
    hash: string @index(exact) @upsert
    message: string @index(term)
    timestamp: dateTime @index(year, month, day)
    additions: int @index(int)
    deletions: int @index(int)
    
    # Relationships
    author: Developer
    repository: Repository
}
```

## Example 4: University Course System

Educational institution management with students, courses, and enrollment.

```graphql
type Student {
    student_id: string @index(exact) @upsert
    name: string @index(term, exact)
    email: string @index(exact) @upsert
    enrollment_date: dateTime @index(year)
    major: string @index(exact)
    gpa: float @index(float)
    
    # Relationships
    enrollments: [Enrollment] @reverse
    advisor: Professor
}

type Professor {
    employee_id: string @index(exact) @upsert
    name: string @index(term, exact)
    email: string @index(exact) @upsert
    department: string @index(exact)
    hire_date: dateTime @index(year)
    
    # Relationships
    teaches: [Course] @reverse
    advisees: [Student] @reverse
}

type Course {
    course_code: string @index(exact) @upsert
    title: string @index(term, exact)
    description: string @index(term)
    credits: int @index(int)
    max_enrollment: int @index(int)
    
    # Relationships
    instructor: Professor
    enrollments: [Enrollment] @reverse @count
    prerequisites: [Course] @reverse
}

type Enrollment {
    enrolled_at: dateTime @index(year, month)
    grade: string @index(exact)  # A, B, C, D, F, W, I
    status: string @index(exact) # enrolled, completed, dropped
    
    # Relationships
    student: Student
    course: Course
}
```

## Ready-to-Use Schema Files

I've created individual `.graphql` files for each schema example in the `schemas/` folder:

- [`personal-knowledge-base.graphql`](schemas/personal-knowledge-base.graphql)
- [`movie-database.graphql`](schemas/movie-database.graphql) 
- [`project-management.graphql`](schemas/project-management.graphql)
- [`university-course-system.graphql`](schemas/university-course-system.graphql)

### Apply Schema via cURL
```bash
# Apply the movie schema
curl -X POST localhost:8080/admin/schema \
  --data-binary '@schemas/movie-database.graphql' \
  -H "Content-Type: text/plain"
```

### Apply Schema via Management Script
```bash
# Using the provided management script (easier)
cd ../../scripts
dgraph-manager.bat schema "../02-schema-design/schemas/movie-database.graphql"
```

### Apply Schema via Ratel UI
1. Open http://localhost:8000
2. Go to the "Schema" tab
3. Copy the contents of one of the schema files
4. Paste the schema in the UI
5. Click "Apply"

### Verify Schema Applied
```graphql
query {
  schema {
    type {
      name
      fields {
        name
        type
      }
    }
  }
}
```

## Schema Evolution

### Adding New Fields
```graphql
# Add a new field to existing type
type Movie {
    # ... existing fields ...
    box_office: int @index(int)  # New field
}
```

### Adding New Types
```graphql
# Add completely new type
type Award {
    name: string @index(exact, term)
    year: int @index(int)
    category: string @index(exact)
    winner: Movie
}
```

### Best Practices for Changes
1. **Additive changes** are safe (new types, new fields)
2. **Test on sample data** before production
3. **Backup data** before major schema changes
4. **Use migrations** for complex changes

## Next Steps

Choose one of these schemas and:

1. **Apply it** to your Dgraph instance
2. **Add sample data** using mutations
3. **Practice queries** to explore the data

→ Continue to [../03-mutations/](../03-mutations/) to learn about adding data