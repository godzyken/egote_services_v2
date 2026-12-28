# EGOTE LIVE

## Dossier de référence pour les agents IA

**Produit :** Egote Services  
**Module :** Egote Live  
**Premier démonstrateur :** Live World  
**Version du document :** 0.2  
**Date :** Décembre 2026  
**Statut :** Base de travail à vérifier avec le dépôt et l'implémentation existante

---

# 0. Instructions destinées aux agents IA

Ce document constitue le contexte de référence produit, fonctionnel et technique pour les agents IA
qui participent à la conception, au développement, à la revue ou à la documentation d'Egote Live.

## 0.1 Règles de travail

1. **Lire avant d'agir.** Avant toute modification, examiner le dépôt, les fichiers de
   configuration, les conventions existantes, les versions des dépendances et les décisions déjà
   prises.
2. **Ne pas inventer l'existant.** Distinguer clairement ce qui est déjà implémenté, ce qui est
   prototypé, ce qui est planifié et ce qui reste à décider.
3. **Préserver l'écosystème Egote.** Egote Core reste la référence pour les identités,
   organisations, projets et données métier. Éviter de créer des référentiels concurrents.
4. **Respecter l'architecture cible sans sur-ingénierie.** Construire une tranche verticale
   démontrable avant d'ajouter des fonctionnalités avancées.
5. **Sécurité dès le départ.** Toute action reçue par WebSocket doit être authentifiée, autorisée et
   validée côté serveur. Les contrôles côté client ne sont jamais suffisants.
6. **Séparer réel et simulation.** Une simulation ne doit jamais écrire directement dans les données
   opérationnelles d'un chantier.
7. **Ne pas persister le bruit.** Les positions et signaux fréquents sont éphémères. Seules les
   modifications métier utiles et les événements d'audit nécessaires sont persistés.
8. **Contrats partagés.** Les clients Three.js, Godot et le serveur utilisent des modèles et un
   protocole versionnés, indépendants du moteur graphique.
9. **Pas de dépendance ajoutée sans justification.** Vérifier les solutions déjà présentes et
   expliquer le coût, le bénéfice et l'impact de toute nouvelle dépendance.
10. **Tests et preuves.** Toute fonctionnalité livrée doit inclure des tests pertinents, des
    critères d'acceptation vérifiables et une courte synthèse des limites connues.
11. **Petits changements cohérents.** Éviter les refactorisations massives sans demande explicite.
    Préserver la compatibilité avec l'application Egote existante.
12. **Aucune action destructive sans accord.** Ne pas supprimer de données, réécrire l'historique
    Git, modifier des secrets ou déployer en production sans autorisation explicite.

## 0.2 Format attendu des comptes rendus d'agents

Pour chaque tâche, fournir :

- **État initial constaté :** fichiers, modules et comportements réellement présents.
- **Objectif :** résultat attendu et périmètre couvert.
- **Décisions :** choix techniques et raisons.
- **Modifications :** fichiers créés ou modifiés.
- **Validation :** commandes exécutées, tests réussis/échoués et résultats observables.
- **Risques / limites :** points non traités, dette ou hypothèses.
- **Suite proposée :** prochaine tâche indépendante et ses dépendances.

Ne jamais déclarer une fonctionnalité terminée sur la seule base de code généré. Elle doit être
intégrée, exécutée et vérifiée.

## 0.3 Rôles d'agents suggérés

Ces rôles sont des responsabilités de travail, pas des services autonomes obligatoires. Un même
agent peut en couvrir plusieurs selon les moyens disponibles.

| Agent                  | Responsabilité                                       | Livrables attendus                        |
|------------------------|------------------------------------------------------|-------------------------------------------|
| Product Owner / AMOA   | Besoins, parcours, priorités, critères d'acceptation | User stories, règles métier, arbitrages   |
| Architecte logiciel    | Cohérence globale, contrats, découpage et décisions  | Schémas, ADR, modèles partagés            |
| Backend / Live Engine  | WebSocket, sessions, autorisations, événements       | API temps réel, tests serveur             |
| Frontend 3D / Three.js | Scène, avatars, interactions et rendu                | Client Live World                         |
| Data / Supabase        | Schéma, RLS, migrations et persistance               | Migrations, politiques, tests d'isolation |
| DevOps / Edge          | Docker, CI/CD, observabilité, Raspberry Pi           | Environnements reproductibles             |
| QA / Sécurité          | Tests fonctionnels, abus, isolation et charge        | Plans de test, rapports et preuves        |
| Documentation          | Guides, contrats, décisions et démonstration         | Documentation maintenue à jour            |

