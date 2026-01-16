# Dgraph Learning Project

Welcome to your Dgraph learning journey! This project contains tutorials, examples, and hands-on exercises to help you master Dgraph, a distributed graph database.

## Project Structure

```
📁 Knowledge Graph Learning/
├── 📄 README.md                 # This file
├── 📁 01-getting-started/       # Basic concepts and setup
├── 📁 02-schema-design/         # Schema definition and best practices
├── 📁 03-mutations/             # Data insertion and modification
├── 📁 04-queries/               # Query language and examples
├── 📁 05-advanced/              # Advanced features and patterns
├── 📁 06-projects/              # Complete example projects
├── 📁 scripts/                  # Helper scripts and utilities
└── 📁 docker/                   # Docker setup files
```

## Prerequisites

- Docker and Docker Compose
- Basic understanding of graphs and databases
- Familiarity with JSON
- Optional: Go, Python, or JavaScript knowledge for client examples

## Getting Started

1. **Setup Dgraph**: Follow the instructions in `01-getting-started/`
2. **Learn the Basics**: Work through the tutorials in order
3. **Practice**: Try the exercises in each section
4. **Build Projects**: Apply your knowledge with the example projects

## Learning Path

1. **Understanding Graph Databases** → `01-getting-started/concepts.md`
2. **Setting Up Dgraph** → `01-getting-started/setup.md`
3. **Schema Design** → `02-schema-design/`
4. **Data Operations** → `03-mutations/`
5. **Querying Data** → `04-queries/`
6. **Advanced Topics** → `05-advanced/`
7. **Real Projects** → `06-projects/`

## Quick Start Commands

```bash
# Start Dgraph cluster
cd docker && docker-compose up -d

# Check cluster health
curl localhost:8080/health

# Access Ratel (UI)
# Open http://localhost:8000
```

## Resources

- [Official Dgraph Documentation](https://dgraph.io/docs/)
- [DQL Reference](https://dgraph.io/docs/dql/)
- [GraphQL+ Documentation](https://dgraph.io/docs/graphql/)

Happy Learning! 🚀# DGraph-Tutorial
