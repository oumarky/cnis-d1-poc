---
name: cnis-compose-arm64
description: Use when writing, editing or debugging docker-compose files, profiles or images for the CNIS D1 POC on Apple Silicon with Colima.
license: Apache-2.0
metadata:
  project: cnis-d1
---
# Règles Compose CNIS (Mac M2, Colima)
1. Profils : core, monitoring, governance, ml. Le profil core démarre seul en moins de 5 min.
2. Chaque image : tag exact ET digest (image: repo:tag@sha256:...). Vérifier le manifeste linux/arm64
   avant d'écrire le tag. Ne jamais inventer un tag : le demander au sous-agent cnis-researcher.
3. Limites mémoire explicites (mem_limit) ; budget du profil core documenté dans le README.
4. Healthcheck sur chaque service ; depends_on avec condition: service_healthy.
5. Secrets : uniquement par fichiers déchiffrés SOPS et age montés en secrets: ; aucune valeur en clair dans le YAML ni dans un .env commité.
6. Ports liés à 127.0.0.1 uniquement.
7. Après modification : docker compose --profile core config -q, puis up -d, puis mesure du temps jusqu'à healthy.
