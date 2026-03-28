# Staxa Demo: Sinatra + PostgreSQL — Contact Manager

A fullstack contact manager application built with **Sinatra 4** and **PostgreSQL 16**. This is a demo/starter template for the [Staxa PaaS platform](https://staxa.dev).

## Tech Stack

- **Framework**: Sinatra 4.x (Ruby 3.3)
- **Database**: PostgreSQL 16 via Sequel ORM
- **Server**: Puma
- **Templates**: ERB
- **Port**: 4567

## Local Development

### Prerequisites

- Ruby 3.3+
- PostgreSQL 16
- Bundler

### Setup

```bash
bundle install

# Create the database
createdb sinatra_postgres

# Run migrations and seed
DATABASE_URL="postgresql://localhost:5432/sinatra_postgres" bundle exec rake db:migrate
DATABASE_URL="postgresql://localhost:5432/sinatra_postgres" bundle exec ruby seed.rb

# Start the server
DATABASE_URL="postgresql://localhost:5432/sinatra_postgres" bundle exec puma -b tcp://0.0.0.0:4567
```

Visit [http://localhost:4567](http://localhost:4567).

## Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `DATABASE_URL` | Yes | — | PostgreSQL connection string |
| `PORT` | No | 4567 | Server port |

## Docker

```bash
docker build -t staxa-demo-sinatra-postgres .
docker run -e DATABASE_URL="postgresql://postgres:postgres@host.docker.internal:5432/sinatra_postgres" -p 4567:4567 staxa-demo-sinatra-postgres
```

## Health Check

```
GET /healthz → 200 {"status": "ok"}
```

Returns 503 if the database is unreachable.

## Deployment

This app is designed for deployment on [Staxa](https://staxa.dev). Push to GitHub and deploy using the Sinatra template — Staxa injects `DATABASE_URL` at runtime and handles routing to port 4567.
