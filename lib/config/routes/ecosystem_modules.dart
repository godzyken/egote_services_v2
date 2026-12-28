import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/chantier/chantier_module.dart';
import '../../features/compta/presentation/pages/compta_finance_screen.dart';
import '../../features/leads/presentation/pages/leads_screen.dart';
import '../../features/live/presentation/screens/live_world_screen.dart';
import 'app_module.dart';

/// Registry of all ecosystem modules for the Construction 4.0 Mosaic Hub
class EcosystemRegistry {
  static List<AppModule> get modules => [
    EgoteLiveModule(),
    ChantierModule(),
    LeadsModule(),
    ArtisansModule(),
    Compta4meModule(),
    SketchMyWishesModule(),
    AtelierModule(),
    OutilsModule(),
  ];
}

class LeadsModule extends AppModule {
  @override
  String get id => 'leads';

  @override
  String get name => 'Leads & Qualification';

  @override
  String get description =>
      'Gestion des leads BTP, qualification et attribution d’équipe';

  @override
  IconData get icon => Icons.trending_up;

  @override
  Color get accentColor => Colors.green;

  @override
  int get sortOrder => 2;

  @override
  bool get isPinnedByDefault => true;

  @override
  String get initialRoute => '/leads';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: '/leads',
      name: 'leads',
      builder: (context, state) => const LeadsScreen(),
    ),
  ];
}

class ArtisansModule extends AppModule {
  @override
  String get id => 'artisans';

  @override
  String get name => 'Artisans';

  @override
  String get description => 'Réseau, compétences et scoring artisans';

  @override
  IconData get icon => Icons.people_alt_outlined;

  @override
  Color get accentColor => Colors.purple;

  @override
  int get sortOrder => 3;

  @override
  bool get isPinnedByDefault => true;

  @override
  String get initialRoute => '/artisans';

  @override
  List<RouteBase> get routes => [];
}

class Compta4meModule extends AppModule {
  @override
  String get id => 'compta4me';

  @override
  String get name => 'Compta4me';

  @override
  String get description =>
      'Finances, facturation, trésorerie et marges chantiers';

  @override
  IconData get icon => Icons.receipt_long;

  @override
  Color get accentColor => Colors.teal;

  @override
  int get sortOrder => 4;

  @override
  bool get isPinnedByDefault => false;

  @override
  String get initialRoute => '/compta4me';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: '/compta4me',
      name: 'compta4me',
      builder: (context, state) => const ComptaFinanceScreen(),
    ),
  ];
}

class SketchMyWishesModule extends AppModule {
  @override
  String get id => 'sketch';

  @override
  String get name => 'SketchMyWishes';

  @override
  String get description => 'Esquisses 3D et visualisation des envies client';

  @override
  IconData get icon => Icons.brush;

  @override
  Color get accentColor => Colors.indigo;

  @override
  int get sortOrder => 5;

  @override
  bool get isPinnedByDefault => true;

  @override
  String get initialRoute => '/sketch';

  @override
  List<RouteBase> get routes => [];
}

class AtelierModule extends AppModule {
  @override
  String get id => 'atelier';

  @override
  String get name => 'Atelier';

  @override
  String get description => 'Catalogue de matériaux et ressources';

  @override
  IconData get icon => Icons.storefront;

  @override
  Color get accentColor => Colors.amber;

  @override
  int get sortOrder => 6;

  @override
  bool get isPinnedByDefault => false;

  @override
  String get initialRoute => '/atelier';

  @override
  List<RouteBase> get routes => [];
}

class OutilsModule extends AppModule {
  @override
  String get id => 'tools';

  @override
  String get name => 'Outils & Réglages';

  @override
  String get description => 'Paramètres du cockpit et connexions';

  @override
  IconData get icon => Icons.settings_outlined;

  @override
  Color get accentColor => Colors.blueGrey;

  @override
  int get sortOrder => 7;

  @override
  bool get isPinnedByDefault => false;

  @override
  String get initialRoute => '/settingsRoute';

  @override
  List<RouteBase> get routes => [];
}

class EgoteLiveModule extends AppModule {
  @override
  String get id => 'egote_live';

  @override
  String get name => 'Egote Live World';

  @override
  String get description =>
      'Collaboration temps réel, jumeau numérique et espace 3D';

  @override
  IconData get icon => Icons.hub;

  @override
  Color get accentColor => Colors.deepOrange;

  @override
  int get sortOrder => 1;

  @override
  bool get isPinnedByDefault => true;

  @override
  String get initialRoute => '/live-world';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: '/live-world',
      name: 'live_world',
      builder: (context, state) => const LiveWorldScreen(),
    ),
  ];
}