Un agent ne doit pas modifier seul un contrat partagé sans signaler l'impact aux autres rôles
concernés.

---

# 1. Vision produit et place dans Egote Services

Egote Live est le moteur de collaboration temps réel de l'écosystème Egote Services. Il relie les
personnes, les chantiers, les équipements, les représentations 3D et les environnements de
formation.

L'ambition d'Egote Services est de devenir un espace numérique de continuité pour les projets du
bâtiment : le client, l'artisan et les intervenants autorisés peuvent retrouver les informations
utiles avant, pendant et après les travaux.

Egote Live doit permettre à plusieurs utilisateurs de partager des environnements numériques dans
lesquels ils peuvent se déplacer, manipuler des objets, échanger des informations et interagir avec
des représentations de chantiers réels ou simulés.

## 1.1 Les cinq univers fonctionnels de l'écosystème

| Univers             | Rôle                                                                                                           |
|---------------------|----------------------------------------------------------------------------------------------------------------|
| **Egote Workspace** | ERP/CRM : clients, projets, devis, factures, planning, interventions, documents et suivi d'activité.           |
| **Egote Market**    | Place de marché de fournisseurs, matériaux, équipements, services, locations et produits associés aux projets. |
| **Egote Tuto'Live** | Tutoriels, vidéos, procédures terrain, documentation des équipements et assistance à distance.                 |
| **Egote Academy**   | Formations en direct, ateliers, scénarios pédagogiques, exercices et évaluations.                              |
| **Egote Live**      | Collaboration temps réel, espaces 3D, suivi de chantier, visualisation, jumeau numérique et simulation.        |

Egote Live est le moteur immersif et collaboratif. Il ne doit pas absorber les responsabilités de
l'ERP/CRM, du catalogue commercial ou du suivi pédagogique.

## 1.2 Continuité numérique d'un chantier

Chaque projet peut disposer d'un espace numérique regroupant, selon les droits :

- le client, l'artisan et les intervenants autorisés ;
- les devis, contrats, documents et factures ;
- les plans, photos, modèles 3D et observations ;
- les équipements installés et leurs caractéristiques ;
- les interventions, opérations et historiques utiles ;
- les notices, tutoriels et supports de formation associés.

Après la fin des travaux, le client doit pouvoir retrouver les informations utiles sur les
équipements installés et demander une intervention ou une maintenance.

Une fiche équipement pourra notamment contenir : marque, modèle, référence, numéro de série si
disponible, fiche technique, notices, photos, date et contexte d'installation, historique
d'interventions et recommandations d'entretien.

## 1.3 Types d'espaces

- **Private World :** environnement privé associé à un chantier ou à une organisation.
- **Community World :** environnement partagé pour la communauté, les échanges professionnels et les
  ressources communes.
- **Simulation World :** environnement pédagogique ou expérimental indépendant des données
  opérationnelles.

Les espaces privés, communautaires et pédagogiques utilisent un moteur de session commun, mais
conservent des règles d'accès, de visibilité et de persistance distinctes.

## 1.4 Trois modes de représentation

- **REAL :** informations et opérations liées au chantier réel.
- **DIGITAL_TWIN :** représentation numérique d'un bâtiment, de sa géométrie, de ses équipements et,
  à terme, de données physiques.
- **SIMULATION :** environnement de test ou de formation isolé des opérations réelles.

**Règle absolue :** une action issue d'une simulation ne modifie jamais directement un chantier
réel. Le transfert éventuel d'une proposition vers le réel passe par une commande métier distincte,
contrôlée et validée par une personne autorisée.

---

# 2. Premier démonstrateur : Live World

## 2.1 Objectif du MVP

Développer un monde virtuel 3D accessible depuis plusieurs appareils, permettant à plusieurs
utilisateurs de :

1. Se connecter avec leur identité Egote.
2. Rejoindre un espace virtuel auquel ils sont autorisés.
3. Voir les autres participants.
4. Se déplacer simultanément.
5. Sélectionner et manipuler des objets 3D.
6. Synchroniser les interactions en temps réel.
7. Retrouver l'état partagé après une déconnexion ou un redémarrage prévu.

## 2.2 Scène de démonstration

Le premier environnement représente une petite pièce technique de bâtiment comprenant par exemple :

- une pompe à chaleur ;
- un ballon d'eau chaude ;
- des canalisations ;
- des vannes ;
- un panneau de commande ;
- deux avatars au minimum.

Scénario : un artisan rejoint la pièce, un apprenti le rejoint ensuite. L'artisan montre un
équipement, sélectionne une vanne et modifie son état ou sa position. L'apprenti observe la même
interaction et peut, selon les permissions, agir à son tour.

