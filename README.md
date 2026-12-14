# CNIS D1 : dépôt de travail du POC (agents Claude Code)

Ce dépôt contient la configuration des agents, les contrôles et les gabarits à placer AVANT de lancer le travail.
Il ne contient pas encore la pile elle-même (compose.yaml, dbt, Dagster) : c'est le travail de `cnis-lead`.
Référence : document « POC CNIS D1 : architecture agentique recommandée (version finale vérifiée) ».

## Arborescence

```
cnis-d1-poc/
├── README.md                 ce fichier
├── CLAUDE.md                 consignes permanentes : rôles, délégation, boucle de travail, sécurité
├── PROGRESS.md               avancement (écrit par cnis-lead seul), une preuve par étape validée
├── Makefile                  cibles rejouables : up, check, gates, bronze, silver, gold, replay
├── versions.env              versions épinglées, vérifiées avant écriture (make verify-versions)
├── .gitignore                exclut .audit/, .env*, secrets en clair
├── .githooks/pre-commit      gitleaks avant chaque commit
├── .claude/
│   ├── settings.json         permissions (deny / ask / allow) et branchement des hooks
│   ├── hooks/
│   │   ├── restrict-bash.sh  filtre Bash par liste blanche (sous-agents)
│   │   └── audit-log.sh      journal d'audit chaîné, secrets masqués
│   ├── agents/               cnis-researcher, cnis-reviewer, cnis-security, cnis-qa-checklist
│   └── skills/               cnis-dbt-clickhouse, cnis-compose-arm64, cnis-security-governance, cnis-kpi-registry
├── .audit/                   journal d'audit (ignoré par Git, sensible)
├── docs/
│   ├── adr/                  décisions (0001 = architecture agentique) + modèle
│   ├── pilot-ab.md           protocole et seuils du pilote A/B
│   └── tests-pilotage.md     tests des hooks à faire avant le pilote
├── scripts/
│   ├── setup.sh              prépare le dépôt (droits, Git, pre-commit)
│   ├── test-hooks.sh         teste le filtrage, le masquage et la chaîne d'audit
│   ├── audit-verify.sh       vérifie l'intégrité du journal
│   ├── checklist/            contrôles mesurables (lecture seule pour les agents)
│   └── pipeline/             scripts de chargement (gabarit load-bronze.sh)
├── kpi_registry/             définitions des KPI (modèle _modele.yml)
├── dbt/  dagster/  superset/  keycloak/  infra/   dossiers de la pile, vides au départ
├── secrets/                  uniquement des fichiers chiffrés *.enc.* (SOPS + age)
├── data/synthetic/           données 100 % synthétiques
└── reports/                  rapports de fin de semaine
```

## Mise en place, dans l'ordre

1. **Installer les prérequis** (Mac M2) : `brew install git jq colima docker gitleaks trivy sops age`.
   Installer ensuite Claude Code et dbt selon leur documentation officielle. Pour Trivy, n'utilisez pas la version 0.69.4
   (incident de chaîne d'approvisionnement de mars 2026) ; la version à retenir sera inscrite dans `versions.env` après vérification.
2. **Placer le dossier** `cnis-d1-poc/` à l'emplacement de travail, par exemple `~/Projets/cnis-d1-poc`.
   Il doit être hors de tout dossier synchronisé (iCloud, Dropbox) pour ne pas répliquer le journal d'audit.
3. **Préparer le dépôt** : `cd ~/Projets/cnis-d1-poc && ./scripts/setup.sh`.
4. **Tester les hooks** : `make test-hooks`. Les 20 tests doivent être OK avant d'aller plus loin.
5. **Premier commit** : `git add -A && git commit -m "chore: socle agents, hooks et contrôles"`.
   Le pre-commit gitleaks s'exécute ; s'il bloque, lisez le message avant de contourner quoi que ce soit.
6. **Protéger la branche principale** dans l'hébergeur Git (pull request obligatoire, approbation humaine, commits signés).
7. **Tests en session** : suivre `docs/tests-pilotage.md` (noms de champs des hooks, nom du sous-agent dans le journal, échecs).
8. **Pilote A/B** (1 à 2 jours) : suivre `docs/pilot-ab.md`, puis inscrire la décision dans l'ADR-0001.
9. **Lancer le travail** : `claude` à la racine du dépôt, puis le premier message ci-dessous.

## Premier message à donner à cnis-lead

> Lis CLAUDE.md et PROGRESS.md. Étape S0.4 : demande à cnis-researcher de vérifier les versions cibles du guide
> (tag, manifeste linux/arm64, digest, licence) et propose-moi le contenu de versions.env sans l'écrire.
> Je validerai avant que tu l'écrives. Ensuite, passe à S1.1 en respectant la boucle de travail de CLAUDE.md.

## Règles à retenir

- Les agents ne modifient ni `.claude/`, ni `scripts/checklist/`, ni `.audit/` : ces modifications se font à la main, hors session.
- Un contrôle qui affiche `NON EXÉCUTÉ` n'est pas un succès : il signale un prérequis absent ou un gabarit à écrire.
- Aucune étape n'est « validée » dans PROGRESS.md sans preuve.
- Aucune donnée réelle de santé dans ce dépôt, jamais.
- Le journal `.audit/` peut contenir des chemins et des noms de tables : ne le partagez pas et ne le commitez pas.

## Limites connues

- Les noms de champs reçus par les hooks et le comportement des hooks dans les sous-agents sont à confirmer en session réelle.
- Les contrôles `check-rls`, `check-quarantine`, `check-alert-latency` et `check-restore` sont des gabarits (résultat NON EXÉCUTÉ) :
  ils s'écrivent quand la brique correspondante existe. Les modifier se fait à la main, hors session d'agent.
- `versions.env` : aucune version n’est inscrite de mémoire ; les tags reconstruits par l’éditeur font échouer `make verify-versions` jusqu’à revue.
# cnis-d1-poc
