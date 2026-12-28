# egote_services_v2 — Hub Construction 4.0

## Présentation du Projet

`egote_services_v2` est la plateforme centrale de l'écosystème **Hub Construction 4.0**, unifiant la
gestion ERP/Workspace, le suivi de chantier (**Bat Track**), la comptabilité (**Compta4me**),
l'observabilité par graphe et la collaboration temps réel immersive (**Egote Live**). L'objectif est
de fournir une solution intégrée pour la gestion complète de projets du bâtiment, de l'estimation
initiale au jumeau numérique et à la maintenance.

### Vision

Centraliser et optimiser les flux de travail des acteurs du BTP (gestionnaires, conducteurs de
travaux, artisans, clients) à travers une approche modulaire et interconnectée.

---

## 🚀 Fonctionnalités Clés & Modules

- **Cockpit Mosaic Hub 4.0** : Tableau de bord modulaire et tactile avec reconnaissance gestuelle
  (Tap, Long Press pour mode édition/shake, Double Tap, Drag & Drop), retours haptiques synchronisés
  et persistance locale.
- **Bat Track (Chantiers)** : Pilotage des chantiers, des lots et des phases de construction.
- **Bridge Devis ➔ Chantier** : Triggers SQL automatisant la conversion d'un devis validé
  (`accepted`) en chantier actif.
- **Graph Engineering Observability** : Couche d'observabilité structurée en graphe de connaissances
  et DAG de lignée au-dessus de Talker pour tracer les événements et états critiques à travers tout
  l'écosystème.
- **Egote Live (Jumeau Numérique & 3D)** :
  - **Protocole Temps Réel** : Commandes et événements versionnés (`LiveCommand`, `LiveEvent`).
  - **Moteur WebSocket** : Synchronisation bidirectionnelle multi-utilisateurs.
  - **Sécurité RLS** : Politiques d'accès par espace et isolation stricte des données
    (`005_live_security_rls.sql`).
  - **IoT Edge & MQTT** : Télémétrie des capteurs locaux (Raspberry Pi).
  - **Live Simulation** : Espaces de test isolés avec règle absolue d'interdiction d'écriture
    directe sur le réel.
  - **Adaptateur Godot** : Traduction des paquets RPC pour synchronisation multi-moteur (Three.js &
    Godot).
- **Compta4me** : Gestion financière et suivi des marges chantiers.

---

## 🏗️ Architecture Technique

- **Framework** : Flutter (Material 3)
- **Gestion d'État** : Riverpod (`flutter_riverpod` + `riverpod_annotation`)
- **Navigation** : GoRouter (Architecture modulaire avec `AppModule`)
- **Backends** : 
  - **Supabase** : Base de données PostgreSQL, Authentification, Realtime et politiques RLS.
  - **Firebase** : Notifications push (FCM).
- **Qualité & Tests** : 93 tests unitaires et d'intégration validés (`flutter test`).

---

## 📊 État d'Avancement

| Module / Fonctionnalité                                       | Statut |
|:--------------------------------------------------------------|:------:|
| Authentification & Supabase Auth / MFA                        |   ✅   |
| Cockpit Mosaic Hub 4.0 (Haptique & Gestes)                    |   ✅   |
| Bat Track (Chantiers, Lots, Phases)                           |   ✅   |
| Devis & Bridge Automatique Devis ➔ Chantier                  |   ✅   |
| Graph Engineering Observability (DAG / Graphe)                |   ✅   |
| Egote Live (Epics 01 à 08 - WebSocket, MQTT, RLS, Sim, Godot) |   ✅   |
| Compta4me & Modules Ecosystème                                |   ✅   |
| Suite de Tests (93/93 validés)                                |   ✅   |

---

## 🛠️ Installation & Commandes

- **Analyse Statique** : `flutter analyze`
- **Exécution des Tests** : `flutter test`
- **Build Web** : `flutter build web`
- **Build Windows** : `flutter build windows`

---
*Hub Construction 4.0 — Écosystème Egote Services.*
