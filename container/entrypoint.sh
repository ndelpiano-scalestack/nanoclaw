#!/bin/bash
set -e

# Configure git credential helper for HTTPS push (if token provided)
# Rewrite SSH URLs to HTTPS so repos with SSH remotes work transparently
if [ -n "$GITHUB_TOKEN" ]; then
  git config --global credential.helper '!f() { echo "username=x-access-token"; echo "password=$GITHUB_TOKEN"; }; f'
  git config --global url."https://github.com/".insteadOf "git@github.com:"
fi
if [ -n "$GITLAB_TOKEN" ]; then
  git config --global credential.https://gitlab.com.helper '!f() { echo "username=oauth2"; echo "password=$GITLAB_TOKEN"; }; f'
  git config --global url."https://gitlab.com/".insteadOf "git@gitlab.com:"
fi

# Compile agent-runner TypeScript
cd /app && npx tsc --outDir /tmp/dist 2>&1 >&2
ln -s /app/node_modules /tmp/dist/node_modules
chmod -R a-w /tmp/dist

# Read input JSON from stdin, run agent
cat > /tmp/input.json
node /tmp/dist/index.js < /tmp/input.json
