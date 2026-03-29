#!/bin/bash
# Serve the Jekyll site locally using Podman.
# Access at http://localhost:4000

if [ ! "$(command -v podman)" ]; then
  echo "Podman is not installed. Please install Podman to use this script."
  exit 1
fi

podman run --rm \
  -v "$(pwd):/site:Z" \
  -p 4000:4000 \
  docker.io/oorabona/jekyll serve --host 0.0.0.0 --watch --force_polling
