# ADR-0002 : épingler dbt-adapters et dagster-dbt
- Date : 2026-12-14   Statut : acceptée (accord de l'humain en session)
- Contexte : dbt-core 1.12.8 exige `dbt-adapters>=1.24.5,<2.0` et dbt-clickhouse 1.10.4 exige
  `dbt-adapters>=1.22.10,<1.25.0`. La plage commune est 1.24.5 à 1.24.6. Les versions antérieures à 1.24.6
  sont affectées par GHSA-m3xq-ccf5-9qf9 (gravité haute, injection SQL par les noms de colonnes).
- Décision : `DBT_ADAPTERS_VERSION=1.24.6` et `DAGSTER_DBT_VERSION=0.29.33` dans `versions.env`.
  dagster-dbt 0.29.33 exige `dagster==1.13.33` et accepte dbt-core 1.12.8.
- Alternatives rejetées :
  - ne rien épingler : le résultat dépendrait du résolveur, qui peut retenir 1.24.5, vulnérable ;
  - dbt-adapters 1.25.0 : incompatible avec dbt-clickhouse 1.10.4.
- Conséquences : dbt-adapters ne pourra monter en 1.25 qu'avec une version de dbt-clickhouse qui l'accepte.
  dagster et dagster-dbt se mettent à jour ensemble. dagster-dbt n'installe pas dbt-core par défaut :
  garder `dbt-core` épinglé. L'épinglage n'a d'effet que lorsque les fichiers d'installation
  (Dockerfile ou requirements, à créer) reprennent ces valeurs.
- Preuve : `make verify-versions` du 2026-12-14 : 20 OK, PASS ; `make check` sans échec (voir PROGRESS.md, S0.4).
  Contraintes lues sur PyPI par cnis-researcher (PASS) et recoupées par cnis-lead. Installation réelle testée le 2026-12-14 (Python 3.12.16) : `pip check` sans conflit ; l'exécution d'un projet dbt reste à tester.
  Commit : `step(S0.4)`.
