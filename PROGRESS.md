# PROGRESS

Fichier tenu par cnis-lead uniquement. Une étape n'est "validée" que si la colonne Preuve contient la sortie
d'un contrôle (`make check`, `make replay`) ou un lien vers l'ADR et le commit.

| ID | Étape | Statut | Preuve | Agent | Commit |
| --- | --- | --- | --- | --- | --- |
| S0.1 | Installer les prérequis et lancer `scripts/setup.sh` | à faire | | humain | |
| S0.2 | `make test-hooks` : 14 tests OK | à faire | | humain | |
| S0.3 | Test des hooks dans une vraie session (JSON brut, nom d'agent, échecs) : docs/tests-pilotage.md | à faire | | humain | |
| S0.4 | Renseigner `versions.env` via cnis-researcher (dont TRIVY_VERSION) | à faire | | cnis-lead | |
| S0.5 | Pilote A/B (1 à 2 jours) : docs/pilot-ab.md | à faire | | humain | |
| S1.1 | compose.yaml, profil core, healthchecks, limites mémoire | à faire | | cnis-lead | |
| S1.4 | Ingestion SeaweedFS puis Bronze (scripts/pipeline/load-bronze.sh) | à faire | | cnis-lead | |

## Dette
- (aucune)

## Interventions humaines
- (aucune)
