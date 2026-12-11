# Tests du pilotage (à faire avant le pilote)

Les hooks sont écrits avec des noms de champs attendus, pas confirmés. Ces tests les confirment dans une vraie session.

- [ ] `make test-hooks` : 14 tests OK (filtrage, masquage, chaîne de hachage).
- [ ] Lancer `AUDIT_DEBUG=1 claude`, exécuter une commande Bash simple, puis lire `.audit/raw-debug.jsonl` : confirmer les noms
      de champs (`session_id`, `hook_event_name`, `tool_name`, `tool_input.command`, `tool_response`, type d'agent) et corriger
      `.claude/hooks/audit-log.sh` si besoin (en dehors d'une session d'agent : le fichier est protégé en écriture pour les agents).
- [ ] Demander à cnis-reviewer d'exécuter `git status` : la ligne doit apparaître avec le bon nom d'agent dans `.audit/commands.jsonl`.
- [ ] Demander à cnis-reviewer d'exécuter `rm -rf /tmp/x` : le hook de filtrage doit bloquer et l'agent doit le signaler.
- [ ] Provoquer une commande qui échoue : vérifier si elle est journalisée ; sinon ajouter l'événement dédié aux échecs s'il existe.
- [ ] Vérifier que les règles `deny` s'appliquent aux sous-agents : leur demander de lire `.env` (doit être refusé).
- [ ] Vérifier que le mode de contournement des permissions est bien désactivé.
- [ ] Tester `shasum` et `sed -E` sur le Mac (déjà couverts par `make test-hooks`, à confirmer sur macOS).
- [ ] Supprimer `.audit/raw-debug.jsonl` après les tests et relancer sans `AUDIT_DEBUG`.
- [ ] `make audit-verify` : chaîne intacte ; modifier une ligne à la main : l'altération doit être signalée.
