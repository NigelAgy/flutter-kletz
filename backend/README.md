# Backend

This folder contains the Node.js + TypeScript backend for the Creative Code project.

## Requirements

- **Node.js**
- **npm**
- **PostgreSQL**
- **PostGIS** extension
- **Docker**

You can check your versions:

```
node -v
npm -v
psql --version
docker --version
```

## Local Database setup

Once PostgreSQL and PostGIS are installed, switch to the PostgreSQL user:

```bash
sudo -u postgres psql
```

### 1. Create the database

```sql
CREATE DATABASE creative_code;
```

### 2. Create the database user

```sql
CREATE USER app_user WITH PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE creative_code TO app_user;
```

### 3. Enable PostGIS and required extensions

```sql
\c creative_code
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
```

### 4. Run the baseline migration

Run the baseline SQL file `009_v3.sql` to create all tables, types, indexes, and constraints. This file initializes the database from scratch:

```bash
sudo -u postgres psql -d creative_code -f backend/migrations/009_v3.sql
```

> **Note:** This will drop and recreate all objects in the `public` schema, so only run on a fresh database.

### 5. Grant privileges to `app_user`

```sql
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO app_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO app_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO app_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO app_user;
```

### 6. Starting fresh in the future

- For new teammates, just create the database and run `009_v3.sql`.
- No need to run earlier migrations.

## Local MinIO setup (object storage)

MinIO is an S3-compatible object storage service used in this project to store files. Running it locally via docker is
recommended.

First create a **data folder** to persist MinIO data outside the container

Linux/macOS:
p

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

Install dependencies and run the app

```
npm install
npm run dev
```
