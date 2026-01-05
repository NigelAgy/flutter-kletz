#!/bin/bash

# Navigate to backend directory if running from root
if [[ "$PWD" != */backend ]]; then
  if [ -d "backend" ]; then
    cd backend
  fi
fi

# Check for .env file
if [ -f .env ]; then
  # Export variables from .env, ignoring comments
  export $(grep -v '^#' .env | xargs)
else
  echo "⚠️  No .env file found in backend directory."
  echo "Please ensure you have a local .env file with DATABASE_URL set."
  exit 1
fi

LOCAL_DB_URL=$DATABASE_URL

if [ -z "$LOCAL_DB_URL" ]; then
  echo "❌ Error: DATABASE_URL not found in .env"
  exit 1
fi

echo "✅ Found Local DB configuration"
echo "-----------------------------------"
echo "Local Database: $LOCAL_DB_URL"
echo "-----------------------------------"
echo ""
echo "Please enter your Railway Database URL (Connection URL)."
echo "You can find this in Railway: Click on PostgreSQL -> Connect -> Copy URL"
echo -n "Remote URL: "
read -r REMOTE_DB_URL

if [ -z "$REMOTE_DB_URL" ]; then
  echo "❌ Error: Remote URL is required"
  exit 1
fi

echo ""
echo "⚠️  WARNING: This will OVERWRITE the database at:"
echo "$REMOTE_DB_URL"
echo ""
echo "Are you sure you want to proceed? (y/n)"
read -r CONFIRM

if [[ "$CONFIRM" != "y" ]]; then
  echo "Operation cancelled."
  exit 0
fi

echo ""
echo "🚀 Starting sync..."
echo "1. Dumping local database..."
echo "2. Restoring to remote database..."

# pg_dump flags:
# --no-owner --no-acl: Skips ownership/privilege commands (avoids permission errors on managed DBs)
# --clean --if-exists: Drops objects before creating them (ensures exact match)
# --exclude-table-data=spatial_ref_sys: PostGIS often manages this, syncing it can cause issues
pg_dump "$LOCAL_DB_URL" \
  --no-owner \
  --no-acl \
  --clean \
  --if-exists \
  --exclude-table-data=spatial_ref_sys \
  | psql "$REMOTE_DB_URL"

if [ $? -eq 0 ]; then
  echo ""
  echo "✅ Database sync completed successfully!"
else
  echo ""
  echo "❌ Sync failed. Check the error messages above."
fi

