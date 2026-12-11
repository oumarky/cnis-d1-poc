#!/usr/bin/env bash
# Bibliothèque commune des contrôles. Convention de sortie :
#   ligne "RESULT: PASS|FAIL|NON EXÉCUTÉ | <mesure>"  ;  code 0 / 1 / 2.
# Un prérequis absent donne NON EXÉCUTÉ, jamais PASS.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
pass() { echo "RESULT: PASS | $*"; exit 0; }
fail() { echo "RESULT: FAIL | $*"; exit 1; }
skip() { echo "RESULT: NON EXÉCUTÉ | $*"; exit 2; }
need() { command -v "$1" >/dev/null 2>&1 || skip "outil manquant : $1"; }
need_file() { [ -e "$1" ] || skip "fichier manquant : $1"; }