La priorité est de démontrer la collaboration entre deux personnes autour d'un objet partagé. Ne pas
commencer par un bâtiment complet, un import BIM complexe ou une simulation physique avancée.

## 2.3 Hors périmètre du premier démonstrateur

- Import IFC complet.
- Jumeaux numériques de bâtiments réels.
- Reconstruction photogrammétrique.
- Vision artificielle.
- Agents IA intégrés au monde.
- Visioconférence et audio spatial.
- Réalité augmentée.
- Robotique ROS 2.
- Marketplace intégrée au monde 3D.
- Parcours de formation avec suivi pédagogique avancé.

Ces évolutions ne doivent pas retarder la validation du socle collaboratif.

---

# 3. Architecture générale

## 3.1 Architecture logique

```text
EGOTE SERVICES
│
├── EGOTE CORE
│   ├── Identités
│   ├── Organisations
│   ├── Utilisateurs
│   ├── Projets / Chantiers
│   └── Permissions métier
│
├── EGOTE LIVE
│   ├── Live Core
│   ├── Live World
│   ├── Live Simulation
│   └── Live Academy (usage pédagogique)
│
├── CLIENTS 3D
│   ├── Three.js / Web
│   └── Godot / Simulation avancée
│
├── LIVE ENGINE
│   ├── Authentication Gateway
│   ├── Room Manager
│   ├── Session Manager
│   ├── Presence Manager
│   ├── World State Manager
│   └── Event Router
│
└── INFRASTRUCTURE
    ├── Supabase / PostgreSQL
    ├── Node.js / WebSocket
    ├── MQTT / Mosquitto
    ├── Cloud Hosting
    └── Raspberry Pi / Edge Node
```

## 3.2 Principe fondamental

Le serveur est l'autorité sur les interactions métier et l'état partagé. Les moteurs 3D sont
responsables du rendu et des interactions utilisateur. Ils ne maintiennent pas chacun une vérité
métier concurrente.

Un objet possède un identifiant unique, des propriétés métier et un état spatial indépendant du
moteur graphique utilisé.

## 3.3 Stack technologique cible

| Couche              | Technologie      | Responsabilité                                          |
|---------------------|------------------|---------------------------------------------------------|
| Application métier  | Flutter          | Interface Egote existante                               |
| État applicatif     | Riverpod         | Gestion des états Flutter                               |
| Client 3D Web       | Three.js         | Visualisation interactive accessible dans le navigateur |
| Client 3D avancé    | Godot            | Simulation immersive dans une phase ultérieure          |
| Backend temps réel  | Node.js          | Gestion des connexions, espaces et événements           |
| Communication       | WebSocket        | Synchronisation bidirectionnelle                        |
| IoT                 | MQTT / Mosquitto | Communication avec les capteurs et passerelles          |
| Base de données     | PostgreSQL       | Persistance structurée                                  |
| Backend existant    | Supabase         | Authentification, données métier, stockage et RLS       |
| Infrastructure      | Docker           | Environnements reproductibles                           |
| CI/CD               | GitHub Actions   | Vérifications et automatisation                         |
| Infrastructure Edge | Raspberry Pi     | Expérimentation locale et passerelle IoT                |

Cette stack est une cible d'architecture, pas une affirmation que tous ces composants sont déjà
présents ou configurés dans le dépôt. Les agents doivent vérifier l'existant avant toute décision
d'intégration.

## 3.4 Stratégie Three.js / Godot

Three.js est le premier moteur développé pour Live World. Il s'intègre au Web et facilite l'accès
depuis ordinateurs et tablettes.

Godot sera intégré dans une phase ultérieure pour des simulations pédagogiques plus avancées.

Les deux moteurs partageront :

- le modèle logique des objets ;
- le système de coordonnées et les conventions d'unités ;
- les identifiants ;
- le protocole de commandes et d'événements ;
- les règles de synchronisation ;
- les informations de session et d'espace.

Chaque moteur possède son adaptateur, qui traduit les modèles et événements communs en actions
graphiques propres à son environnement. Three.js et Godot ne doivent pas communiquer directement
entre eux.

---

# 4. Architecture temps réel

## 4.1 Cycle de vie d'une interaction

1. L'utilisateur déclenche une action dans le client.
2. Le client transmet une **commande** au serveur.
3. Le serveur authentifie l'utilisateur.
4. Le serveur vérifie son appartenance à l'espace et ses permissions contextuelles.
5. Le serveur valide le format, les limites et la cohérence de la commande.
6. Le serveur applique la modification à l'état partagé si elle est autorisée.
7. Le serveur émet un **événement** vers les participants autorisés.
8. Les clients mettent à jour leur représentation graphique.

