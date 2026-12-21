# Histoire et dialogues

- Toute nouvelle séquence narrative (dialogue, transmission radio, cinématique ou étape dirigée par l’histoire) doit respecter le réglage `GameSession.skip_story`, accessible dans les paramètres sous « Skip story ».
- Vérifier ce réglage avant d’ouvrir une séquence. S’il est actif, avancer directement à la suite jouable, appliquer les conséquences de progression prévues et éviter les attentes, sons narratifs ou actions obligatoires de la séquence ignorée.
- Les boutons Ville et Skins doivent rester disponibles lorsque « Skip story » est actif, selon les règles de navigation habituelles du jeu. Utiliser `GameSession.services_unlocked` pour ce contrôle.
- Vérifier le déroulement avec le réglage activé et désactivé, y compris après un changement de carte, un chargement de sauvegarde et une nouvelle partie.
