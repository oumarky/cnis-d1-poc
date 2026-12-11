#!/usr/bin/env bash
# Alerte en moins de 2 min, sans doublon, avec statut pending_review
# GABARIT : à écrire quand la brique existe. Tant que ce n'est pas fait, le résultat est NON EXÉCUTÉ.
source "$(dirname "$0")/lib.sh"
skip "contrôle non encore écrit (requiert Dagster, alert_log et Mailpit)"