Le client ne doit jamais pouvoir imposer directement un état métier simplement en envoyant une
valeur.

## 4.2 Commandes et événements

Une commande exprime une intention et peut être acceptée ou refusée. Un événement décrit un fait
validé par le serveur.

Exemples de commandes :

- `world.object.move`
- `world.object.set_state`
- `space.join`
- `space.leave`

Exemples d'événements :

- `user.joined`
- `user.left`
- `user.moved`
- `world.object.moved`
- `world.object.state_changed`
- `session.started`

## 4.3 Classes de synchronisation

| Classe             | Exemples                                         | Traitement                                          |
|--------------------|--------------------------------------------------|-----------------------------------------------------|
| Présence           | arrivée, départ, statut connecté                 | Éphémère, durée de vie limitée                      |
| Mouvement          | position et orientation d'un avatar              | Haute fréquence, non persisté par défaut            |
| Objet partagé      | déplacement ou changement d'état d'un équipement | Validation serveur, persistance selon nature métier |
| Événement physique | valeur d'un capteur MQTT, alerte                 | Horodatage, validation et persistance selon besoin  |
| Assistance IA      | suggestion ou explication contextualisée         | Service distinct, jamais autorité métier par défaut |

## 4.4 Exemple de commande

```json
{
  "type": "world.object.move",
  "protocol_version": 1,
  "request_id": "req_8492",
  "space_id": "space_001",
  "object_id": "equipment_045",
  "payload": {
    "position": {
      "x": 2.4,
      "y": 0.0,
      "z": 1.2
    }
  }
}
```

## 4.5 Exemple d'événement

```json
{
  "event": "world.object.moved",
  "protocol_version": 1,
  "event_id": "evt_001",
  "space_id": "space_001",
  "object_id": "equipment_045",
  "version": 18,
  "actor_id": "user_001",
  "occurred_at": "2026-12-27T12:00:00Z",
  "payload": {
    "position": {
      "x": 2.4,
      "y": 0.0,
      "z": 1.2
    }
  }
}
```

Ces exemples sont illustratifs. Le contrat définitif doit être formalisé, validé et testé avant
d'être considéré comme stable.

## 4.6 Fiabilité du protocole

Prévoir progressivement :

- version de protocole ;
- `request_id` pour corréler une commande et sa réponse ;
- `event_id` unique ;
- `actor_id` défini côté serveur ;
- version de l'état ou de l'objet ;
- détection des doublons et idempotence des commandes adaptées ;
- rejet des versions incompatibles ;
- snapshot d'état pour l'arrivée et la reconnexion ;
- reprise après interruption réseau ;
- limites de taille, fréquence et débit des messages ;
- journalisation des erreurs et des actions sensibles.

Les mouvements fréquents peuvent être regroupés, échantillonnés ou limités. Ne pas transformer
chaque mise à jour de position en écriture PostgreSQL.

---

# 5. Modèle de données et gestion des espaces

## 5.1 Entités principales envisagées

| Entité            | Description                                                    |
|-------------------|----------------------------------------------------------------|
| User              | Identité utilisateur gérée par Egote Core / Supabase Auth      |
| Organization      | Organisation ou entreprise                                     |
| Membership        | Appartenance d'un utilisateur à une organisation               |
| Project           | Projet ou chantier                                             |
| ProjectMembership | Participation d'un utilisateur à un chantier                   |
| LiveSpace         | Espace virtuel                                                 |
| LiveSpaceMember   | Participation et permissions dans un espace                    |
| Role              | Rôle contextuel                                                |
| Permission        | Action autorisée                                               |
| Invitation        | Invitation limitée à un espace et éventuellement dans le temps |
| LiveSession       | Session active dans un espace                                  |
| World             | Définition d'un monde ou d'une scène                           |
| WorldObject       | Objet logique présent dans le monde                            |
| WorldState        | État persistant du monde ou de ses objets                      |
| LiveEvent         | Événement persistant utile à l'audit ou à la reconstruction    |

Cette liste est conceptuelle. Les agents doivent vérifier les tables et modèles existants et
réutiliser les entités Egote Core quand elles existent.

## 5.2 Rôles contextuels

Les permissions ne doivent pas être déduites d'un rôle global unique. Elles dépendent de l'identité,
de l'organisation, du projet, de l'espace et de la mission en cours.

Un même utilisateur peut être :

- administrateur de sa propre entreprise ;
- artisan intervenant dans le chantier d'un autre ;
- client dans un projet ;
- apprenant dans un espace Academy ;
- formateur dans un autre espace.

