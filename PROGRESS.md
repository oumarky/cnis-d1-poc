# PROGRESS

Fichier tenu par cnis-lead uniquement. Une étape n'est "validée" que si la colonne Preuve contient la sortie
d'un contrôle (`make check`, `make replay`) ou un lien vers l'ADR et le commit.

| ID | Étape | Statut | Preuve | Agent | Commit |
| --- | --- | --- | --- | --- | --- |
| S0.1 | Installer les prérequis et lancer `scripts/setup.sh` | validée | 2026-12-14 : Python 3.12.16 et Trivy 0.77.0 (sorties données par l'humain). dbt et Dagster installés hors dépôt (`~/.venvs/cnis-d1-poc`) : `pip check` sans conflit ; dbt-core 1.12.8, dbt-clickhouse 1.10.4, dbt-adapters 1.24.6, dagster 1.13.33, dagster-dbt 0.29.33. `make check` : ports, secrets, mémoire PASS ; compose.yaml et dbt_project.yml absents. `scripts/setup.sh` (sortie fournie par l'humain) : tous les outils OK, hook pre-commit activé ; `make test-hooks` → 20 OK. | humain | `step(S0.1)` |
| S0.2 | `make test-hooks` : tous les tests OK (20 au 2026-12-14) | validée | 2026-12-14, hook v3 installé par l'humain : `make test-hooks` → 20 OK, 0 échec ; cas limites OK (2 Mo, types inattendus, débogage, chaîne) ; `make check` sans échec (journal des agents NON EXÉCUTÉ juste après archivage). `make replay` non exécuté (pile absente). ADR-0003. | humain | `step(S0.2)` |
| S0.3 | Test des hooks dans une vraie session (JSON brut, nom d'agent, échecs) : docs/tests-pilotage.md | à faire | | humain | |
| S0.4 | Renseigner `versions.env` via cnis-researcher (dont TRIVY_VERSION) | validée | Première passe (2026-12-11) : `make verify-versions` → 18 OK, RÉSULTAT PASS (12 images : digest identique + arm64 ; 4 paquets PyPI ; TRIVY_VERSION=0.77.0 hors versions compromises). Vérification par cnis-lead seul, puis contre-vérification indépendante par cnis-researcher : verdict PASS (tags, arm64, 12 digests identiques, licences, Trivy 0.77.0 hors avis), relue par cnis-lead (dbt-adapters et ClickHouse recoupés). Reste NON VÉRIFIÉ : signatures cosign, pilote ClickHouse de Superset à l'exécution, test réel dbt-clickhouse 1.10.4 + dbt-core 1.12.8, dernières versions de plusieurs composants. `make check` : 2 PASS, 4 NON EXÉCUTÉ (compose.yaml, dbt, conteneurs absents). Reste : décisions ci-dessous, ADR, commit. 2026-12-14 : `make check` → 4 PASS (ports, secrets, mémoire, journal des agents), 3 NON EXÉCUTÉ (compose.yaml et dbt absents). Puis ajout de dbt-adapters 1.24.6 et dagster-dbt 0.29.33 (ADR-0002) : les deux OK, mais `make verify-versions` → **FAIL** sur KEYCLOAK_IMAGE (tag 26.8.2 reconstruit le 2026-12-14, digest différent). Nouveau digest vérifié par cnis-researcher (PASS) et adopté avec l'accord de l'humain : `make verify-versions` → RÉSULTAT PASS (2026-12-14). **Clôture (2026-12-14, demandée par l'humain)** : `make verify-versions` → 20 OK, PASS ; `make check` sans échec ; cnis-security PASS sur les fichiers de S0.4, hook exclu du commit. `make replay` non exécuté (pile absente, et la cible commence par `docker compose down -v`). | cnis-lead | `step(S0.4)` |
| S0.5 | Pilote A/B (1 à 2 jours) : docs/pilot-ab.md | à faire | | humain | |
| S1.1 | compose.yaml, profil core, healthchecks, limites mémoire | à faire | | cnis-lead | |
| S1.4 | Ingestion SeaweedFS puis Bronze (scripts/pipeline/load-bronze.sh) | à faire | | cnis-lead | |

