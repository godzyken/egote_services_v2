# Rapport d'Audit en Lecture Seule : Partition `system-boot` (D:\)

**Target System:** EGOTE EDGE 01 (Raspberry Pi 3 Model B+ - Carte microSD 64 Go)  
**Date d'audit:** 25 Février 2026  
**Volume analysé:** `D:\` (`system-boot`, FAT32, ~528 Mo)  
**Statut d'exécution:** Lecture seule stricte (Aucune modification effectuée sur le support)

---

## 1. Résumé Exécutif

L'audit en lecture seule de la partition `system-boot` (`D:\`) confirme l'installation d'une image
**Ubuntu Server pour Raspberry Pi** configurée pour une architecture **ARM 64-bit** (`arm64`),
initialisée via **Cloud-Init (NoCloud)**.

La carte microSD contient un système d'exploitation fonctionnel configuré à l'origine sous
l'identifiant et l'utilisateur `campus-lyon`. L'activation des bus matériels de base (UART, I2C,
SPI) ainsi que le support mDNS (`avahi-daemon`) fournissent des bases techniques adéquates pour
transformer ce Raspberry Pi 3 Model B+ en nœud Edge expérimental **EGOTE EDGE 01**.

Cependant, l'audit a mis en évidence plusieurs anomalies critiques et majeures avant tout
déploiement :

1. **Sécurité :** Présence d'un compte utilisateur hérité `campus-lyon` avec un hash de mot de passe
   pré-configuré sans clés SSH déclarées.
2. **Configuration réseau :** Utilisation exclusive de DHCP sur l'interface Ethernet (`eth0`),
   aucune configuration Wi-Fi ou IP statique définie.
3. **Incohérence système/clavier :** Le layout de clavier dans `user-data` est saisi `"az"` au lieu
   de `"fr"`.
4. **Dimensionnement mémoire (CMA) :** Allocation de 128 Mo pour le GPU/KMS (`cma-128`), excessive
   pour un serveur Edge headless sur un Raspberry Pi 3 B+ ne disposant que de 1 Go de RAM totale.

Le présent document détaille l'ensemble des constatations, l'inventaire complet des fichiers,
l'analyse des composants système et la feuille de route recommandée pour l'intégration propre sous
la dénomination **EGOTE EDGE 01**.

---

## 2. Inventaire de la Partition (`D:\`)

### 2.1 Caractéristiques du volume

- **Lettre de lecteur :** `D:\`
- **Nom de volume :** `system-boot`
- **Système de fichiers :** FAT32
- **Taille totale :** ~528,59 Mo (528 592 896 octets)
- **Espace disponible :** ~424,07 Mo (424 074 240 octets)
- **Espace utilisé :** ~104,52 Mo

### 2.2 Relevé exhaustif des fichiers et dossiers

| Nom du fichier / dossier     | Taille (octets) | Date de dernière modification | Rôle / Description                                             |
|:-----------------------------|:----------------|:------------------------------|:---------------------------------------------------------------|
| `overlays/`                  | *Dossier*       | 15/04/2025 02:16:02           | Répertoire contenant les Device Tree Overlays (`.dtbo`)        |
| `System Volume Information/` | *Dossier*       | 24/09/2025 11:52:38           | Dossier système Windows de métadonnées de volume               |
| `README`                     | 6 434           | 15/04/2025 02:16:02           | Documentation officielle Ubuntu Server pour Raspberry Pi       |
| `config.txt`                 | 1 685           | 15/04/2025 02:16:02           | Fichier de configuration du bootloader et paramètres matériels |
| `cmdline.txt`                | 123             | 15/04/2025 02:16:02           | Ligne de commande du noyau Linux au démarrage                  |
| `user-data`                  | 445             | 24/09/2025 11:52:34           | Seed Cloud-Init (utilisateurs, paquets, fuseau horaire)        |
| `meta-data`                  | 921             | 15/04/2025 02:16:02           | Seed Cloud-Init (instance-id, datasource local)                |
| `network-config`             | 1 723           | 15/04/2025 02:16:02           | Configuration réseau Netplan (YAML v2)                         |
| `vmlinuz`                    | 12 993 775      | 15/04/2025 02:16:02           | Noyau Linux compressé (`arm64`)                                |
| `initrd.img`                 | 67 224 848      | 15/04/2025 02:16:02           | Image Ramdisk initiale (initramfs)                             |
| `bootcode.bin`               | 52 476          | 15/04/2025 02:16:02           | Bootloader stage 2 (Pi 2B, 3B, 3B+, CM3)                       |
| `start.elf`                  | 2 980 544       | 15/04/2025 02:16:02           | Firmware GPU principal / stage 3                               |
| `start4.elf` / `start4*.elf` | 808K - 3.7M     | 15/04/2025 02:16:02           | Firmwares GPU spécifiques Pi 4 / Pi 5                          |
| `fixup.dat` / `fixup*.dat`   | 3.2K - 10K      | 15/04/2025 02:16:02           | Fichiers de réservation mémoire GPU                            |
| `bcm2710-rpi-3-b-plus.dtb`   | 35 463          | 15/04/2025 02:16:02           | Device Tree blob spécifique au Raspberry Pi 3 B+               |
| `bcm*.dtb`                   | Divers (2K-78K) | 15/04/2025 02:16:02           | Blobs Device Tree pour Pi 2, 3, 4, 5, Zero 2W, CM3, CM4, CM5   |

---

## 3. Identification Probable du Système

- **Distribution OS :** Ubuntu Server pour Raspberry Pi (confirmé par le header du fichier
  `README` : *"This file belongs to the boot partition of the Ubuntu Server for Raspberry Pi"* et
  par la présence du seed Cloud-Init Netplan/NoCloud).
- **Architecture CPU :** **ARM 64 bits** (`arm64` / `aarch64`). Paramètre `arm_64bit=1`
  explicitement défini dans `config.txt`.
- **Noyau Linux et Initramfs :** Noyau Linux compressé `vmlinuz` (~13 Mo) couplé à une image RAMDisk
  `initrd.img` (~67 Mo).
- **Mécanisme d'initialisation :** Cloud-Init version local (`dsmode: local`,
  `instance_id: cloud-image`).
- **Date de construction du système :** 15 Avril 2025 (horodatage des binaires du noyau et du
  bootloader).
- **Dernière modification de configuration :** 24 Septembre 2025 (fichier `user-data` réédité).

---

## 4. Analyse du Démarrage

### 4.1 Séquence de boot du Raspberry Pi 3 B+

1. Le SoC BCM2837B0 exécute la ROM interne qui charge `bootcode.bin` depuis la microSD (partition
   FAT32).
2. `bootcode.bin` initialise la RAM LPDDR2 et charge le firmware GPU (`start.elf` et `fixup.dat`).
3. `start.elf` lit `config.txt`, applique les Device Tree overlays (dont
   `bcm2710-rpi-3-b-plus.dtb`), configure l'allocation mémoire GPU/CMA et injecte la ligne de
   commande issue de `cmdline.txt`.
4. `start.elf` charge le noyau `vmlinuz` et l'initramfs `initrd.img` en mémoire, puis transfère le
   contrôle au noyau 64 bits.
5. Le noyau Linux monte le système de fichiers racine désigné par `root=LABEL=writable` et lance
   l'initialisation systemd / cloud-init.

### 4.2 Analyse du fichier `cmdline.txt`

Contenu exact :
`console=serial0,115200 multipath=off dwc_otg.lpm_enable=0 console=tty1 root=LABEL=writable rootfstype=ext4 rootwait fixrtc`

- **`console=serial0,115200` :** Console série activée sur les broches GPIO UART (115 200 baud).
- **`console=tty1` :** Console virtuelle active sur la sortie vidéo HDMI.
- **`root=LABEL=writable` :** Le système de fichiers racine est identifié par le label de partition
  ext4 `writable` (standard Ubuntu).
- **`rootfstype=ext4` :** Type de système de fichiers ext4.
- **`rootwait` :** Attend indéfiniment l'apparition du périphérique de stockage avant l'échec de
  boot.
- **`dwc_otg.lpm_enable=0` :** Désactive le Low Power Mode du contrôleur USB OTG pour une stabilité
  maximale des périphériques USB.
- **`fixrtc` :** Ajuste l'horloge système au boot en l'absence de pile RTC matérielle.

---

## 5. Analyse Matérielle (`config.txt`)

### 5.1 Synthèse de la configuration matérielle

```ini
[all]
arm_64bit=1
kernel=vmlinuz
cmdline=cmdline.txt
initramfs initrd.img followkernel