Une invitation peut être limitée à un espace, à certaines actions et à une période déterminée.

L'administration technique de la plateforme ne donne pas automatiquement accès aux documents privés
des clients. Un accès de support doit être justifié, limité, traçable et audité.

## 5.3 Typologie

```text
SPACE_TYPE
├── PRIVATE
├── COMMUNITY
└── SIMULATION

WORLD_MODE
├── REAL
├── DIGITAL_TWIN
└── SIMULATION
```

Les espaces privés peuvent être rattachés à un chantier ou à une organisation. Les espaces
communautaires suivent des règles explicites de publication et de participation. Les simulations
disposent de données isolées.

## 5.4 Autorisations

| Action                                | Client             | Artisan             | Formateur              | Administrateur plateforme |
|---------------------------------------|--------------------|---------------------|------------------------|---------------------------|
| Rejoindre un espace autorisé          | Oui                | Oui                 | Oui                    | Selon mission             |
| Se déplacer                           | Oui                | Oui                 | Oui                    | Oui si accès autorisé     |
| Manipuler des objets                  | Selon droits       | Selon droits métier | Selon scénario         | Selon mission             |
| Modifier les données du chantier réel | Non par défaut     | Selon délégation    | Non par défaut         | Non par défaut            |
| Créer une simulation                  | Selon offre/droits | Selon droits        | Oui dans son périmètre | Selon mission             |
| Inviter des participants              | Selon droits       | Selon droits        | Selon espace           | Selon mission             |
| Administrer un espace                 | Non par défaut     | Selon droits        | Selon espace           | Support contrôlé          |

Les rôles du tableau sont indicatifs. Le modèle d'autorisation final doit être fondé sur des
permissions atomiques et des règles contextuelles, pas sur ces seules étiquettes.

## 5.5 Sécurité des données

- Contrôle d'accès côté serveur pour chaque commande WebSocket.
- Vérification de l'appartenance à l'espace avant toute diffusion d'événement.
- Filtrage des événements par destinataire autorisé.
- Politiques PostgreSQL RLS pour les données persistantes accessibles via Supabase.
- Contrôle des accès aux fichiers et documents.
- Expiration et révocation des invitations.
- Journalisation des actions sensibles.
- Tests automatisés d'isolation entre deux espaces privés.
- Aucun secret privilégié Supabase dans un client Web ou mobile.

RLS et autorisation WebSocket sont complémentaires : RLS ne remplace pas le contrôle d'accès du
moteur temps réel.

---

# 6. Infrastructure et déploiement

## 6.1 Cloud

Le cloud héberge les responsabilités centrales :

- authentification et identité ;
- données métier et gestion des espaces ;
- API et services applicatifs ;
- stockage des documents ;
- moteur temps réel ;
- services IA futurs ;
- persistance des événements importants ;
- supervision et journalisation.

## 6.2 Raspberry Pi / Edge Node

Le Raspberry Pi est un nœud expérimental local, pas le serveur central de production.

Usages envisagés :

- broker MQTT Mosquitto ;
- serveur WebSocket de test si pertinent ;
- simulation de capteurs ;
- passerelle IoT ;
- tests de synchronisation locale ;
- tests de coupure et reprise réseau ;
- collecte ou relais de données de proximité.

Le choix des services exécutés sur le Pi doit être validé en fonction de ses ressources et du besoin
réel. La sécurité réseau et la gestion des secrets sont obligatoires, même en expérimentation.

## 6.3 Vue d'infrastructure cible

```text
CLIENTS WEB / FLUTTER / GODOT
          │
          ▼
     CLOUD GATEWAY
          │
          ├── EGOTE API
          ├── LIVE ENGINE (Node.js / WebSocket)
          ├── SUPABASE AUTH
          ├── POSTGRESQL / RLS
          └── STORAGE
                  │
                  ▼
             EDGE GATEWAY
                  │
                  ├── RASPBERRY PI
                  ├── MQTT / MOSQUITTO
                  └── CAPTEURS / ÉQUIPEMENTS
```

L'architecture devra pouvoir évoluer vers plusieurs instances du moteur temps réel et une gestion
distribuée des espaces. Redis ou un mécanisme équivalent pourra être évalué plus tard si les besoins
de distribution le justifient. Ne pas l'ajouter prématurément.

## 6.4 Environnements

Prévoir au minimum :

- développement local ;
- intégration / test ;
- démonstration ;
- production, uniquement lorsqu'elle sera autorisée et préparée.

Les variables et secrets doivent être séparés par environnement. Les agents ne doivent jamais
inscrire de clés ou tokens réels dans le dépôt.

