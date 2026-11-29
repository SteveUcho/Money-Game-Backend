# Monorepo Backend
## Go(Gin) + ORY Kratos + PostgreSQL + Goose + SQLc
- REST API in go using gin framework
- Authentication using ORY Kratos
- Database using PostgreSQL
- Database migrations using Goose
- Database queries using SQLc

## Setup docker-compose

### Run dev
1. set values in .env file following template .env.template
2. run docker compose
```bash
docker compose up
```

### Run local profile
1. set values in .env.local file following template .env.local.template
2. run docker compose
```bash
docker compose --profile local --env-file .env.local up
```
