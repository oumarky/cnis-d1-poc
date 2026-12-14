#!/usr/bin/env bash
# Chaque sous-agent arrêté (SubagentStop) doit être consigné dans PROGRESS.md (son agent_id y figure).
source "$(dirname "$0")/lib.sh"
need jq
need_file PROGRESS.md
f=.audit/agents.jsonl
[ -f "$f" ] || skip "journal absent : $f"
total=0; untyped=0; missing=""
while IFS=$'\t' read -r id agent; do
  total=$((total+1))
  [ "$agent" = "sous-agent-sans-type" ] && untyped=$((untyped+1))
  if [ -z "$id" ] || ! grep -qF "$id" PROGRESS.md; then missing="$missing ${id:-?}"; fi
done < <(jq -r 'select(.event=="SubagentStop") | [(.agent_id // ""), (.agent // "")] | join("\t")' "$f")
[ -z "$missing" ] && pass "$total sous-agent(s) journalisé(s), tous consignés dans PROGRESS.md ($untyped sans type)"
fail "$total sous-agent(s) journalisé(s), non consignés dans PROGRESS.md :$missing"