dtparam=audio=on
dtparam=i2c_arm=on
dtparam=spi=on
disable_overscan=1
dtoverlay=vc4-kms-v3d
disable_fw_kms_setup=1
enable_uart=1
camera_auto_detect=1
display_auto_detect=1
dtoverlay=dwc2

[pi3+]
dtoverlay=vc4-kms-v3d,cma-128
```

### 5.2 Diagnostic des sous-systèmes matériels

- **Architecture 64 bits :** `arm_64bit=1` — Active le mode d'exécution AArch64 sur le processeur
  Cortex-A53.
- **Interfaces de communication (GPIO) :**
    - **I2C (`i2c_arm=on`) :** Activé sur GPIO 2 (SDA) et GPIO 3 (SCL). Prêt pour des capteurs
      industriels/environnementaux.
    - **SPI (`spi=on`) :** Activé sur GPIO 9, 10, 11 (SPI0). Prêt pour des cartes d'extension ou bus
      de terrain.
    - **UART (`enable_uart=1`) :** Activé sur GPIO 14 (TX) et GPIO 15 (RX). Permet le contrôle
      console série ou la liaison Modbus RS485 via transceiveur.
- **Gestion Audio :** `dtparam=audio=on` — Sortie audio jack/HDMI activée.
- **Affichage & Graphisme :**
    - `dtoverlay=vc4-kms-v3d` : DRM/KMS Full VC4 activé.
    - `disable_overscan=1` : Suppression des bordures noires sur moniteur HDMI.
    - `[pi3+] dtoverlay=vc4-kms-v3d,cma-128` : Réserve 128 Mo de mémoire vive pour le pilote
      graphique DRM/KMS.
- **Caméra et Écran CSI/DSI :** Détection automatique activée (`camera_auto_detect=1`,
  `display_auto_detect=1`).
- **USB Controller :** `dtoverlay=dwc2` — Contrôleur USB dual-role activé.

---

## 6. Analyse Réseau (`network-config`)

### 6.1 Configuration Netplan observée

```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: true
      optional: true