## Dette
- Hook d'audit : deux versions à masquage partiel refusées par cnis-security, remplacées par la v3 (commande sensible non recopiée, ADR-0003). Limites listées dans l'ADR.
- Autres constats de la revue (non revérifiés, ouverts) : `audit-verify.sh` ne détecte pas la troncature ; `check-agents-log.sh` laisse passer un `agent_id` vide.
- Journal `.audit/agents.jsonl` : des entrées `sous-agent-sans-type` non lancées par cnis-lead continuent d'apparaître (2026-12-11 et 2026-12-14, voir tableau) ; origine à établir (S0.3). Hypothèse non vérifiée : tâches internes de Claude Code qui déclenchent SubagentStop. Les appels à cnis-researcher portent bien son nom.
- Contrôle des sous-agents : tant que les sous-agents ne sont pas validés (S0.3), cnis-lead ne les appelle pas et vérifie lui-même (voir S0.4). Des appels ont eu lieu pour S0.4 à la demande de l'humain (cnis-researcher, cnis-security ; voir tableau).

## Décisions en attente (humain)
- S1.1 : Keycloak 26.8.2 a des tickets CVE ouverts en attente de correctif (dont CVE-2026-148844, moyenne, et CVE-2026-151461, faible) ; pas de 26.8.3 à ce jour. Scan Trivy à faire.
- S1.1 : pilote ClickHouse de Superset. L'image 6.1.0 n'inclut très probablement pas `clickhouse-connect` (non vérifié sur l'image) ; prévoir une image dérivée et un ADR.

## Interventions humaines
- Modifications de `.claude/hooks/audit-log.sh` et nouveau script `scripts/checklist/check-agents-log.sh` (dossiers interdits aux agents) : faites par l'humain (confirmé le 2026-12-14).
- 2026-12-14 : correctif de masquage de `.claude/hooks/audit-log.sh`, proposé par cnis-lead, appliqué par l'humain.
- 2026-12-14 : hook v3 installé par l'humain ; journal `.audit/` archivé hors du projet (`~/cnis-audit-archive-2026-12-14`). Les `agent_id` antérieurs du tableau renvoient à cette archive.

## Contrôle des travaux des sous-agents
Règle : tout rapport de sous-agent est relu par cnis-lead avant usage ; un REFUS ou un BLOQUANT arrête la tâche.
Une ligne par appel, ajoutée par cnis-lead. La colonne Journal renvoie à l'entrée `.audit/agents.jsonl` (agent_id) ;
`make audit-verify` contrôle l'intégrité de la chaîne de hachage de ce journal.

| Date | Étape | Sous-agent | Tâche | Verdict rendu | Relu par cnis-lead | Décision | Journal (agent_id) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-11 15:15 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | aaff0972d3d4c352c |
| 2026-12-11 15:23 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | aa0d2206a90239efd |
| 2026-12-11 15:32 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a1a229fb77e52920a |
| 2026-12-11 15:34 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | ab3eeea9595b1803d |
| 2026-12-11 15:43 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | ad9d8a3a6b615ea4b |
| 2026-12-11 15:58 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | aef41da489e0a79b2 |
| 2026-12-11 16:01 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a6e544d50e86b18aa |
| 2026-12-11 16:17 | S0.4 | cnis-researcher | Contre-vérifier versions.env (tags, arm64, digests, licences, Trivy, compat. Python, pilote Superset) | PASS, 5 écarts signalés | oui (recoupé : dbt-adapters confirmé ; patch ClickHouse 26.8.62 sans image Docker Hub, non retenu) | appliqué : aucune modif de versions.env ; 2 décisions soumises à l'humain | a8f8da134e5810960 |
| 2026-12-11 16:06 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | acf3d4f04bb001ada |
| 2026-12-11 16:34 | S0.4 | inconnu | Origine non établie : transcript absent du disque (consigné le 2026-12-14) | aucun | non | écarté (non utilisé) | a4bad98e1048fe3aa |
| 2026-12-14 14:21 | S0.4 | cnis-researcher | Vérifier dbt-adapters 1.24.6 et dagster-dbt 0.29.33 (existence, licence, contraintes croisées, avis) | PASS | oui (recoupé : contraintes et empreintes sur PyPI, avis GHSA-m3xq-ccf5-9qf9 sur GitHub) | appliqué : deux versions ajoutées (ADR-0002) | afe120bc9da41891e |
| 2026-12-14 14:32 | S0.4 | cnis-researcher | Vérifier le nouveau digest de Keycloak 26.8.2 (provenance, cause de la reconstruction, avis) | PASS | oui (recoupé : historique des tags quay, run de reconstruction, dernière release, 2 tickets CVE) | appliqué avec l'accord de l'humain : KEYCLOAK_IMAGE passé à `sha256:8671e6d0…` (26.8.2-5) | adb4e2105dece9c2c |
| 2026-12-14 14:35 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque, aucune commande journalisée | aucun | non | écarté (non utilisé) | a5b2ac2053aefb747 |
| 2026-12-14 14:45 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead | aucun | non | écarté (non utilisé) | a9f80072b97145623 |
| 2026-12-14 15:03 | S0.4 | cnis-security | Revue avant commit des changements non commités | **REFUS** : le hook d'audit perd des lignes et laisse des secrets en clair | oui (les 2 défauts élevés reproduits avec des valeurs factices, présents aussi dans HEAD) | commits non faits ; correctif à appliquer par l'humain | ad08c4e50af472d6e |
| 2026-12-14 | S0.4 | cnis-security | Seconde revue, correctif v1 installé | **REFUS** : commandes masquées en partie, secrets en clair | oui (reproduit : 11 échecs sur 20 cas) | commits non faits | ad08c4e50af472d6e |
| 2026-12-14 | S0.4 | cnis-security | Relecture de la v2 avant installation (hors dépôt) | **REFUS** : 4 défauts bloquants (règle JSON, clé PEM ×2, `TOKEN="$(…)"`) | partiellement (constats non reproduits) | v2 non proposée à l'installation ; choix de conception soumis à l'humain | ad08c4e50af472d6e |
| 2026-12-14 15:36 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a55d72768b6d3acb7 |
| 2026-12-14 16:02 | S0.4 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a6eeaaaf5b51493fe |
| 2026-12-14 | S0.4 | cnis-security | Revue du commit S0.4 seul (7 fichiers, hook exclu) | **PASS** ; les REFUS sur le hook restent | oui (champs du hook commité vérifiés) | commit S0.4 | ad08c4e50af472d6e |
| 2026-12-14 | S0.2 | cnis-security | Relecture de la v3 (pas de masquage partiel) avant installation | **PASS**, constats non bloquants | oui (20 OK et cas limites rejoués par cnis-lead sur la copie) | appliquée par l'humain ; limites ajoutées à l'ADR-0003 | ad08c4e50af472d6e |
| 2026-12-14 22:03 | S0.2 | inconnu | Origine non établie : non lancé par cnis-lead | aucun | non | écarté (non utilisé) | a0af2026a801fe6d2 |
| 2026-12-14 | S0.2 | cnis-security | Verdict final avant le commit S0.2 (7 fichiers) | **PASS**, 3 remarques info (espace perdue après `sh -c` dans un cas de test, mentions de « masquage » dans README et tests-pilotage) | oui | commit S0.2 ; remarques laissées ouvertes | ad08c4e50af472d6e |
| 2026-12-14 22:17 | S0.1 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | ae8accf93360bb1f3 |
| 2026-12-14 22:19 | S0.1 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a8b61098db4595315 |
| 2026-12-14 22:25 | S0.1 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a28f6c2720e96ce32 |
| 2026-12-14 23:03 | S0.1 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a2594119e10e8e410 |
| 2026-12-14 23:18 | S0.1 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a477e693e6f9011dc |
| 2026-12-14 23:21 | S0.1 | inconnu | Origine non établie : non lancé par cnis-lead, transcript absent du disque | aucun | non | écarté (non utilisé) | a1a2963369026f700 |
| 2026-12-14 23:27 | S0.1 | inconnu | Origine non établie : non lancé par cnis-lead | aucun | non | écarté (non utilisé) | aa004c02f1559902a |
