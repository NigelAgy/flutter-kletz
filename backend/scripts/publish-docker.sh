#!/bin/bash

# Default to 'latest' if no tag is provided
TAG=${1:-latest}
IMAGE_NAME="samyfarahat/creative-code-lectoraat"

# Navigate to project root if script is run from backend/scripts
if [[ "$PWD" == */backend/scripts ]]; then
  cd ../..
elif [[ "$PWD" == */backend ]]; then
  cd ..
fi

echo "🐳 Building Docker image: $IMAGE_NAME:$TAG"
echo "Using Dockerfile at backend/Dockerfile"

# Build the image
# We build from the root context so we can access necessary files if they were outside backend (though currently they aren't)
# strict context: backend/
docker build -t "$IMAGE_NAME:$TAG" -f backend/Dockerfile backend/

if [ $? -ne 0 ]; then
    echo "❌ Build failed"
    exit 1
fi

echo "🚀 Pushing image to Docker Hub..."
docker push "$IMAGE_NAME:$TAG"

if [ $? -ne 0 ]; then
    echo "❌ Push failed. Are you logged in? (Run 'docker login')"
    exit 1
fi

echo "✅ Successfully pushed $IMAGE_NAME:$TAG"

