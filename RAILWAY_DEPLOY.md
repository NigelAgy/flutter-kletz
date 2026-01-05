# Deploying to Railway

This guide explains how to deploy the backend to [Railway](https://railway.app/).

## Prerequisites

- A Railway account.
- The Railway CLI (optional, but useful) or just use the web dashboard.
- This repository pushed to GitHub.

## Step-by-Step Deployment

1.  **Create a New Project on Railway**
    -   Go to your Railway dashboard.
    -   Click "New Project".
    -   Select "Deploy from GitHub repo".
    -   Select this repository.

2.  **Configure the Backend Service**
    -   Railway might detect the project structure. If it asks or if you need to configure it:
    -   **Root Directory**: Set this to `backend`.
    -   **Build Command**: The `Dockerfile` in the `backend` folder handles the build steps (`npm ci`, `prisma generate`, `npm run build`), so you likely don't need to override the build command if Railway uses the Dockerfile.
    -   **Wait!** By default, Railway might try to use Nixpacks. To force it to use the Dockerfile:
        -   Go to the service Settings.
        -   Under "Source", find "Docker file path" (or similar) or ensure it picks up `backend/Dockerfile`.
        -   Actually, the easiest way is to set the **Root Directory** to `backend`. Railway will see the `Dockerfile` there and use it.

3.  **Add a Database (PostgreSQL)**
    -   In the Railway project canvas, right-click and select "Database" -> "PostgreSQL".
    -   Wait for it to provision.

4.  **Set Environment Variables**
    -   Go to the **PostgreSQL** service -> "Connect" tab. Copy the `DATABASE_URL`.
    -   Go to your **Backend** service -> "Variables" tab.
    -   Add the variables defined in `backend/env.template`:
        -   `DATABASE_URL`: Paste the URL from the Postgres service.
        -   `JWT_ACCESS_SECRET`: Generate a random string.
        -   `JWT_REFRESH_SECRET`: Generate a random string.
        -   `ACCESS_TOKEN_EXPIRES_IN`: e.g., `15m`
        -   `REFRESH_TOKEN_EXPIRES_IN`: e.g., `30d`
        -   `NODE_ENV`: `production`
        -   `EMAIL_USER`: Your email for sending notifications (optional if not used).
        -   `EMAIL_PASS`: Your email password (optional).
        -   `SMTP_SECURE_PORT`: `465`
        -   `PORT`: `4500` (Railway provides a `$PORT` variable automatically, and the `Dockerfile` exposes 4500, but Express needs to listen on the right port. Ensure `backend/src/config/env.ts` reads `process.env.PORT`. Currently it defaults to 4500 if not set. It's safer to let Railway control the port or map 4500. Railway typically exposes the port specified in `EXPOSE` or listened to by the app.)

5.  **Deploy**
    -   Railway usually deploys automatically on push. If not, click "Deploy".

6.  **Database Migrations & Extensions**
    -   The application requires the `postgis` extension.
    -   The first Prisma migration (`20251207235124_init`) includes `CREATE EXTENSION IF NOT EXISTS postgis;`.
    -   When the app starts, you might need to run migrations.
    -   **Recommended**: Add a "Deploy Start Command" or run it manually.
    -   In the Service Settings -> "Deploy" -> "Start Command", you can try: `npx prisma migrate deploy && npm start`.
    -   Alternatively, run migrations locally pointing to the remote DB, or use the Railway CLI: `railway run npx prisma migrate deploy`.

## Syncing Local Database to Railway

If you want to copy your **local database** (data and schema) to the new **Railway database**, use the provided script.

1.  Ensure you have `pg_dump` and `psql` installed locally.
2.  Ensure your `backend/.env` file has the correct local `DATABASE_URL`.
3.  Run the script from the project root:

    ```bash
    ./backend/scripts/sync-db.sh
    ```

4.  Follow the prompts. You will need to paste the Railway Database Connection URL (found in Railway Dashboard -> PostgreSQL -> Connect).

**Note:** This script will **overwrite** the remote database. Use it immediately after creating the Railway project to seed it with your local data.

## Important Notes

-   **File Persistence**: The filesystem on Railway is ephemeral. Files uploaded to `public/uploads` **will be lost** when the app restarts or redeploys.
    -   For persistent storage, consider using Railway's **Volumes** feature. Mount a volume to `/app/public/uploads`.
    -   Or switch to an object storage provider (like AWS S3) which seems to be partially supported in the code (`ConnectionPhoto` table has `s3_object_key`).

-   **PostGIS**: Ensure the PostgreSQL user has permissions to create extensions. On Railway, the default user usually does.

## Optional: Frontend Deployment (Web)

If you wish to deploy the Flutter web app:
1.  Add a new service in Railway connected to this repo.
2.  Set Root Directory to `frontend`.
3.  You will need a Dockerfile in `frontend/` that builds the Flutter web app and serves it (e.g. using Nginx).
