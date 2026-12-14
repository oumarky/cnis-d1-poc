#!/usr/bin/env bash
# .claude/hooks/audit-log.sh : journal d'audit append-only (PostToolUse, SubagentStop).
# Jamais bloquant ; chaque ligne porte le hash de la précédente.
# Secrets : aucun masquage partiel. Une commande qui contient un motif sensible n'est pas recopiée ;
# le journal en garde l'empreinte SHA-256 (ADR-0003).
# AUDIT_DEBUG=1 : copie aussi l'entrée brute dans .audit/raw-debug.jsonl, valeurs sensibles remplacées.
set -uo pipefail
command -v jq >/dev/null 2>&1 || exit 0
root="${CLAUDE_PROJECT_DIR:-.}"; dir="$root/.audit"; mkdir -p "$dir"
input="$(cat)"
sha() { if command -v shasum >/dev/null 2>&1; then shasum -a 256; else sha256sum; fi | cut -d' ' -f1; }

# Motifs sensibles (expression jq, insensible à la casse, appliquée à tout le texte, lignes comprises).
read -r -d '' RE <<'EOF' || true
password|passwd|passphrase|mot[ _-]?de[ _-]?passe|mdp|token|secret|api[_-]?key|access[_-]?key|private[ _-]?key
|[a-z0-9]_(pwd|pass)["']?\s*[=:]|\bpass\s*=|--[a-z-]*(pwd|pass)(\s|=)|sshpass|identified\s+by
|(authorization|cookie)\s*:|\bbearer\s+\S{8,}|\bbasic\s+[a-z0-9+/=]{12,}
|\bsk-[a-z0-9_-]{16,}|gh[pousr]_[a-z0-9]{20,}|github_pat_|(AKIA|ASIA)[A-Z0-9]{16}|eyJ[a-z0-9_-]{10,}\.eyJ
|://[^/\s"']*:[^/\s"']*@|(^|\s)(-u|--user)(\s+|=)["']?[a-z_][^\s:"']*:\S
EOF
RE="${RE//$'\n'/}"

if [ "${AUDIT_DEBUG:-0}" = "1" ]; then
  printf '%s' "$input" | jq -c --arg re "$RE" 'def sensible: test($re; "i");
    walk(if type == "object" then with_entries(if (.key | sensible) then .value = "[sensible]" else . end)
         elif type == "string" and sensible then "[sensible]" else . end)' >> "$dir/raw-debug.jsonl" 2>/dev/null || true
fi
event="$(printf '%s' "$input" | jq -r '.hook_event_name // ""' 2>/dev/null)" || exit 0
case "$event" in SubagentStop) out="$dir/agents.jsonl" ;; *) out="$dir/commands.jsonl" ;; esac
hash="$(printf '%s' "$input" | jq -r '(.tool_input.command? // "") | tostring' 2>/dev/null)"
hash="$(printf '%s' "$hash" | sha)"
line="$(printf '%s' "$input" | jq -c --arg re "$RE" --arg h "$hash" '
((.tool_input.command? // "") | tostring) as $c |
{
  ts: (now | todate),
  session: (.session_id // ""),
  event: (.hook_event_name // ""),
  mode: (.permission_mode // ""),
  agent_id: (.agent_id // ""),
  agent: (if (.agent_type // "") != "" then .agent_type
          elif (.agent_id // "") != "" then "sous-agent-sans-type"
          else "cnis-lead" end),
  tool: (.tool_name // ""),
  cmd: (if ($c | test($re; "i")) then "[commande sensible non recopiée] sha256=\($h)" else $c end),
  interrupted: (.tool_response | if type == "object" then .interrupted else null end),
  duration_ms: (.duration_ms // null),
  transcript: (.agent_transcript_path // "")
}' 2>/dev/null)" || line=""
# Une entrée que jq ne sait pas lire laisse quand même une trace, sans rien recopier.
if [ -z "$line" ]; then
  line="$(jq -nc --arg e "$event" '{ts: (now | todate), event: $e, agent: "inconnu", cmd: "[entrée illisible : non recopiée]"}')"
fi
prev="$(tail -n1 "$out" 2>/dev/null | sha)"
printf '%s' "$line" | jq -c --arg p "$prev" '. + {prev: $p}' >> "$out" 2>/dev/null || true
exit 0
