# ADR-0003 : ne pas recopier les commandes sensibles dans le journal d'audit
- Date : 2026-12-14   Statut : acceptée (choix de l'humain ; relue par cnis-security, appliquée par l'humain)
- Contexte : le hook du commit ff0c9dd perd certaines lignes (`password="…"`) et laisse des noms composés en clair.
  Deux versions à masquage partiel ont été refusées par cnis-security : pour découper un secret dans une commande
  shell, il faut deviner son début et sa fin, et chaque règle ajoutée effaçait des commandes ou laissait des secrets.
- Décision : aucun masquage partiel. Si le texte contient un motif sensible, le champ `cmd` devient
  `[commande sensible non recopiée] sha256=…`. Sinon la commande est recopiée à l'identique.
- Alternatives rejetées :
  - masquer la seule valeur (versions 1 et 2) : effacements et fuites selon les guillemets ;
  - ne rien journaliser pour une commande sensible : perte de trace.
- Conséquences :
  - le texte d'une commande sensible n'est plus lisible, même pour un simple `grep password` ou `max_tokens` ;
  - une commande peut être cachée en y ajoutant un mot sensible ; la ligne le signale, sans révéler le contenu ;
  - un secret sans motif reconnu reste en clair (ex. `-pX`, `password` construit par variables, `-s value=x`) ;
  - l'empreinte d'une commande contenant un secret faible peut être devinée par essais : le journal reste sensible ;
  - formes courantes encore recopiées en clair : `openssl -pass pass:x`, `redis-cli -a x`,
    `mc alias set nom url clé valeur`, `curl -uadmin:x`, `FERNET_KEY=x`, `DB_PW=x`, `curl -b session=x` ;
  - une entrée qui n'est pas du JSON valide ne laisse aucune trace ; la ligne de repli (entrée illisible) ne garde
    ni `agent_id`, ni session, ni empreinte ;
  - en mode débogage (`AUDIT_DEBUG=1`), un secret sans motif reconnu reste en clair, y compris dans les sorties ;
  - les tests ne couvrent pas chaque motif isolément (`bearer`, `cookie`, `sk-`, `AKIA`, JWT…) ;
  - l'empreinte porte sur la commande sans ses retours à la ligne finaux ;
  - la troncature du journal reste non détectée.
- Preuve : `make test-hooks` sur le hook installé : 20 OK ; `make check` sans échec (PROGRESS.md, S0.2).
