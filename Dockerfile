# Cloud Run image for the miflaga Flask app, built by Cloud Build via
# `gcloud run deploy --source .` (see gcloud_deploy.sh from utils-bash).
# Dependencies come from uv.lock, the single place versions are controlled.
FROM python:3.14-slim

RUN pip install --no-cache-dir uv

WORKDIR /app

# Install dependencies before copying the code so code-only changes reuse
# this layer.
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev

# The app resolves its files relative to the repo root, so preserve the
# src/ layout under /app.
COPY src ./src
# The deploy stamp is written by gcloud_deploy.sh just before deploying;
# building without it fails on purpose so an unstamped image never ships.
COPY build_info.json ./

ENV PATH="/app/.venv/bin:$PATH"

# Cloud Run sets PORT; default to 8080 for local `docker run`.
CMD ["sh", "-c", "exec gunicorn -b :${PORT:-8080} -w 2 --threads 4 src.main:app"]
