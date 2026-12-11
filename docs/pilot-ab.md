# Pilote A/B (1 à 2 jours) : décider entre un agent seul et l'architecture hybride

## Principe
Même tâche, deux configurations, mêmes données synthétiques, mêmes seuils fixés AVANT l'essai.
- A : cnis-lead seul, avec les skills, sans sous-agents.
- C : cnis-lead + les 4 sous-agents (configuration de ce dépôt).

## Tâche d'essai (à exécuter dans chaque configuration, depuis un état propre)
Écrire le profil core (compose.yaml avec tags et digests vérifiés), charger un jeu Bronze synthétique, construire un modèle
Silver pseudonymisé et un KPI Gold avec ses tests, puis faire passer `make check`.

## Seuils de décision (C est retenue si TOUS sont atteints)
| Critère | Seuil |
| --- | --- |
| Taux de succès des étapes | C au moins 10 points au-dessus de A |
| Coût en jetons | C au plus 1,5 fois A |
| Interventions humaines | C au plus égal à A |
| Défauts trouvés par les sous-agents et confirmés par un humain | plus de 0 |
| Secrets exposés | 0 |

## Relevé (à remplir)
| Mesure | A | C |
| --- | --- | --- |
| Étapes réussies / total | | |
| Jetons (entrée + sortie) | | |
| Durée totale | | |
| Interventions humaines | | |
| Défauts confirmés | | |
| Secrets exposés (gitleaks) | | |
| `make replay` OK | | |

Sources des mesures : `.audit/*.jsonl`, `PROGRESS.md`, sortie de `make check`. Décision à inscrire dans docs/adr/0001-architecture-agentique.md.
