#!/usr/bin/env bash
# Checks run on each Renovate pull request by the Repair Renovate workflow (Python and Node from
# the caller). Same as .github/workflows/ci.yml: Python tests with coverage, then the web app's
# lint and build.
set -euo pipefail
command -v uv >/dev/null || python3 -m pip install --quiet uv
venv=$(mktemp -d)/venv
uv venv --quiet --python "$(command -v python3)" "$venv"
export VIRTUAL_ENV=$venv PATH="$venv/bin:$PATH"
uv pip install --quiet -r requirements.txt
python -m pytest -q \
  --cov=domain --cov=graph --cov=crew --cov=llm --cov=app --cov=db \
  --cov=api --cov=api_stream \
  --cov=rag --cov=sqld --cov=ops --cov=mcp_servers \
  --cov-report=term-missing --cov-fail-under=75
cd web
npm ci
npm run lint
npm run build