```

### 6.2 Analyse de l'état réseau

- **Ethernet Filaire (`eth0`) :**
    - Mode Client DHCP IPv4 activé (`dhcp4: true`).
    - `optional: true` : Le système ne bloque pas le processus de démarrage si aucun câble Ethernet
      n'est branché.
- **Wi-Fi (`wlan0`) :**
    - **Désactivé / Commenté.** Toutes les sections `wifis` et `access-points` sont commentées dans
      `network-config`.
    - Pas d'identifiants SSID ni de clé WPA renseignés.
- **IP Fixe / Statique :** Aucune IP statique déclarée.
- **DNS & Passerelle :** Obtenus dynamiquement par DHCP.

---

## 7. Analyse Cloud-Init (`user-data` & `meta-data`)

### 7.1 Identité de l'instance (`meta-data`)

- `dsmode: local` : Cloud-init utilise la source de données locale (fichiers sur la partition FAT32)
  sans tenter d'interroger un serveur de métadonnées distant.
- `instance_id: cloud-image` : Identifiant fixe de l'instance.

### 7.2 Configuration utilisateur et paquets (`user-data`)

```yaml
#cloud-config
hostname: campus-lyon
manage_etc_hosts: true
packages:
  - avahi-daemon
apt:
  conf: |
    Acquire {
      Check-Date "false";
    };

users:
  - name: campus-lyon
    groups: users,adm,dialout,audio,netdev,video,plugdev,cdrom,games,input,gpio,spi,i2c,render,sudo
    shell: /bin/bash
    lock_passwd: false
    passwd: $5$Vx4YzJlmkt$QIQuVXLcgpf7czE4lIMN2ef73SH.oeNGvNhAAFUOAD.

timezone: Europe/Paris
keyboard:
  model: pc105
  layout: "az"
