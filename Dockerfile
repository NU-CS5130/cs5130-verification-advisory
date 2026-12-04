# Reproduce the reported numbers in a clean environment (no API keys, no model calls).
#   docker build -t advisory .
#   docker run --rm -v "$PWD/out:/app/results" advisory                # reports land in ./out
#   docker run --rm -p 8000:8000 advisory dashboard                     # dashboard at http://127.0.0.1:8000
#   docker run --rm advisory pytest                                     # test suite
FROM python:3.13-slim

RUN apt-get update && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt pyproject.toml README.md ./
COPY src ./src
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
ENV MPLBACKEND=Agg PYTHONUNBUFFERED=1

ENTRYPOINT ["scripts/docker-entrypoint.sh"]
CMD ["reproduce"]
