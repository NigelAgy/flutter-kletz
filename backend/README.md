# Backend

This folder contains the Node.js + TypeScript backend for the Creative Code project.

## Requirements

- **Node.js** (v22.20.0 LTS recommended)
- **npm** (comes with Node)
- **PostgreSQL** (v16 recommended)
- **PostGIS** extension
- **Docker** (for running MinIO locally)

You can check your versions:

```
node -v
npm -v
psql --version
docker --version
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

## Local MinIO setup (object storage)

MinIO is an S3-compatible object storage service used in this project to store files. Running it locally via docker is
recommended.

First create a **data folder** to persist MinIO data outside the container
Linux/macOS:

```
mkdir ~/minio-data
```

Windows (Powershell):

```
mkdir C:\minio-data
```

Run the MinIO container with the following:

```
docker run -p 9000:9000 -p 9001:9001 --name minio \
  -e MINIO_ROOT_USER=minioadmin \
  -e MINIO_ROOT_PASSWORD=minioadmin \
  -v ~/minio-data:/data \
  -d minio/minio server /data --console-address ":9001"
```

**Windows note:** replace ~/minio-data with your Windows path, e.g., C:\minio-data.

You can now access MinIO on http://127.0.0.1:9001 with your login credentials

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
