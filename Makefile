SHELL := /bin/bash
.PHONY: setup test-hooks audit-verify verify-versions up down-clean check gates bronze silver gold replay

setup:
	./scripts/setup.sh

test-hooks:
	./scripts/test-hooks.sh

audit-verify:
	./scripts/audit-verify.sh

# S0.4 : tags, digests, arm64 et TRIVY_VERSION de versions.env (réseau requis, lecture seule).
verify-versions:
	./scripts/verify-versions.sh

up:
	docker compose --profile core up -d

# Destructif : détruit les volumes. Demande une confirmation humaine (règle "ask").
down-clean:
	docker compose down -v

# Les contrôles sont indépendants : tous sont exécutés, la cible échoue si l'un d'eux FAIL (code 1).
check:
	@rc=0; for s in arm64 ports secrets no-raw-ids freshness memory agents-log; do ./scripts/checklist/check-$$s.sh || [ $$? -eq 2 ] || rc=1; done; exit $$rc

gates: check
	@rc=0; for s in rls quarantine alert-latency restore; do ./scripts/checklist/check-$$s.sh || [ $$? -eq 2 ] || rc=1; done; exit $$rc

bronze:
	./scripts/pipeline/load-bronze.sh

silver:
	cd dbt && dbt build --select silver

gold:
	cd dbt && dbt build --select gold

# Preuve de reproductibilité : tout depuis zéro, puis les contrôles.
replay: down-clean up bronze silver gold gates
