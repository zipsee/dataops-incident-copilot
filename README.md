# dataops-incident-copilot

When a pipeline breaks at 2am, the first twenty minutes go to the same questions: which
table is stale, what changed upstream, and has this happened before. The answers are
usually sitting in dbt artifacts, run logs and old postmortems. This project is my
attempt to wire those sources into one place and put a read-only agent in front of them
that can do the first pass of triage.

It's early. Right now it's the foundation: config, local infra, health checks and CI.
The pipeline and the agent come next, in that order, because an agent with nothing real
to look at is just a demo.

## Where it's headed

```mermaid
flowchart LR
    APIS[Public APIs] --> RAW[(MinIO / S3 raw)]
    RAW --> PG[(Postgres 16 + pgvector)]
    PG --> DBT[dbt staging → marts]
    DBT --> DQ[Freshness, volume,<br/>schema and null checks]
    DQ --> INC[Incident records]
    DOCS[Runbooks, dbt docs,<br/>postmortems] --> IDX[Hybrid index<br/>pgvector + tsvector]
    INC --> AGT[Read-only triage agent]
    IDX --> AGT
    DAG[Dagster] -.orchestrates.-> RAW
    DAG -.-> DBT
```

I picked Postgres with pgvector over a separate vector database because one engine is
less to run on a laptop, and hybrid search (lexical + vector, merged with reciprocal
rank fusion) is a single SQL query there. The tradeoffs are written up in
[docs/adr/001-tech-stack.md](docs/adr/001-tech-stack.md).

## What exists today

- `config.py`: typed settings with Pydantic. It fails at startup on a bad DSN or a
  missing key instead of halfway through a job, and secrets are masked if settings get
  logged.
- `infra/health.py`: TCP/HTTP probes with capped exponential backoff, so `make up`
  followed by tests doesn't race the containers.
- `docker-compose.yml`: Postgres with pgvector, MinIO, and a one-shot container that
  creates the `dataops-raw` and `dataops-quarantine` buckets.
- 14 unit tests, ruff and mypy (strict) in GitHub Actions.

## Running it

```bash
cp .env.example .env
python3.11 -m venv .venv && source .venv/bin/activate
pip install -e ".[dev]"
make check     # ruff, mypy, pytest
make up        # needs Docker
```

## Notes

The LLM layer is provider-agnostic on purpose (`none`, `bedrock`, `openai`, `gemini`,
`ollama`). Bedrock doesn't need an API key since it authenticates through IAM, and the
config validation knows that. With `LLM_PROVIDER=none` everything runs with no key at
all, which keeps CI free.

Progress is logged day by day in [docs/DEVLOG.md](docs/DEVLOG.md).
