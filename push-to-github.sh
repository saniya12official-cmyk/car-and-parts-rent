#!/usr/bin/env bash
# Usage: ./push-to-github.sh <your-github-username> <new-repo-name>
set -e

if [ "$#" -ne 2 ]; then
  echo "Usage: ./push-to-github.sh <github-username> <repo-name>"
  echo "Example: ./push-to-github.sh sania-sana gearup-rental"
  exit 1
fi

USERNAME="$1"
REPO="$2"
cd "$(dirname "$0")"

if [ ! -d .git ]; then
  git init
  git branch -M main
fi

git add .
git commit -m "GearUp / RentGrid full-stack rental platform (client + server)" || true
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/${USERNAME}/${REPO}.git"
git push -u origin main

echo "Done -> https://github.com/${USERNAME}/${REPO}"
