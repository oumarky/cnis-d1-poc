---
name: cnis-dbt-clickhouse
description: Use when creating or modifying dbt models, tests or macros on ClickHouse for the CNIS D1 Bronze/Silver/Gold layers.
license: Apache-2.0
metadata:
  project: cnis-d1
  owner: equipe-data-cnis
---
# Conventions dbt-clickhouse CNIS
1. Couches : bronze_* (brut typé), silver_* (nettoyé, PSEUDONYMISÉ), gold_* (KPI agrégés).
2. Pseudonymisation : tout identifiant patient passe par la macro pseudonymize(col) (HMAC) dès Silver.
   La clé HMAC n'est JAMAIS lue ni écrite par l'agent : elle vient de l'environnement chiffré SOPS au runtime.
3. Moteurs : MergeTree ou ReplacingMergeTree ; ORDER BY explicite ; partition par mois si volume > 1 M lignes.
   Consulter la skill clickhouse-best-practices avant tout choix de moteur.
4. Tests obligatoires par modèle : not_null et unique sur les clés, accepted_values sur les codes,
   test de non-présence d'identifiant en clair en Silver et Gold (tests/assert_no_raw_identifiers.sql).
5. Échec de test => lignes en quarantaine (schéma quarantine) ; jamais de --full-refresh sans accord humain.
6. Exécution : dbt build --select <modèle>+ via dbt-mcp en mode CLI ; ne jamais activer les outils SQL du MCP.
7. Terminer par : modèles modifiés, tests ajoutés, résultat de dbt build (PASS ou FAIL).
