# Dev log

## 17 Dec 2026

Goal for the day was a foundation I won't have to rip out later.

Config first. Settings load from the environment with an optional `.env`, validated by
Pydantic: Postgres DSN must be a postgres URL, the MinIO endpoint needs an http(s)
scheme, and an LLM key is only required when the provider needs one (Bedrock uses IAM,
so it's exempt). Secrets are `SecretStr`, so printing the settings object doesn't leak
them. 8 tests.

Then local infra: `docker-compose.yml` with `pgvector/pgvector:pg16`, MinIO, and an init
container that creates the raw and quarantine buckets. `infra/health.py` waits for
both with exponential backoff capped at a max delay. 6 more tests.

Last, architecture notes and ADR-001 on the stack choices.

## 26 Dec 2026

Cleanup. The first upload left everything inside a nested `dataops-incident-copilot/`
folder and the hidden files (`.github/`, `.gitignore`, `.env.example`) never made it
up, so the README described a CI pipeline that didn't exist. Moved the project to the
repo root, added the missing files, and switched the Makefile from `unittest` to pytest
so local runs match CI.

## Next

1. Structured JSON logging with correlation IDs.
2. A batch ingestion client for one public API: rate limits, retries, immutable raw writes.
3. Schema contract checks with a quarantine path for malformed records.
