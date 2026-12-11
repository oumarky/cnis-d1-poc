#!/usr/bin/env bash
# Les lignes en échec de test arrivent en quarantaine et ne sont pas publiées en Gold
# GABARIT : à écrire quand la brique existe. Tant que ce n'est pas fait, le résultat est NON EXÉCUTÉ.
source "$(dirname "$0")/lib.sh"
skip "contrôle non encore écrit (requiert dbt, ClickHouse et le schéma quarantine)"
