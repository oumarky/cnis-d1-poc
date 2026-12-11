#!/usr/bin/env bash
# RLS Superset : 0 ligne hors périmètre pour chaque rôle (national, régional, district)
# GABARIT : à écrire quand la brique existe. Tant que ce n'est pas fait, le résultat est NON EXÉCUTÉ.
source "$(dirname "$0")/lib.sh"
skip "contrôle non encore écrit (requiert Superset, Keycloak et les rôles de test)"
