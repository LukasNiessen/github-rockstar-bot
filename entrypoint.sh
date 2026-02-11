#!/bin/sh
set -e

if [ -z "$REPO_URL" ]; then
  echo "REPO_URL not set"
  exit 1
fi

if [ -z "$GITHUB_TOKEN" ]; then
  echo "GITHUB_TOKEN not set"
  exit 1
fi

if [ -z "$GITHUB_USERNAME" ]; then
  echo "GITHUB_USERNAME not set"
  exit 1
fi

if [ -z "$GITHUB_EMAIL" ]; then
  echo "GITHUB_EMAIL not set"
  exit 1
fi

git config --global user.name "$GITHUB_USERNAME"
git config --global user.email "$GITHUB_EMAIL"

if [ -z "$ROCK_DAYS" ]; then
  export ROCK_DAYS=3
fi
echo "ROCK_DAYS is $ROCK_DAYS"

# Inject token into HTTPS URL
AUTHED_URL=$(echo "$REPO_URL" | sed "s#https://#https://$GITHUB_TOKEN@#")

echo "Cloning repo..."
git clone "$AUTHED_URL" repo
cd repo

# Detect default branch dynamically
DEFAULT_BRANCH=$(git remote show origin | awk '/HEAD branch/ {print $NF}')
echo "Default branch is $DEFAULT_BRANCH"

git checkout "$DEFAULT_BRANCH"

# Run script (secret sauce)
python3 ../scripts/rock_around.py

# Push changes
git push origin "$DEFAULT_BRANCH"
