# Tasks

## Terminé
- [x] Initialisation du système d'agents .ai et documentation de la roadmap.
- [x] Création du schéma SQL de migration Supabase (`supabase/migrations/001_initial_schema.sql`).
- [x] Configuration Netlify (`netlify.toml` avec `command = "echo 'Build handled by GitHub Actions'"`) et Pipeline CI/CD GitHub Actions
  (`.github/workflows/ci.yml`).
- [x] Audit fonctionnel d'Egote Services (Hub) et définition du workflow de pont avec Emap Services (Devis validé ➔ Projet Egote Services).
- [x] Implémentation du trigger SQL Supabase (`supabase/migrations/002_devis_to_chantier_trigger.sql`) pour l'automatisation de la transformation Devis ➔ Chantier sans modifier les applications.
- [x] Intégration de Talker (`talker`, `talker_flutter`) et du `TalkerProviderObserver` pour le logging centralisé et le suivi Riverpod.
- [x] Implémentation du service de notifications multicanal en temps réel (`NotificationBridgeService`) et guide d'intégration e-mail Brevo/Supabase Edge Functions.
- [x] Résolution des erreurs de minification Web, sécurisation du chargement d'environnement
  (`Environment.load`) et des bases de données locales (`KeyValueDbHive`, `KeyValueDbPrefs`), et
  centralisation des logs via Talker.
- [x] Intégration des modules **Bat Track** et **Compta4me** (résolution `checkoutServiceProvider`,
  routage GoRouter et navigation Cockpit/Chantier).
- [x] Implémentation de la **Phase 4 : Graph Engineering Observability**
  (`lib/features/observability/`, entités Domain, `TalkerGraphSink`, `SupabaseGraphRepository`,
  fournisseurs Riverpod, migration SQL `003_graph_observability.sql`, et tests unitaires
  `graph_engineering_test.dart`).

## En cours

- [none] Toutes les phases majeures de la roadmap sont complétées avec succès.
