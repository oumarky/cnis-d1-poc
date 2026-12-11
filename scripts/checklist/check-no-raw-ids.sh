#!/usr/bin/env bash
# Aucun identifiant en clair en Silver et Gold : tests dbt étiquetés no_raw_identifiers.
source "$(dirname "$0")/lib.sh"
need dbt; need_file dbt/dbt_project.yml
( cd dbt && dbt test --select tag:no_raw_identifiers >/tmp/cnis-dbt-raw.log 2>&1 ) \
  && pass "tests no_raw_identifiers : OK" || fail "tests no_raw_identifiers en échec (voir /tmp/cnis-dbt-raw.log)"