---

# 7. Performance, disponibilité et observabilité

Objectifs initiaux à mesurer, et non garanties de performance :

| Indicateur                     | Cible initiale                                             |
|--------------------------------|------------------------------------------------------------|
| Participants simultanés        | 10 pour le démonstrateur                                   |
| Synchronisation des mouvements | 10 à 20 Hz selon le type de client et le réseau            |
| Latence réseau                 | Cible inférieure à 150 ms sur réseau adapté                |
| Reconnexion                    | Récupération de l'état autorisé                            |
| Persistance                    | Récupération après redémarrage pour les données persistées |
| Isolation                      | Aucun événement transmis à un espace non autorisé          |

Mesurer au minimum : connexions actives, latence, fréquence des messages, taille des messages,
erreurs d'autorisation, reconnexions, temps de chargement des snapshots et consommation CPU/mémoire.

Les positions des utilisateurs sont éphémères par défaut. Les modifications importantes des objets
sont persistées selon les règles métier. Les événements temporaires ne doivent pas surcharger
PostgreSQL.

---

# 8. Organisation indicative du dépôt

Structure proposée, à adapter après inspection du dépôt réel :

```text
egote_live/
├── apps/
│   ├── live_web/              # Client Web Three.js
│   └── live_godot/            # Client Godot futur
├── services/
│   ├── live_engine/           # Serveur Node.js / WebSocket
│   └── edge_gateway/          # Passerelle locale / IoT
├── packages/
│   ├── live_protocol/         # Contrats commandes / événements
│   ├── world_models/          # Modèles indépendants du moteur
│   └── live_client/           # Client de communication partagé
├── infrastructure/
│   ├── docker/
│   ├── raspberry_pi/
│   └── deployment/
├── documentation/
│   ├── architecture/
│   ├── api/
│   ├── decisions/
│   └── testing/
└── tests/
```

Ne pas déplacer ou renommer les dossiers existants uniquement pour faire correspondre cette
proposition. Préserver les conventions du dépôt et proposer un ADR si une réorganisation est
nécessaire.

---

# 9. Backlog de développement

Priorités : **P0** = nécessaire au MVP ; **P1** = évolution après démonstrateur ; **P2** = extension
ultérieure.

## EPIC 01 — Fondations du projet

**Priorité : P0**  
**Livrable :** socle technique reproductible.

- [ ] Inspecter le dépôt, les branches, les packages et les workflows existants.
- [ ] Documenter les versions de runtime et les conventions.
- [ ] Définir les frontières entre Egote Core et Egote Live.
- [ ] Organiser les packages sans casser l'existant.
- [ ] Définir le protocole de communication initial.
- [ ] Définir les modèles partagés indépendants des moteurs 3D.
- [ ] Préparer Docker pour les services concernés.
- [ ] Configurer ou adapter GitHub Actions.
- [ ] Préparer les environnements de développement et de test.
- [ ] Ajouter les instructions de démarrage et de validation.

## EPIC 02 — Live Core

**Priorité : P0**  
**Livrable :** plusieurs utilisateurs autorisés peuvent rejoindre un espace privé.

- [ ] Modèle LiveSpace.
- [ ] Gestion des membres d'un espace.
- [ ] Authentification via Supabase / Egote Core.
- [ ] Vérification des permissions contextuelles.
- [ ] Création et fermeture des sessions.
- [ ] Invitations limitées et révocables.
- [ ] Gestion de la présence.
- [ ] Gestion des déconnexions.
- [ ] Reconnexion et récupération de session.
- [ ] Isolation de deux espaces privés.

## EPIC 03 — Live Engine

**Priorité : P0**  
**Livrable :** moteur de synchronisation fonctionnel.

- [ ] Serveur WebSocket Node.js.
- [ ] Gestionnaire de connexions.
- [ ] Authentification de la connexion.
- [ ] Room Manager.
- [ ] Session Manager.
- [ ] Presence Manager.
- [ ] Event Router.
- [ ] World State Manager.
- [ ] Validation des commandes.
- [ ] Diffusion des événements aux seuls membres autorisés.
- [ ] Contrôle des versions.
- [ ] Gestion des doublons et idempotence adaptée.
- [ ] Snapshots et reprise d'état.
- [ ] Journalisation des erreurs et événements sensibles.
- [ ] Tests unitaires, d'intégration et de charge de base.

## EPIC 04 — Live World / Three.js

**Priorité : P0**  
**Livrable :** monde virtuel partagé accessible depuis plusieurs navigateurs.

