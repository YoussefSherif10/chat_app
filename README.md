# Chat API — Run locally with Docker Compose

This project includes a ready-to-use Docker setup for local development. The stack runs the Rails API, a Sidekiq worker, MySQL, Redis, and Elasticsearch.

## Prerequisites
- Docker Desktop (Mac/Windows) or Docker Engine + Docker Compose v2 (Linux)
- At least 2 GB RAM available to Docker (Elasticsearch needs memory). If ES fails to start, try increasing Docker's memory or closing heavy apps.

## Quick start
1) Build the images (first time or after Gemfile changes):
```bash
docker compose build
```

2) Start the full stack in the background:
```bash
docker compose up -d
```
This will start the following services:
- `app` (Rails API at http://localhost:3000)
- `worker` (Sidekiq background jobs)
- `mysql` (MySQL 8, port 3306)
- `redis` (Redis 7, port 6379)
- `elasticsearch` (ES 8, port 9200)

The Rails container automatically runs `rails db:prepare` on boot, so your database will be created and migrated.

3) Check everything is healthy:
```bash
docker compose ps
# and/or
curl -f http://localhost:3000/up
```
You should receive a 200 OK response from `/up` when the app is ready.

## Verify the API with a quick workflow
Below are example cURL commands that hit the main endpoints. Replace values as needed.

1) Create an application (returns its token):
```bash
curl -X POST http://localhost:3000/applications \
  -H 'Content-Type: application/json' \
  -d '{"application": {"name": "Demo"}}'
```
Response example:
```json
{"token":"YOUR_APP_TOKEN","name":"Demo","chats_count":0}
```
Copy the value of `token` for the next steps.

2) Create a chat under that application (asynchronous creation, returns the chat number):
```bash
curl -X POST http://localhost:3000/applications/YOUR_APP_TOKEN/chats
```
Response example:
```json
{"number":1}
```

3) Create a message in that chat (asynchronous persistence, returns the message number):
```bash
curl -X POST \
  http://localhost:3000/applications/YOUR_APP_TOKEN/chats/1/messages \
  -H 'Content-Type: application/json' \
  -d '{"body":"Hello world"}'
```
Response example:
```json
{"number":1}
```
The `worker` service processes persistence and indexing jobs in the background.

4) List messages:
```bash
curl http://localhost:3000/applications/YOUR_APP_TOKEN/chats/1/messages
```

5) Search messages (Elasticsearch):
```bash
curl "http://localhost:3000/applications/YOUR_APP_TOKEN/chats/1/messages/search?query=hello"
```

## Useful commands
- Follow logs (all services):
```bash
docker compose logs -f
```
- Follow only API logs:
```bash
docker compose logs -f app
```
- Rails console:
```bash
docker compose exec app bin/rails console
```
- Run the test suite (RSpec):
```bash
docker compose run --rm -e RAILS_ENV=test app bundle exec rspec
```
- Stop the stack (keep data volumes):
```bash
docker compose down
```
- Stop the stack and REMOVE MySQL/Redis/ES data (destructive):
```bash
docker compose down -v
```

## Configuration notes
- Ports
  - API: host `3000` → container `80` (Thruster serves Rails inside the container)
  - MySQL: `3306`, Redis: `6379`, Elasticsearch: `9200`
- Environment variables are set in `docker-compose.yml` for local dev:
  - `DB_HOST=mysql`
  - `REDIS_URL=redis://redis:6379/0`
  - `ELASTICSEARCH_URL=http://elasticsearch:9200`
- Database is auto-prepared on boot by `bin/docker-entrypoint`.

## Troubleshooting
- Elasticsearch won’t turn healthy
  - Give Docker more memory (try 2–4 GB) or close other heavy processes.
  - Check ES logs: `docker compose logs -f elasticsearch`.
- Port already in use
  - Something else is using `3000`, `3306`, `6379`, or `9200`. Stop that process or adjust the ports in `docker-compose.yml`.
- Jobs are not processing
  - Ensure the `worker` service is running: `docker compose ps` and `docker compose logs -f worker`.
- Database errors on first boot
  - The app runs `rails db:prepare` automatically. If it failed, retry with `docker compose exec app bin/rails db:prepare`.

## Service overview (from docker-compose.yml)
- `app`: Rails API, hot-reloading your code via a bind mount (`.:/rails`)
- `worker`: Sidekiq for background jobs
- `mysql`: MySQL 8 data persisted in the `mysql-data` volume
- `redis`: Redis data persisted in the `redis-data` volume
- `elasticsearch`: Single-node ES 8, data persisted in the `es-data` volume
