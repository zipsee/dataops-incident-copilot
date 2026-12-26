.PHONY: up down logs test lint typecheck check

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f

test:
	PYTHONPATH=src python3 -m pytest

lint:
	ruff check .

typecheck:
	mypy src

check: lint typecheck test
