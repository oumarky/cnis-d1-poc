# ADR-0001 : Architecture agentique à écrivain unique
- Date : 2026-12-11   Statut : acceptée à titre provisoire (à confirmer ou corriger par le pilote A/B, docs/pilot-ab.md)
- Contexte : le POC CNIS D1 doit produire une pile de données reproductible. Plusieurs agents qui écrivent en parallèle
  risquent des changements incohérents ; un seul agent chargé de tout perd en indépendance de contrôle.
- Décision : une architecture hybride. L'agent principal `cnis-lead` est seul à écrire. Quatre sous-agents sans droit
  d'écriture : cnis-researcher (vérifier tags, digests, arm64, licences), cnis-reviewer (revue indépendante du diff),
  cnis-security (audit), cnis-qa-checklist (contrôles mesurables). Quatre skills CNIS portent les conventions.
- Alternatives rejetées : (A) un seul agent avec des skills, gardé comme référence du pilote ; (B) équipe d'agents qui écrivent
  en parallèle (coût en jetons plus élevé, conflits d'écriture, contrôle plus difficile).
- Conséquences : chaque commande réussie devient une cible du Makefile ; PROGRESS.md est tenu par cnis-lead seul ;
  les droits d'écriture sur .claude/, scripts/checklist/ et .audit/ sont refusés aux agents.
- Preuve : à compléter après le pilote A/B (seuils dans docs/pilot-ab.md).
