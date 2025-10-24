# Backend

This folder contains the Node.js + TypeScript backend for the Creative Code project.

## Requirements

- **Node.js** (v22.20.0 LTS recommended)
- **npm** (comes with Node)
- **PostgreSQL** (v16 recommended)
- **PostGIS** extension

You can check your versions:

```
node -v
npm -v
```

## Local Database setup

Once PostgreSQL and PostGIS are installed switch to the PostgreSQL user:

```
sudo -u postgres psql
```

Create a database:

```
CREATE DATABASE creative_code;
```

Create a database user:

```
CREATE USER app_user WITH PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE creative_code TO app_user;
```

Connect to the database and enable PostGIS:

```
\c creative_code

CREATE EXTENSION postgis;
```

Run the migration and seed files in order:

```
sudo -u postgres psql -d creative_code -f backend/migrations/001_init.sql
-- Do this also for the remainder of the rest of the files.
```

Make app_user able to read, insert, update and delete:

```
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO app_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO app_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO app_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO app_user;
```

## Run the app

Clone the repo and cd into backend (if not already done)

```
git clone git@gitlab.fdmci.hva.nl:studio/social-impact-apps/onderwijs/projects/2025-2026-semester-1/lectoraat-marco/creative_code.git
cd creative_code/backend
```

Then install dependencies and run the app

```
npm install
npm run dev
```
