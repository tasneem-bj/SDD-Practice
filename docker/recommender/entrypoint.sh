#!/bin/sh
# Entrypoint for the recommender service.
# Keeps the virtualenv in /venv (a Docker volume) in sync with requirements.txt,
# then runs the given command. So after someone adds a dependency, the other
# developer only has to pull: the next `docker compose up` / `run` installs it.
set -e

if [ ! -x /venv/bin/python ]; then
  python -m venv /venv
fi

if [ -f requirements.txt ]; then
  /venv/bin/pip install --quiet --disable-pip-version-check -r requirements.txt
fi

exec "$@"
