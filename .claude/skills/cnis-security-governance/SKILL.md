---
name: cnis-security-governance
description: Use when touching Keycloak realms, Superset RLS, classification levels, SOPS/age secrets, backups or audit logging in CNIS D1.
license: Apache-2.0
metadata:
  project: cnis-d1
---
# Gouvernance et sécurité CNIS
1. Classification : PUBLIC < INTERNAL < CONFIDENTIAL < SENSITIVE < HIGHLY SENSITIVE ; tout nouveau champ reçoit un niveau dans le registre.
2. Keycloak : modifications par export et import JSON du realm versionné dans Git ; kcadm.sh en lecture pour le diagnostic. Jamais de MCP Keycloak.
3. Superset RLS : une règle par rôle (national, régional, district) ; test automatique "0 fuite" après tout changement.
4. Secrets : l'agent ne lit jamais *.enc.*, .env*, secrets/**, ni les clés age. Il peut seulement citer leurs noms.
5. Sauvegardes chiffrées ; test de restauration chronométré (moins de 30 min) après tout changement de schéma.
6. Toute modification de ce périmètre exige l'approbation humaine explicite et une entrée ADR.
7. Règle clinique : aucun code ne relie un score ML à une action (alerte clinique, SMS) sans étape de validation humaine tracée dans alert_log.
