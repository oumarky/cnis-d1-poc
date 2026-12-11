#!/usr/bin/env bash
# Préparation du dépôt (idempotent) : droits d'exécution, dossiers, dépôt Git, hook pre-commit, prérequis.
set -uo pipefail
cd "$(dirname "$0")/.."
echo "== Prérequis"
miss=0
for t in git jq docker; do command -v "$t" >/dev/null 2>&1 && echo "  OK   $t" || { echo "  MANQUE $t"; miss=1; }; done
for t in colima gitleaks trivy dbt sops age claude; do command -v "$t" >/dev/null 2>&1 && echo "  OK   $t" || echo "  absent $t (nécessaire plus tard ou à installer : voir README)"; done
echo "== Droits et dossiers"
chmod +x .claude/hooks/*.sh scripts/*.sh scripts/checklist/*.sh scripts/pipeline/*.sh .githooks/pre-commit
mkdir -p .audit && echo "  .audit/ prêt (ignoré par Git)"
echo "== Git"
[ -d .git ] || { git init -q -b main && echo "  dépôt initialisé (branche main)"; }
git config core.hooksPath .githooks && echo "  hook pre-commit gitleaks activé"
[ "$miss" -eq 0 ] || { echo; echo "Installez les outils manquants (README, étape 1), puis relancez ce script."; exit 1; }
echo; echo "Étape suivante : make test-hooks"