- [ ] Initialisation de la scène 3D.
- [ ] Caméra et navigation.
- [ ] Chargement des objets depuis un modèle partagé.
- [ ] Identifiants stables des objets.
- [ ] Avatar utilisateur.
- [ ] Synchronisation des positions des avatars.
- [ ] Sélection des objets.
- [ ] Déplacement ou changement d'état d'un objet partagé.
- [ ] Réception et application des événements serveur.
- [ ] Interpolation des mouvements.
- [ ] Gestion des erreurs de connexion.
- [ ] Récupération de l'état après reconnexion.
- [ ] Interface de démonstration simple et compréhensible.

## EPIC 05 — Persistance et sécurité

**Priorité : P0**  
**Livrable :** environnement sécurisé et persistant.

- [ ] Définir les migrations des tables nécessaires.
- [ ] Définir les relations et contraintes d'intégrité.
- [ ] Tables ou modèles LiveSpace, LiveSession et LiveSpaceMember.
- [ ] Modèles WorldObject et WorldState.
- [ ] Modèle LiveEvent pour les événements qui doivent être conservés.
- [ ] Politiques RLS adaptées.
- [ ] Contrôle d'accès WebSocket indépendant et complémentaire.
- [ ] Expiration et révocation des invitations.
- [ ] Journalisation des actions sensibles.
- [ ] Tests d'accès autorisé et refusé.
- [ ] Tests d'isolation entre espaces.
- [ ] Politique de rétention des événements et journaux.

## EPIC 06 — Raspberry Pi / Edge Node

**Priorité : P1**  
**Livrable :** premier nœud local connecté.

- [ ] Vérifier le matériel et le système disponibles.
- [ ] Documenter l'installation du système.
- [ ] Déployer les services nécessaires via Docker si adapté.
- [ ] Installer et configurer Mosquitto.
- [ ] Définir les topics et contrats MQTT.
- [ ] Simuler des capteurs.
- [ ] Publier et consommer des événements.
- [ ] Connecter la passerelle au cloud de manière sécurisée.
- [ ] Ajouter une supervision minimale.
- [ ] Tester les interruptions réseau et la reprise.

## EPIC 07 — Live Simulation

**Priorité : P1**  
**Livrable :** environnement expérimental indépendant du chantier réel.

- [ ] Dupliquer un monde vers un espace de simulation.
- [ ] Garantir l'isolation des données simulées.
- [ ] Définir des scénarios prédéfinis.
- [ ] Simuler des mouvements et interactions.
- [ ] Simuler des capteurs.
- [ ] Comparer les états avant/après simulation.
- [ ] Exporter les résultats.
- [ ] Interdire toute écriture directe vers le chantier réel.

## EPIC 08 — Godot Adapter

**Priorité : P2**  
**Livrable :** deux moteurs 3D partageant le même environnement logique.

- [ ] Créer le client Godot.
- [ ] Implémenter le protocole WebSocket partagé.
- [ ] Authentifier le client.
- [ ] Charger un monde à partir des modèles communs.
- [ ] Adapter les objets logiques aux nœuds Godot.
- [ ] Synchroniser les participants.
- [ ] Synchroniser les interactions.
- [ ] Tester la compatibilité avec le client Three.js.

---

# 10. Ordre de réalisation recommandé

L'ordre ci-dessous vise une tranche verticale démontrable. La sécurité et les autorisations sont
intégrées dès les premières étapes, et non reportées à la fin.

| Phase | Objectif                                  | Résultat vérifiable                                             |
|-------|-------------------------------------------|-----------------------------------------------------------------|
| 0     | Audit de l'existant et cadrage            | Carte du dépôt, décisions confirmées, risques                   |
| 1     | Fondations + protocole + authentification | Environnement local reproductible et contrat documenté          |
| 2     | Live Core + Live Engine minimal           | Deux clients autorisés rejoignent le même espace                |
| 3     | Three.js : avatars et présence            | Deux utilisateurs se voient et se déplacent                     |
| 4     | Objet partagé + autorisation serveur      | Une action est synchronisée et une action interdite est rejetée |
| 5     | Persistance, snapshot et reconnexion      | L'état utile est restauré après reconnexion/redémarrage         |
| 6     | Isolation et stabilisation du MVP         | Deux espaces privés isolés, tests et démonstration              |
| 7     | Raspberry Pi + MQTT                       | Premier événement IoT injecté dans un espace de test            |
| 8     | Simulation                                | Monde pédagogique indépendant                                   |
| 9     | Godot                                     | Second client utilisant le même protocole                       |

---

# 11. Critères d'acceptation du MVP

Le MVP est démontré lorsque tous les points suivants sont vérifiés :

