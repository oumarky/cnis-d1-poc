#!/usr/bin/env bash
# Vérifie versions.env (S0.4) : pour chaque *_IMAGE, format repo:tag@sha256, tag encore résolu vers le digest
# épinglé, manifeste linux/arm64 présent. Vérifie aussi TRIVY_VERSION (renseignée, pas 0.69.4/5/6, cohérente
# avec TRIVY_IMAGE) et que les versions PyPI (*_VERSION Python) existent. Lecture seule, réseau requis.
# Sortie : 0 = tout OK, 1 = au moins un FAIL, 2 = prérequis manquant. VERSIONS_ENV pour viser un autre fichier.
set -uo pipefail
cd "$(dirname "$0")/.."
f="${VERSIONS_ENV:-versions.env}"
for c in docker curl jq; do command -v "$c" >/dev/null || { echo "$c requis"; exit 2; }; done
docker buildx version >/dev/null 2>&1 || { echo "docker buildx requis"; exit 2; }
[ -f "$f" ] || { echo "$f introuvable"; exit 2; }

fail=0
ok()  { echo "OK   $1"; }
bad() { echo "FAIL $1"; fail=1; }
get() { grep -E "^$1=" "$f" | tail -n1 | cut -d= -f2- | sed -E 's/[[:space:]]+#.*$//; s/[[:space:]]+$//'; }

# 1. TRIVY_VERSION
tv="$(get TRIVY_VERSION)"
if [ -z "$tv" ]; then bad "TRIVY_VERSION vide"
else
  case "$tv" in
    0.69.4|0.69.5|0.69.6|v0.69.4|v0.69.5|v0.69.6) bad "TRIVY_VERSION=$tv : version compromise (GHSA-69fq-xp46-6x23)";;
    *) ok "TRIVY_VERSION=$tv (hors versions compromises)";;
  esac
fi

# 2. Images : format, digest, arm64
while IFS= read -r key; do
  val="$(get "$key")"
  if [ -z "$val" ]; then bad "$key vide"; continue; fi
  if ! [[ "$val" =~ ^([^@:]+(:[0-9]+)?/)?[^@:]+/?[^@:]*:[^@:]+@sha256:[0-9a-f]{64}$ ]]; then bad "$key : format repo:tag@sha256:<64 hex> invalide"; continue; fi
  ref="${val%@*}"; pinned="${val#*@}"
  out="$(docker buildx imagetools inspect "$ref" 2>&1)" || { bad "$key : $ref introuvable"; continue; }
  got="$(printf '%s\n' "$out" | awk '/^Digest:/{print $2; exit}')"
  if [ "$got" != "$pinned" ]; then bad "$key : digest épinglé $pinned ≠ digest actuel de $ref ($got)"; continue; fi
  if printf '%s\n' "$out" | grep -qE 'Platform:[[:space:]]+linux/arm64'; then ok "$key $ref (digest identique, arm64)"
  else bad "$key : pas de manifeste linux/arm64"; fi
  if [ "$key" = TRIVY_IMAGE ] && [ -n "$tv" ] && [ "${ref##*:}" != "$tv" ]; then bad "TRIVY_IMAGE ($ref) incohérent avec TRIVY_VERSION=$tv"; fi
done < <(grep -oE '^[A-Z_]+_IMAGE' "$f")

# 3. Paquets PyPI
for pair in DAGSTER_VERSION:dagster DBT_CORE_VERSION:dbt-core DBT_CLICKHOUSE_VERSION:dbt-clickhouse DBT_ADAPTERS_VERSION:dbt-adapters DAGSTER_DBT_VERSION:dagster-dbt MLFLOW_VERSION:mlflow; do
  key="${pair%%:*}"; pkg="${pair#*:}"; v="$(get "$key")"
  if [ -z "$v" ]; then bad "$key vide"; continue; fi
  code="$(curl -s -o /dev/null -w '%{http_code}' "https://pypi.org/pypi/$pkg/$v/json")"
  if [ "$code" = 200 ]; then ok "$key=$v ($pkg existe sur PyPI)"; else bad "$key=$v : $pkg introuvable sur PyPI (HTTP $code)"; fi
done

# 4. GITLEAKS_VERSION cohérente avec GITLEAKS_IMAGE
gv="$(get GITLEAKS_VERSION)"; gi="$(get GITLEAKS_IMAGE)"
if [ -n "$gv" ] && [ -n "$gi" ] && [ "$(echo "${gi%@*}" | sed 's/.*://')" = "$gv" ]; then ok "GITLEAKS_VERSION cohérente avec GITLEAKS_IMAGE"; else bad "GITLEAKS_VERSION incohérente ou vide"; fi

[ "$fail" -eq 0 ] && echo "RÉSULTAT : PASS" || echo "RÉSULTAT : FAIL"
exit "$fail"
