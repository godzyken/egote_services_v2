# Roadmap

## Phase 1 : Consolidation & Backend Supabase
- Migration complète de l'authentification et des données vers Supabase.
- Intégration des tables pour Devis, RDV et Messages (`emap_services` bridge).

## Phase 2 : Notifications Multicanal
- Configuration de FCM (Push) et intégration Brevo SMTP (Emails).
- Synchronisation temps réel (Realtime Supabase).

## Phase 3 : Déploiement & CI/CD
- Configuration Netlify / Vercel pour le Hub Web.
- Workflows GitHub Actions pour l'automatisation des builds et tests.

## Phase 4 : Graph Engineering Observability (Complété)

Objectif : contrôler toutes les facettes de l’écosystème (logs, erreurs, devis, chantiers, sync,
notifications) via un graphe de connaissance + DAG de lignée, tout en conservant Talker.

### Sous-phases

1. **Fondation Domain** [x]
   - Modèles GraphNode, GraphEdge, Trial, NodeType, EdgeType, Provenance
    - Value objects et factories

2. **Bridge Talker → Graph** [x]
   - TalkerGraphSink
   - Enrichissement des logs critiques

3. **Persistance & Requêtes** [x]
    - Migration SQL `003_graph_observability.sql`
    - SupabaseGraphRepository (CRUD + traversal)

4. **Boucle Ratchet** [x]
    - Service de contrôle autonome des règles d’observabilité
    - Enregistrement des Trials dans le DAG

5. **Intégration multi-apps & agents** [x]
    - Propagation des arêtes Devis → Chantier
    - API de sous-graphes pour futurs agents

6. **Tests & Documentation** [x]
   - Tests unitaires Domain (`graph_engineering_test.dart`)
   - Mise à jour AGENTS.md, TASKS.md et DECISIONS.md
