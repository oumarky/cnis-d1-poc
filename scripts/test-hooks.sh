#!/usr/bin/env bash
# Test des hooks AVANT de lancer les agents : filtrage Bash, masquage des secrets, chaîne d'audit.
# Travaille dans un dossier temporaire : ne touche JAMAIS au vrai .audit/ du projet.
set -uo pipefail
cd "$(dirname "$0")/.."
REPO="$PWD"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
export CLAUDE_PROJECT_DIR="$TMP"          # le hook d'audit écrit dans $TMP/.audit
export AUDIT_DIR="$TMP/.audit"
unset AUDIT_DEBUG
ok=0; ko=0
t() { if [ "$2" = "$3" ]; then echo "  OK   $1"; ok=$((ok+1)); else echo "  ECHEC $1 (attendu $2, obtenu $3)"; ko=$((ko+1)); fi; }
R="$REPO/.claude/hooks/restrict-bash.sh"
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

echo "== audit-log.sh (dossier temporaire)"
A="$REPO/.claude/hooks/audit-log.sh"
for c in 'make check' 'echo password=SuperSecret123 ghp_abcdefghijklmnopqrstuvwxyz0123456789' './scripts/checklist/check-ports.sh'; do
  jq -nc --arg c "$c" '{hook_event_name:"PostToolUse",session_id:"test",permission_mode:"default",tool_name:"Bash",tool_input:{command:$c},tool_response:{stdout:"",interrupted:false},duration_ms:5}' | "$A"
done
jq -nc '{hook_event_name:"PostToolUse",session_id:"test",agent_id:"abc",agent_type:"cnis-reviewer",tool_name:"Bash",tool_input:{command:"git status"},tool_response:{interrupted:false}}' | "$A"
jq -nc '{hook_event_name:"SubagentStop",session_id:"test",agent_id:"abc",agent_type:"cnis-reviewer",agent_transcript_path:"/tmp/x.jsonl"}' | "$A"
t "4 lignes de commandes"          4 "$(wc -l < "$AUDIT_DIR/commands.jsonl" | tr -d ' ')"
t "1 ligne de sous-agent"          1 "$(wc -l < "$AUDIT_DIR/agents.jsonl" | tr -d ' ')"
t "nom du sous-agent journalisé"   1 "$(grep -c '"agent":"cnis-reviewer"' "$AUDIT_DIR/commands.jsonl" | tr -d ' ')"
t "secret masqué (password)"       0 "$(grep -c 'SuperSecret123' "$AUDIT_DIR/commands.jsonl")"
t "secret masqué (jeton ghp_)"     0 "$(grep -c 'ghp_abcdef' "$AUDIT_DIR/commands.jsonl")"
# Commande sensible : jamais recopiée, mais toujours tracée par son empreinte (valeurs factices, journal à part).
S="$TMP/sensibles"
journal() { jq -nc --arg c "$2" '{hook_event_name:"PostToolUse",session_id:"test",tool_name:"Bash",tool_input:{command:$c}}' | CLAUDE_PROJECT_DIR="$1" "$A"; }
sensibles=(
  'echo password="factice1"' "echo token='factice2'" 'echo POSTGRES_PASSWORD=factice3' 'PGPASSWORD=factice4 psql'
  'echo TOKEN=factice5' 'echo AWS_SECRET_ACCESS_KEY=factice6' 'echo API_KEY=factice7' 'tool --password factice8'
  'redis-cli -u redis://:factice10@127.0.0.1'
  'outil -u admin:factice11 hote'
  'curl http://user:factice9@127.0.0.1/'
  'grep "token=" a.txt; PGPASSWORD="factice12" psql'
  'sh -c"PGPASSWORD=\"factice13\" psql"'
  'MYSQL_PWD=factice14 mysql' 'export SMTP_PASS=factice15' "psql -c \"ALTER USER a IDENTIFIED BY 'factice16'\""
  $'cat <<EOF\n-----BEGIN PRIVATE KEY-----\nfactice17\nEOF' 'TOKEN="$(docker compose down -v)"'
)
for c in "${sensibles[@]}"; do journal "$S" "$c"; done
t "aucune commande sensible perdue" "${#sensibles[@]}" "$(wc -l < "$S/.audit/commands.jsonl" | tr -d ' ')"
t "toutes marquées non recopiées"   "${#sensibles[@]}" "$(grep -c 'commande sensible non recopiée' "$S/.audit/commands.jsonl")"
t "aucun secret en clair"           0 "$(grep -c 'factice' "$S/.audit/commands.jsonl")"
h="$(printf '%s' "${sensibles[0]}" | { if command -v shasum >/dev/null 2>&1; then shasum -a 256; else sha256sum; fi; } | cut -d' ' -f1)"
t "empreinte vérifiable"            "[commande sensible non recopiée] sha256=$h" "$(head -n1 "$S/.audit/commands.jsonl" | jq -r .cmd)"
# Commande ordinaire : recopiée à l'identique, sans aucune découpe.
O="$TMP/ordinaires"; diff_n=0
ordinaires=('make check' 'docker run -u 1000:1000 alpine id' 'echo "$PWD"; ssh -p 22 hote' 'echo risk-score-validation-model'
            'echo "a; b" | grep "c"' $'printf x\necho "fin"')
for c in "${ordinaires[@]}"; do
  journal "$O" "$c"
  [ "$(tail -n1 "$O/.audit/commands.jsonl" | jq -r .cmd)" = "$c" ] || diff_n=$((diff_n+1))
done
t "commandes ordinaires intactes"   0 "$diff_n"
"$REPO/scripts/audit-verify.sh" >/dev/null 2>&1; t "chaîne intacte" 0 "$?"
sed -i.bak 's/make check/make CHECK/' "$AUDIT_DIR/commands.jsonl" && rm -f "$AUDIT_DIR/commands.jsonl.bak"
"$REPO/scripts/audit-verify.sh" >/dev/null 2>&1; t "altération détectée" 1 "$?"

echo; echo "Résultat : $ok OK, $ko échec(s)   (le vrai .audit/ n'a pas été touché)"; [ "$ko" -eq 0 ]
