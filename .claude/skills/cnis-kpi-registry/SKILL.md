---
name: cnis-kpi-registry
description: Use when adding or changing a KPI definition, its YAML registry entry, its dbt model or its synthetic test data (Synthea, Faker) in CNIS D1.
license: Apache-2.0
metadata:
  project: cnis-d1
---
# Registre KPI CNIS
1. Source de vérité : kpi_registry/*.yml (id, libellé FR, numérateur, dénominateur, désagrégations, fréquence, seuils d'alerte, propriétaire, classification).
2. Chaque KPI : un modèle gold_kpi_<id>, des tests de bornes (0 <= taux <= 1) et un test de fraîcheur.
3. Seuil d'alerte : un asset check Dagster qui écrit dans alert_log avec le statut pending_review.
4. Données : 100 % synthétiques (Synthea, Faker), graine fixée ; aucun import de fichier non synthétique.
5. Toute modification de définition : incrément de version dans le YAML et note de changement.