1. Deux utilisateurs peuvent se connecter simultanément.
2. Les utilisateurs voient leurs avatars respectifs.
3. Les utilisateurs peuvent se déplacer et voir les mouvements synchronisés.
4. Un utilisateur autorisé peut manipuler un objet partagé.
5. Les autres utilisateurs autorisés voient le changement.
6. Une commande non autorisée est rejetée côté serveur.
7. Un utilisateur peut se déconnecter et revenir.
8. L'état persistant utile est restauré après reconnexion.
9. Deux espaces privés restent isolés, y compris au niveau des événements WebSocket.
10. Le système peut être déployé dans un environnement de test reproductible.
11. Les tests essentiels sont automatisés et documentés.
12. Une courte vidéo permet de comprendre le fonctionnement sans explication technique préalable.

---

# 12. Décisions d'architecture à préserver

1. Un monde virtuel possède un état logique indépendant de son moteur graphique.
2. Le serveur est l'autorité sur les modifications métier et l'état partagé.
3. Les commandes et les événements sont deux concepts distincts.
4. Les données réelles et simulées sont strictement séparées.
5. Les permissions sont contrôlées côté serveur.
6. Les événements éphémères ne sont pas systématiquement persistés.
7. Three.js et Godot utilisent un protocole commun.
8. Le Raspberry Pi est une passerelle expérimentale et évolutive, pas le serveur central de
   production.
9. Egote Core reste le référentiel des identités et des données métier.
10. Les rôles et permissions sont contextuels.
11. Les événements ne sont diffusés qu'aux participants autorisés.
12. Chaque module doit pouvoir évoluer sans imposer une réécriture de l'écosystème.
13. Les fonctionnalités avancées ne doivent pas retarder la validation du premier démonstrateur.

---

# 13. Points à confirmer avant implémentation

Les agents doivent transformer ces points en décisions explicites (ADR) après audit du dépôt et, si
nécessaire, demander un arbitrage au responsable produit :

- Où Egote Live sera-t-il intégré dans le dépôt Egote existant : module, package ou dépôt séparé ?
- Quelle version de Node.js et quel framework WebSocket sont déjà utilisés ou recommandés par le
  dépôt ?
- Comment l'application Flutter transmet-elle l'identité et le jeton Supabase au client Live ?
- Le client Three.js sera-t-il intégré dans Flutter Web via une vue dédiée, un composant Web ou une
  application Web séparée ?
- Quel système de coordonnées, quelles unités et quelle convention d'orientation seront retenus ?
- Quels changements d'objets sont réellement persistants dans le MVP ?
- Quel format de snapshot et quelle stratégie de reprise seront utilisés ?
- Quel mécanisme de diffusion inter-instance sera nécessaire lorsque le moteur sera horizontalement
  répliqué ?
- Quelles données d'un chantier existant peuvent être exposées dans un LiveSpace et à quels rôles ?
- Quel niveau de disponibilité et quelle politique de rétention sont requis au-delà du
  démonstrateur ?

Ne pas bloquer le prototype sur les décisions qui ne sont pas nécessaires à la première tranche
verticale. En revanche, ne pas coder en dur une hypothèse structurante sans la documenter.

---

# 14. Première mission recommandée aux agents

Avant de développer les fonctionnalités, réaliser un **audit technique du dépôt Egote existant**.

Livrables de cette première mission :

1. Arborescence réelle et description des modules concernés.
2. Langages, frameworks, versions et commandes de build/test.
3. Intégration actuelle de Flutter, Riverpod et Supabase.
4. Modèles existants pour utilisateurs, organisations, projets et permissions.
5. Configuration actuelle de CI/CD et Docker, si présente.
6. Contraintes d'intégration d'un client Three.js.
7. Écarts entre l'existant et l'architecture cible de ce document.
8. Proposition de découpage en tickets techniques, avec dépendances et critères d'acceptation.
9. Liste des décisions nécessitant validation humaine.

**Interdiction de commencer par une réorganisation générale du dépôt.** L'audit doit d'abord établir
une trajectoire d'intégration minimale et sûre.

---

# 15. Vision finale

Egote Live devient le moteur de collaboration et de simulation qui relie les personnes, les
chantiers, les objets BIM, les équipements connectés et les environnements pédagogiques au sein
d'Egote Services.

Le premier objectif n'est pas de construire immédiatement un univers 3D immense. Il est de prouver
qu'un artisan et un apprenant peuvent se retrouver dans un même espace, comprendre le même
environnement, interagir avec les mêmes objets et conserver un historique fiable des actions utiles.

**Principe directeur : construire petit, partager correctement, sécuriser tôt, puis étendre
l'écosystème.**
