#!/usr/bin/env bash
# Fraîcheur des sources et des KPI (dbt source freshness).
source "$(dirname "$0")/lib.sh"
need dbt; need_file dbt/dbt_project.yml
( cd dbt && dbt source freshness >/tmp/cnis-dbt-fresh.log 2>&1 ) \
  && pass "fraîcheur des sources : OK" || fail "fraîcheur hors seuil (voir /tmp/cnis-dbt-fresh.log)"
