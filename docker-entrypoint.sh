#!/usr/bin/env bash
set -e

rm -f tmp/pids/server.pid
rm -f tmp/pids/sidekiq.pid

if [ -f db/development.sqlite3 ]; then
  echo "SQLite DB exists"
else
  echo "Creating SQLite DB..."
  bundle exec rails db:prepare 2>/dev/null || true
fi

bundle exec rails db:migrate 2>/dev/null || true

exec "$@"