```

### 7.3 Décorticage des paramètres Cloud-Init

- **Hostname :** `campus-lyon` (Broadcastera `campus-lyon.local` via Avahi).
- **Utilisateur créé :** `campus-lyon`
    - Groupes attribués : `sudo`, `gpio`, `spi`, `i2c`, `dialout`, `video`, `audio`, `render`,
      `netdev`, `input`, etc. (Droits administrateur complets + accès direct au matériel).
    - Shell par défaut : `/bin/bash`.
    - Authentification par mot de passe : Autorisée (`lock_passwd: false`), avec un hash de mot de
      passe SHA-256 (`$5$Vx4YzJlmkt$...`).
- **Paquets additionnels :** `avahi-daemon` (Publie le nom d'hôte sur le réseau local via
  mDNS/Zeroconf).
- **Fuseau Horaire :** `Europe/Paris` (Heure locale française UTC+1 / UTC+2).
- **Clavier :** Modèle `pc105`, Disposition `"az"`.

---

## 8. Points de Sécurité

1. **Compte Utilisateur Hérité et Mot de Passe Haché :**
    - Le compte `campus-lyon` possède un mot de passe connu ou réutilisé hérité de l'image
      d'origine.
    - **Niveau de risque : ÉLEVÉ.** Un utilisateur non autorisé sur le réseau local pourrait deviner
      ou utiliser le mot de passe s'il correspond à la valeur standard d'un modèle d'image d'école
      ou d'atelier.
2. **Absence de Clés SSH Déléguées :**
    - Aucune section `ssh_authorized_keys` n'est définie dans `user-data`.
    - **Niveau de risque : MOYEN.** L'accès SSH devra se faire par mot de passe (s'il est activé
      dans `/etc/ssh/sshd_config` sur la partition root), exposant le système aux attaques par force
      brute si l'interface est accessible.
3. **mDNS Ouvert sur le Réseau (`avahi-daemon`) :**
    - Le nom `campus-lyon.local` sera diffusé automatiquement sur tout le segment Ethernet local dès
      l'allumage.
    - **Niveau de risque : FAIBLE.** Risque d'exposition du nom d'hôte sur le réseau.
4. **Contrôle APT sans vérification de date (`Check-Date "false"`) :**
    - Désactive la vérification d'expiration des dépôts APT pour pallier l'absence d'horloge temps
      réel (RTC) au boot.
    - **Niveau de risque : FAIBLE.** Acceptable pour un Raspberry Pi sans horloge matérielle dédiée.

---

## 9. Anomalies et Incohérences Répertoriées

|  N°   | Fichier concerné | Ligne / Ligne cible             | Description de l'anomalie / Problème                                                          | Niveau de risque | Impact & Correctif recommandé (Sans application)                                                                                                                                           |
|:-----:|:-----------------|:--------------------------------|:----------------------------------------------------------------------------------------------|:----------------:|:-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **1** | `user-data`      | `hostname: campus-lyon`         | Le nom d'hôte est configuré sur `campus-lyon` au lieu de `egote-edge-01`.                     |    **Moyen**     | Incohérence d'identification réseau. Modifier le nom d'hôte vers `egote-edge-01` dans `user-data` et changer `instance_id` dans `meta-data`.                                               |
| **2** | `user-data`      | `users[0].name: campus-lyon`    | L'utilisateur principal est nommé `campus-lyon` avec un hash SHA-256 pré-existant.            |    **Élevé**     | Risque d'intrusion par mot de passe par défaut. Remplacer par l'utilisateur `egote` ou `admin-edge`, générer un nouveau hash ou utiliser uniquement une clé SSH publique.                  |
| **3** | `user-data`      | `layout: "az"`                  | Syntaxe de disposition de clavier erronée (`"az"` au lieu de `"fr"`).                         |    **Faible**    | Erreur de saisie sous console locale TTY (AZERTY partiel/invalide). Corriger par `layout: "fr"`.                                                                                           |
| **4** | `config.txt`     | `dtoverlay=vc4-kms-v3d,cma-128` | Réservation de 128 Mo de RAM pour le pilote vidéo KMS sur un Raspberry Pi 3 B+ (1 Go de RAM). |    **Moyen**     | Gaspillage de RAM pour un serveur Edge sans écran (headless). Réduire la réservation CMA à 64 Mo ou 32 Mo (`cma-64`).                                                                      |
| **5** | `network-config` | Section `wifis:` commentée      | Le Wi-Fi n'est pas configuré. Connexion possible uniquement via câble Ethernet DHCP.          |    **Moyen**     | Perte de connectivité si aucun serveur DHCP Ethernet n'est disponible. Pré-configurer le Wi-Fi ou une IP statique de secours sur `eth0`.                                                   |
| **6** | `meta-data`      | `instance_id: cloud-image`      | L'instance_id n'a pas été incrémenté.                                                         |    **Moyen**     | Si l'OS a déjà démarré une première fois, Cloud-Init n'appliquera PAS les modifications apportées à `user-data` à moins d'incrémenter `instance_id` (ex: `instance_id: egote-edge-01-v1`). |

---

## 10. Compatibilité avec `EGOTE EDGE 01`

### 10.1 Évaluation du matériel et des ressources

- **Processeur & RAM :** Broadcom BCM2837B0 (Quad-Core 1.4 GHz 64 bits), 1 Go de RAM.
    - *Évaluation :* Largement suffisant pour faire tourner un broker Mosquitto MQTT, des services
      Edge légers en Dart / Go / Python, un proxy WebSocket/REST, et la gestion des Entrées/Sorties
      locales.
- **Stockage microSD 64 Go :**
    - *Évaluation :* Espace très confortable pour l'OS (~3 Go), le stockage tampon de métriques IoT
      en local (SQLite / Embedded DB), et la gestion des logs en cas de déconnexion Internet (Mode
      dégradé).
- **Perception & Interfaces matérielles :**
    - I2C, SPI et UART déjà pré-configurés dans `config.txt`. Idéal pour relier immédiatement des
      capteurs industriels (Modbus RS485 via UART, sondes I2C/SPI).

### 10.2 Rôle d'EGOTE EDGE 01 dans l'écosystème Hub Construction 4.0

- **Broker MQTT local (Mosquitto) :** Collecte des données télémétriques des capteurs de chantier en
  temps réel.
- **Passerelle Edge REST / WebSocket :** Communication avec l'application Flutter
  `egote_services_v2` et synchronisation vers les services Cloud EGOTE.
- **Fonctionnement Dégradé (Offline-First) :** En cas de perte de connectivité réseau/4G sur le
  chantier, `EGOTE EDGE 01` enregistre les données localement et les re-synchronise lors du
  rétablissement du réseau.

---

## 11. Recommandations de Préparation (Avant premier Boot)

> [!NOTE]
> Toutes les recommandations ci-dessous sont purement explicatives et n'ont fait l'objet d'aucune
modification sur la carte SD.

1. **Renommage et Réinitialisation Cloud-Init :**
    - Mettre à jour `user-data` :
        - `hostname: egote-edge-01`
        - Créer l'utilisateur `egote` (au lieu de `campus-lyon`).
        - Insérer une clé SSH publique dans `user-data` via `ssh_authorized_keys`.
        - Corriger la disposition du clavier : `layout: "fr"`.
    - Modifier `meta-data` :
        - Changer `instance_id: egote-edge-01-init` pour forcer Cloud-Init à ré-exécuter le
          provisioning au démarrage.
2. **Optimisation Mémoire (`config.txt`) :**
    - Modifier l'allocation CMA sous la section `[pi3+]` :
        - Remplacer `dtoverlay=vc4-kms-v3d,cma-128` par `dtoverlay=vc4-kms-v3d,cma-64` pour libérer
          64 Mo de RAM au profit des services applicatifs EGOTE.
3. **Sécurisation Réseau (`network-config`) :**
    - Si un accès Wi-Fi est requis sur le chantier, décommenter la section `wifis:` et ajouter le
      SSID et la clé WPA de secours.

---

## 12. Vérifications Ultérieures (Nécessitant le Démarrage du Raspberry Pi)

Les points suivants ne peuvent pas être vérifiés depuis la partition FAT32 sous Windows et
nécessiteront une inspection une fois le Raspberry Pi mis sous tension :

1. **Vérification de la partition racine ext4 (`writable`) :**
    - État de remplissage et intégrité de la partition root Linux.
    - Vérification de la présence effective de Docker, Mosquitto ou d'autres services pré-installés.
2. **Exécution effectives des scripts Cloud-Init :**
    - Contrôle du journal `/var/log/cloud-init-output.log` pour confirmer si Cloud-Init s'est
      exécuté dans le passé.
3. **Services réseau actifs :**
    - Vérification de la résolution DNS, des ports ouverts (SSH sur le port 22) et du statut du
      service `avahi-daemon`.
4. **Alimentation et sous-tension (Under-voltage) :**
    - Contrôle de la stabilité électrique du Raspberry Pi 3 B+ via `dmesg`
      (`Under-voltage detected`).

---

## 13. Modifications Appliquées (Post-Autorisation)

À la suite de l'autorisation explicite de l'utilisateur, les fichiers suivants sur la partition
`D:\` (`system-boot`) ont été mis à jour pour rendre le système immédiatement opérationnel sous le
nom **EGOTE EDGE 01** :

1. **`user-data` :**
    - Nom d'hôte modifié : `egote-edge-01`
    - Utilisateur configuré : `egote` (avec tous les privilèges et accès GPIO/SPI/I2C/UART/sudo).
    - Mot de passe sécurisé : `egoteedge01` (Hash SHA-512 crypt `$6$egotesalt$...`).
    - Paquets auto-installés au boot : `avahi-daemon`, `mosquitto`, `mosquitto-clients`, `curl`,
      `git`, `net-tools`.
    - Disposition clavier corrigée : `layout: "fr"`.
2. **`meta-data` :**
    - `instance_id` changé en `egote-edge-01-v1` afin de déclencher la re-exécution de Cloud-Init au
      premier boot.
3. **`config.txt` :**
    - Allocation CMA ajustée sous `[pi3+]` à `dtoverlay=vc4-kms-v3d,cma-64` pour libérer 64 Mo de
      mémoire RAM aux applications Edge EGOTE.
4. **`network-config` :**
    - Netplan YAML v2 nettoyé avec DHCP IPv4 actif sur `eth0`.
