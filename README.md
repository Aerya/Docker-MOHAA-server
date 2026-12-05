# Docker-MOHAA-server

Serveur **Medal of Honor: Allied Assault — Reborn 1.12**, avec image Docker **AMD64 (x86-64)** publiée sur `ghcr.io/aerya/mohaa-server:latest`.

Cette version conserve Reborn et les fichiers du serveur historique, mais reconstruit leur environnement sur Debian 12 Bookworm, avec les bibliothèques i386 nécessaires. Elle ajoute un utilisateur sans privilèges (`10001:10001`), un contrôle de santé UDP, une configuration persistante, un arrêt transmis au serveur et une publication hebdomadaire pour renouveler les paquets système. La tâche cron et les permissions `777` ont été retirées. Une bibliothèque de compatibilité i386 redirige les anciens appels réseau Reborn vers les appels système directs modernes : le profil seccomp standard de Docker reste actif, sans mode privilégié ni désactivation des protections.

Basé sur le travail de [solipsist01](https://github.com/solipsist01/) et sur [l’ancienne image Aerya](https://hub.docker.com/r/aerya/mohaa-server-volume-enabled). Les fichiers historiques sont extraits de cette image, figée par digest dans le Dockerfile ; son ancien système Debian ne fait pas partie de l’image finale. Aucun téléchargement de binaire n’a lieu au démarrage. Les anciens fichiers partiels `mohaa_mini` et la tâche `copystuff`, devenus inutilisés, ont été retirés du dépôt.

## Installation avec Dockge-Enhanced

Créer une stack `mohaa` dans Dockge-Enhanced et utiliser [compose.yaml](compose.yaml). Préparer les dossiers de la stack sur l’hôte :

```sh
mkdir -p config stuff/main
sudo chown 10001:10001 config
```

L’image utilise les ports UDP `12203` et `12300`. La configuration initiale est créée dans `config/server.cfg` sans mot de passe RCON ; pour activer l’administration distante, définir un mot de passe personnel dans ce fichier. Redémarrer la stack après modification de la configuration.

Les maps et mods vont dans `stuff/main/` (par exemple `stuff/main/ma-map.pk3`). Ce dossier est monté en lecture seule et copié au démarrage puis toutes les 60 secondes dans le dossier du jeu. `STUFF_SYNC_INTERVAL=0` limite la copie au démarrage. `server.cfg` reste géré exclusivement par `/config` et les liens symboliques du dossier de mods sont ignorés. Les suppressions de mods nécessitent de recréer le conteneur ; aucun effacement automatique n’est effectué dans le jeu. Les mods déjà chargés peuvent nécessiter un changement de carte ou un redémarrage.

Ne pas monter de volume sur `/app` : cela masquerait les fichiers inclus dans l’image. Pour migrer l’ancienne image, conserver `config` et les mods sous `stuff/main/`, puis choisir la nouvelle image dans Dockge-Enhanced. Il n’y a plus de modification récursive des permissions des fichiers de l’hôte.

## Architectures

L’hôte doit être **AMD64** avec support des exécutables Linux i386. Le moteur historique et les modules Reborn inclus sont des binaires Intel 32 bits. Une image ARM64 ne peut pas les exécuter nativement : ce n’est pas une simple question de puissance. Aucune image ARM64 émulée n’est publiée.

[OpenMoHAA](https://github.com/openmoh/openmohaa) propose un moteur maintenu et des binaires ARM64 natifs ; ce serait une variante distincte, avec vérification des mods propres à Reborn. Les performances dépendent du processeur, du nombre de joueurs, des bots et des mods ; aucune capacité de joueurs sur ARM n’est annoncée sans mesure.

## Construction et vérification

```sh
docker buildx build --platform linux/amd64 --load -t mohaa:test .
```

Le workflow GitHub Actions construit l’image, lance le serveur sans capacités Linux, vérifie une véritable réponse UDP MOHAA `getstatus` (préfixe `FF FF FF FF 02`), l’utilisateur, la persistance de configuration après redémarrage et la copie des mods sans écrasement de configuration, puis publie sur GHCR. Une PR effectue la validation sans publication. La branche principale publie `latest` et un tag de commit ; un tag Git `vX.Y.Z` publie également la version. Les reconstructions hebdomadaires mettent à jour le système, pas le moteur Reborn historique.

Ancien article : [Serveur MOHAA Reborn en Docker](https://upandclear.org/2021/11/01/serveur-mohaa-reborn-en-docker/).
