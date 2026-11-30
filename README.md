# Monorepo Backend
## Go(Gin) + ORY Kratos + PostgreSQL + Goose + SQLc
- REST API in go using gin framework
- Authentication using ORY Kratos
- Database using PostgreSQL (Neon by default; optional Docker Postgres)
- Database migrations using Goose (manual)
- Database queries using SQLc

## Setup docker-compose

### Run with Neon (default)
1. set values in `.env` following `.env.template` (`DBSTRING` and `KRATOS_DSN` are Neon URLs)
2. run docker compose
```bash
docker compose up
```

### Run local Postgres backup profile
1. set values in `.env.local` following `.env.local.template`
2. run docker compose
```bash
docker compose --profile local --env-file .env.local up
```

## Deploy on Railway (production)

Databases stay on Neon. Railway runs only **game-backend** and **kratos**. Do not add Railway Postgres. Do not deploy nginx. Keep a separate Neon project or branch for production.

### Code layout
- [backend/Dockerfile](backend/Dockerfile) — production API image (`PORT`, healthcheck `/ping`)
- [backend/railway.toml](backend/railway.toml) — Dockerfile builder, `/ping`, 1 replica
- [kratos/Dockerfile](kratos/Dockerfile) — migrate then `serve` (no `--dev`)
- [kratos/kratos.railway.yml](kratos/kratos.railway.yml) — Railway-only Kratos config
- [kratos/railway.toml](kratos/railway.toml) — Dockerfile builder, 1 replica
- [railway.env.template](railway.env.template) — variable checklist

Local [kratos/kratos.yml](kratos/kratos.yml) and compose stay unchanged.

### Project layout on Railway
Production project **zestful-connection** (one environment only):

| Service | Role | Public URL (Railway default) | Target port |
| --- | --- | --- | --- |
| `game-backend` | Go API | https://game-backend-production-d250df18.up.railway.app | 8080 (`PORT`) |
| `kratos` | Ory Kratos | https://kratos-production-19786e21.up.railway.app | 4433 |

No Railway Postgres. Neon holds game + Kratos data.

### One-time Railway setup
1. `railway login` and link the project (`railway link`).
2. Services **kratos** and **game-backend** (already created). Public domains use target ports **4433** and **8080**.
3. Set variables from `railway.env.template`. API `KRATOS_URL` should be `http://${{kratos.RAILWAY_PRIVATE_DOMAIN}}:4433`. Prefer a Neon project/branch separate from local compose.
4. Generate distinct `SECRETS_COOKIE` and `SECRETS_CIPHER` (cipher must be exactly 32 characters).
5. For browser login cookies, attach custom domains and set `COOKIE_DOMAIN` / `PUBLIC_URL` / `WEB_ORIGIN` from `railway.env.template`. `*.up.railway.app` hosts cannot share a session cookie with each other or with the frontend. Pages, the API, and Kratos must all be subdomains of `steveucho.com`:
   - GitHub Pages (already set): `https://dumbmoney.steveucho.com` → `WEB_ORIGIN` on both services, no trailing slash
   - game-backend: `moneygamebackend.steveucho.com` (target port 8080)
   - kratos: `moneygamekratos.steveucho.com` (target port 4433) → `PUBLIC_URL`
   - `COOKIE_DOMAIN=steveucho.com`
   In DNS, CNAME `moneygamebackend` and `moneygamekratos` to the targets Railway shows for those custom domains. Leave `dumbmoney` pointed at GitHub Pages. Redeploy both services after changing variables so Kratos picks up `WEB_ORIGIN`.
6. Manual deploy from this machine (uploads the service directory as the build root):
```bash
railway up ./kratos --path-as-root --service kratos
railway up ./backend --path-as-root --service game-backend
```
   For GitHub autodeploys from the monorepo, set each service root directory to `kratos` / `backend` in the Railway UI (do not combine that with `--path-as-root` uploads).

### Before first API traffic
Run Goose from your laptop against the **production** Neon game URL (not Railway, not the image):
```bash
goose -dir backend/sql/migrations postgres "$DBSTRING" up
```

### Smoke checks
1. `GET https://game-backend-production-d250df18.up.railway.app/ping` → `{"message":"pong"}`
2. `GET https://kratos-production-19786e21.up.railway.app/health/alive` → `{"status":"ok"}`
3. After custom domains + frontend origin: Kratos login, then an authenticated API route with credentials included
4. Websocket to `wss://<api-host>/ws/lobby/:lobbyID`

### Frontend notes
Production clients must call the API with `credentials: 'include'` and use the Kratos public URL (not `/ory-kratos`). The GitHub Pages workflow reads `VITE_ORY_SDK_URL`, `VITE_API_URL`, and `VITE_WS_URL` from Actions repository variables (example values are in `railway.env.template`). Local compose clients keep nginx paths: `VITE_API_URL=http://127.0.0.1/api` and `VITE_WS_URL=ws://127.0.0.1/api`.