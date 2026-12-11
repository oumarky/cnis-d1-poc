#!/usr/bin/env bash
# Test des hooks AVANT de lancer les agents : filtrage Bash, masquage des secrets, chaîne d'audit.
set -uo pipefail
cd "$(dirname "$0")/.."
export CLAUDE_PROJECT_DIR="$PWD"
ok=0; ko=0
t() { # t "<nom>" <code attendu> <code obtenu>
  if [ "$2" = "$3" ]; then echo "  OK   $1"; ok=$((ok+1)); else echo "  ECHEC $1 (attendu $2, obtenu $3)"; ko=$((ko+1)); fi; }
R=.claude/hooks/restrict-bash.sh
ALLOW='^git (diff|show|log|status)( --?[a-z-]+| [A-Za-z0-9._/@:~^-]+)*$'
run() { printf '{"tool_input":{"command":"%s"}}' "$1" | "$R" "$ALLOW" >/dev/null 2>&1; echo $?; }

echo "== restrict-bash.sh"
t "git status autorisé"            0 "$(run 'git status')"
t "git diff --stat autorisé"       0 "$(run 'git diff --stat')"
t "rm -rf refusé"                  2 "$(run 'rm -rf /')"
t "git status; rm refusé"          2 "$(run 'git status; rm x')"
t "git log | cat refusé"           2 "$(run 'git log | cat')"
t "sous-commande \$() refusée"     2 "$(run 'git log $(whoami)')"
t "redirection > refusée"          2 "$(run 'git diff > out.txt')"
t "commande vide ignorée"          0 "$(printf '{"tool_input":{}}' | "$R" "$ALLOW" >/dev/null 2>&1; echo $?)"

echo "== audit-log.sh"
rm -f .audit/commands.jsonl .audit/agents.jsonl
A=.claude/hooks/audit-log.sh
for c in 'make check' 'echo password=SuperSecret123 ghp_abcdefghijklmnopqrstuvwxyz0123456789' './scripts/checklist/check-ports.sh'; do
  jq -nc --arg c "$c" '{hook_event_name:"PostToolUse",session_id:"test",tool_name:"Bash",tool_input:{command:$c},tool_response:{exit_code:0}}' | "$A"
done
jq -nc '{hook_event_name:"SubagentStop",session_id:"test",agent_type:"cnis-reviewer"}' | "$A"
t "3 lignes de commandes"          3 "$(wc -l < .audit/commands.jsonl | tr -d ' ')"
t "1 ligne de sous-agent"          1 "$(wc -l < .audit/agents.jsonl | tr -d ' ')"
t "secret masqué (password)"       0 "$(grep -c 'SuperSecret123' .audit/commands.jsonl)"
t "secret masqué (jeton ghp_)"     0 "$(grep -c 'ghp_abcdef' .audit/commands.jsonl)"
scripts/audit-verify.sh >/dev/null 2>&1; t "chaîne intacte" 0 "$?"
sed -i.bak 's/make check/make CHECK/' .audit/commands.jsonl && rm -f .audit/commands.jsonl.bak
scripts/audit-verify.sh >/dev/null 2>&1; t "altération détectée" 1 "$?"
rm -f .audit/commands.jsonl .audit/agents.jsonl

echo; echo "Résultat : $ok OK, $ko échec(s)"; [ "$ko" -eq 0 ]
