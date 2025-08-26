# 🔧 Optimisation Windows PowerShell

Un script PowerShell complet pour nettoyer et optimiser votre ordinateur Windows. Ce projet offre une solution modulaire et organisée pour maintenir les performances de votre système.

## 📋 Fonctionnalités

### 🧹 Nettoyage Système
- **Fichiers temporaires** : Suppression des fichiers temporaires système et utilisateur
- **Cache Windows Update** : Nettoyage complet du cache Windows Update
- **Cache navigateurs** : Nettoyage des caches Chrome, Firefox, Edge
- **Logs anciens** : Suppression des fichiers de logs obsolètes

### ⚡ Optimisation Performance
- **Programmes de démarrage** : Analyse et désactivation des programmes inutiles
- **Services Windows** : Identification et optimisation des services gourmands
- **Mémoire RAM** : Libération de mémoire et fermeture de processus inutiles
- **Processus** : Gestion des processus gourmands en ressources

### 🔧 Maintenance Système
- **SFC** : Vérification de l'intégrité des fichiers système
- **DISM** : Réparation de l'image système Windows
- **CHKDSK** : Vérification de l'intégrité des disques
- **Mises à jour** : Vérification des mises à jour Windows disponibles

### 🛡️ Sécurité
- **Windows Defender** : Vérification et scan rapide
- **Journaux d'événements** : Nettoyage des logs de sécurité
- **Mises à jour sécurité** : Vérification des mises à jour critiques
- **Paramètres sécurité** : Vérification UAC, pare-feu, BitLocker

### 📊 Rapports et Interface
- **Logs détaillés** : Journal complet de toutes les actions
- **Rapport HTML** : Rapport visuel avec statistiques
- **Recommandations** : Conseils d'optimisation personnalisés
- **Barres de progression** : Suivi visuel en temps réel des tâches
- **Indicateurs visuels** : Interface utilisateur améliorée avec progression

### 🎯 Barres de Progression
- **Progression globale** : Suivi des étapes principales
- **Progression détaillée** : Nombre de fichiers traités
- **Progression de données** : Taille des données nettoyées
- **Indicateurs rotatifs** : Pour les tâches d'analyse
- **Multi-étapes** : Vue d'ensemble du processus complet

### 🔄 Fonctionnalités Avancées
- **Optimisation automatique** : Planification périodique avec le Planificateur Windows
- **Optimiser et redémarrer** : Optimisation complète suivie d'un redémarrage
- **Optimiser et arrêter** : Optimisation complète suivie d'un arrêt
- **Gestion d'alimentation** : Contrôle intelligent du redémarrage/arrêt
- **Planification flexible** : Quotidienne, hebdomadaire ou mensuelle
- **Intégration Windows** : Menus contextuels, menu Démarrer, menu Win+X
- **Accès rapide** : Boutons dans le menu d'alimentation Windows
- **Système de mise à jour** : Détection et gestion automatique des mises à jour
- **Gestion de versions** : Suivi des versions avec sauvegarde automatique

## 🚀 Installation et Utilisation

### Prérequis
- Windows 10/11
- PowerShell 5.1 ou supérieur
- Droits administrateur

### Installation Rapide (Recommandée)

Pour installer OptiShell comme une commande système :

```powershell
# 1. Ouvrez PowerShell en tant qu'administrateur
# 2. Naviguez vers le dossier du projet
cd "C:\chemin\vers\OptiShell"

# 3. Exécutez le script d'installation
.\Install-OptiShell.ps1

# 4. Redémarrez PowerShell
# 5. Utilisez la commande OptiShell
OptiShell
```

### Installation Manuelle

Si vous préférez une installation manuelle :

1. Téléchargez ou clonez ce projet
2. Ouvrez PowerShell en tant qu'administrateur
3. Naviguez vers le dossier du projet
4. Exécutez le script principal

```powershell
# Ouvrir PowerShell en tant qu'administrateur
# Naviguer vers le dossier du projet
cd "C:\chemin\vers\OptiShell"

# Exécuter le script principal
.\Run-Optimize.ps1
```

### Désinstallation

Pour désinstaller OptiShell :

```powershell
# 1. Ouvrez PowerShell en tant qu'administrateur
# 2. Naviguez vers le dossier du projet
cd "C:\chemin\vers\OptiShell"

# 3. Exécutez le script de désinstallation
.\Uninstall-OptiShell.ps1

# 4. Redémarrez PowerShell
```

#### Vérification de la désinstallation

```powershell
# Test de la désinstallation
.\Test-Uninstall.ps1

# Ou vérification complète
.\Test-Installation.ps1
```

### Menu Principal
Le script affiche un menu interactif avec les options suivantes :

```
╔══════════════════════════════════════════════════════════════╗
║                    OPTIMISATION WINDOWS                     ║
║                        Version 1.0                          ║
╚══════════════════════════════════════════════════════════════╝

Choisissez une option :

1. Optimisation complète (tous les modules)
2. Nettoyage fichiers temporaires
3. Nettoyage cache Windows Update
4. Optimisation programmes de démarrage
5. Optimisation des services
6. Optimisation mémoire et processus
7. Maintenance système (SFC, DISM, CHKDSK)
8. Vérification sécurité
9. Informations système détaillées
10. Optimisation en arrière-plan (non-intrusive)
11. Afficher le dernier rapport
0. Quitter
```

## 📁 Structure du Projet

```
OptiShell/
│
├── Run-Optimize.ps1         # Script principal (point d'entrée)
├── Install-OptiShell.ps1    # Script d'installation
├── Uninstall-OptiShell.ps1  # Script de désinstallation
├── OptiShell.ps1           # Wrapper local
├── INSTALLATION-README.md   # Documentation d'installation
└── Tests/                   # Scripts de test
    ├── Test-Installation.ps1    # Test d'installation
    ├── Test-Uninstall.ps1      # Test de désinstallation
    ├── Test-ProgressBars.ps1   # Test des barres de progression
    ├── Test-AdvancedFeatures.ps1 # Test des fonctionnalités avancées
    ├── Test-WindowsIntegration.ps1 # Test de l'intégration Windows
    ├── Test-UpdateSystem.ps1   # Test du système de mise à jour
    └── Test-Optimization.ps1   # Test d'intégrité du projet
│
├── Modules/                 # Modules d'optimisation
│   ├── Clean-Temp.ps1       # Nettoyage fichiers temporaires
│   ├── Clean-UpdateCache.ps1# Nettoyage cache Windows Update
│   ├── Optimize-Startup.ps1 # Optimisation programmes démarrage
│   ├── Optimize-Services.ps1# Gestion des services inutiles
│   ├── Optimize-Memory.ps1  # Libération RAM/processus
│   ├── System-Maintenance.ps1 # Vérification disque, sfc, dism
│   ├── Security-Check.ps1   # Vérification sécurité
│   ├── Get-SystemInfo.ps1   # Informations système détaillées
│   ├── Background-Optimization.ps1 # Optimisation en arrière-plan
│   ├── Progress-Utils.ps1   # Utilitaires de barres de progression
│   ├── Scheduled-Optimization.ps1 # Planification automatique
│   ├── Power-Management.ps1 # Gestion d'alimentation
│   ├── Windows-Integration.ps1 # Intégration dans Windows
│   ├── Version-Manager.ps1  # Gestionnaire de versions et mises à jour
│   └── Generate-Report.ps1  # Génération rapport/log
│
└── Logs/                    # Rapports générés
    ├── optimize-log-*.txt   # Logs textuels
    └── optimize-report-*.html # Rapports HTML
```

### Après Installation

```
C:\Program Files\OptiShell\  # Dossier d'installation système
├── Run-Optimize.ps1         # Script principal installé
├── OptiShell.ps1           # Wrapper système
└── Modules/                 # Modules installés
```

## 🔧 Modules Détaillés

### 1. Clean-Temp.ps1
- Nettoyage des dossiers temporaires système et utilisateur
- Suppression du cache Prefetch
- Nettoyage des caches navigateurs
- Suppression des fichiers de logs anciens

### 2. Clean-UpdateCache.ps1
- Arrêt des services Windows Update
- Nettoyage complet du dossier SoftwareDistribution
- Nettoyage du cache CatRoot
- Redémarrage des services

### 3. Optimize-Startup.ps1
- Analyse des programmes au démarrage (registre + dossiers)
- Identification des programmes inutiles
- Désactivation sélective avec confirmation
- Optimisation des services de démarrage

### 4. Optimize-Services.ps1
- Analyse des services en cours d'exécution
- Identification des services gourmands en mémoire
- Désactivation des services inutiles
- Changement des types de démarrage

### 5. Optimize-Memory.ps1
- Libération de la mémoire RAM
- Identification des processus gourmands
- Fermeture des processus inutiles
- Optimisation du fichier de pagination

### 6. System-Maintenance.ps1
- Vérification SFC (System File Checker)
- Réparation DISM (Deployment Image Servicing and Management)
- Vérification CHKDSK
- Vérification des mises à jour Windows

### 7. Security-Check.ps1
- Nettoyage des journaux d'événements
- Vérification Windows Defender
- Scan rapide antivirus
- Vérification des mises à jour de sécurité

### 8. Get-SystemInfo.ps1
- Récupération d'informations système détaillées
- Informations matériel (CPU, RAM, disques, graphiques)
- Informations logiciel (OS, Office, BIOS)
- Génération de rapport JSON détaillé

### 9. Background-Optimization.ps1
- Optimisations non-intrusives en arrière-plan
- Optimisation réseau et système de fichiers
- Optimisation mémoire et registre
- Recommandations de performance

### 10. Generate-Report.ps1
- Génération de rapports HTML détaillés
- Statistiques d'optimisation
- Informations système
- Recommandations personnalisées

## 🛡️ Respect du Travail de l'Utilisateur

### ✅ Optimisations Non-Intrusives
- **Informations système** : Récupération d'informations sans interruption
- **Optimisation en arrière-plan** : Optimisations qui n'interrompent pas le travail
- **Vérifications système** : Diagnostics sans modification

### ⚠️ Optimisations Intrusives (avec avertissements)
- **Nettoyage temporaires** : Peut fermer certaines applications
- **Optimisation mémoire** : Peut fermer des processus
- **Maintenance système** : Peut prendre du temps (SFC, DISM)
- **Scan antivirus** : Peut ralentir temporairement le système

### 🔔 Système d'Avertissements
- **Avertissements préalables** : L'utilisateur est informé avant toute action intrusive
- **Confirmations requises** : L'utilisateur doit confirmer avant les modifications
- **Recommandations** : Conseils pour minimiser les interruptions

## ⚠️ Avertissements Importants

### ⚠️ Privilèges Administrateur
Ce script nécessite des privilèges administrateur pour fonctionner correctement. Certaines opérations (SFC, DISM, services) ne peuvent être effectuées qu'en tant qu'administrateur.

### ⚠️ Sauvegarde
Il est recommandé de :
- Sauvegarder vos données importantes avant l'exécution
- Créer un point de restauration système
- Fermer toutes les applications ouvertes

### ⚠️ Services Système
Le script identifie et propose de désactiver certains services. **Attention** : Certains services peuvent être nécessaires pour des fonctionnalités spécifiques. Le script demande confirmation avant toute modification.

## 📊 Rapports et Logs

### Fichiers de Log
- **Format** : `optimize-log-YYYYMMDD-HHMMSS.txt`
- **Contenu** : Journal détaillé de toutes les actions
- **Localisation** : Dossier `Logs/`

### Rapports HTML
- **Format** : `optimize-report-YYYYMMDD-HHMMSS.html`
- **Contenu** : Rapport visuel avec statistiques et recommandations
- **Ouverture** : Automatique après génération

## 🔄 Utilisation Régulière

### Fréquence Recommandée
- **Optimisation complète** : Mensuellement
- **Nettoyage temporaires** : Hebdomadairement
- **Vérification sécurité** : Hebdomadairement

### Planification Automatique
Vous pouvez planifier l'exécution automatique avec le Planificateur de tâches Windows :

```powershell
# Créer une tâche planifiée (exemple)
SCHTASKS /CREATE /SC WEEKLY /D SUN /TN "Optimisation Windows" /TR "powershell.exe -ExecutionPolicy Bypass -File C:\chemin\vers\OptiShell\Run-Optimize.ps1" /RU "SYSTEM"
```

## 🛠️ Personnalisation

### Modification des Modules
Chaque module peut être modifié indépendamment. Les modules sont conçus pour être autonomes et réutilisables.

### Ajout de Nouvelles Fonctionnalités
Pour ajouter de nouvelles fonctionnalités :
1. Créez un nouveau module dans le dossier `Modules/`
2. Ajoutez l'appel au module dans `Run-Optimize.ps1`
3. Utilisez la fonction `Add-LogEntry` pour le logging

### Configuration
Vous pouvez modifier les paramètres dans chaque module :
- Seuils de mémoire pour les processus
- Dossiers à nettoyer
- Services à désactiver
- Patterns de fichiers à supprimer

## 📊 Système de Progression

### Types de Barres de Progression

OptiShell inclut un système complet de barres de progression pour une meilleure expérience utilisateur :

#### 📈 Barre de Progression Simple
```powershell
Show-ProgressBar -CurrentStep 5 -TotalSteps 10 -TaskName "Nettoyage" -Status "Analyse..."
```
**Affichage** : `📊 Nettoyage [█████░░░░░] 50% (5/10) - Analyse...`

#### 🔄 Indicateur Rotatif (Spinner)
```powershell
Show-SpinnerProgress -Message "Analyse en cours..." -Duration 3
```
**Affichage** : `🔄 | Analyse en cours...` (animation rotative)

#### 📁 Progression de Fichiers
```powershell
Show-FileProgress -CurrentFile 25 -TotalFiles 100 -FileName "temp.log" -Action "Suppression"
```
**Affichage** : `📁 Suppression (25/100 - 25%) : temp.log`

#### 💾 Progression de Données
```powershell
Show-DataProgress -ProcessedSize 52428800 -TotalSize 104857600 -TaskName "Nettoyage cache"
```
**Affichage** : `💾 Nettoyage cache (50%) : 50.00 MB / 100.00 MB`

#### 📋 Progression Multi-Étapes
```powershell
$steps = @("Analyse", "Nettoyage", "Optimisation", "Rapport")
Show-MultiStepProgress -Steps $steps -CurrentStepIndex 1
```
**Affichage** :
```
📋 Progression des étapes :

  ✅ 1. Analyse
  🔄 2. Nettoyage
  ⏳ 3. Optimisation
  ⏳ 4. Rapport
```

### Test des Barres de Progression

Pour tester et voir toutes les barres de progression en action :

```powershell
# Test complet de toutes les barres de progression
.\Test-ProgressBars.ps1

# Options disponibles :
# 1. Démonstration complète
# 2. Barre simple
# 3. Spinner
# 4. Progression fichiers
# 5. Progression données
# 6. Multi-étapes
# 7. Minuteur
# 8. Test avec Clean-Temp
```

### Intégration dans vos Modules

Pour ajouter des barres de progression à vos propres modules :

```powershell
# 1. Importer les utilitaires
$progressUtilsPath = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "Progress-Utils.ps1"
. $progressUtilsPath

# 2. Utiliser les fonctions de progression
Show-ProgressBar -CurrentStep $i -TotalSteps $total -TaskName "Ma Tâche" -Status "En cours..."
```

## 🔄 Fonctionnalités Avancées

### 📅 Planification Automatique

OptiShell peut maintenant s'exécuter automatiquement selon une planification définie :

#### Configuration d'une Planification
```powershell
# Accès via le menu principal (option 14)
# Ou directement :
.\Modules\Scheduled-Optimization.ps1

# Options disponibles :
# 1. Créer une nouvelle planification
# 2. Afficher les planifications existantes  
# 3. Supprimer une planification
# 4. Tester une planification
```

#### Types de Planification
- **Quotidienne** : Exécution tous les jours à une heure fixe
- **Hebdomadaire** : Exécution tous les dimanches
- **Mensuelle** : Exécution le premier dimanche du mois

#### Profils d'Optimisation Automatique
- **Background** : Optimisation non-intrusive (recommandé)
- **Quick** : Nettoyage rapide + optimisation mémoire
- **Complete** : Optimisation complète de tous les modules

### 🔌 Gestion d'Alimentation

Nouvelles options pour optimiser puis redémarrer ou arrêter l'ordinateur :

#### Menu Gestion d'Alimentation
```powershell
# Accès via le menu principal (options 12-13)
# Ou directement :
.\Modules\Power-Management.ps1

# Options disponibles :
12. Optimiser et redémarrer
13. Optimiser et arrêter
```

#### Fonctionnalités de Sécurité
- **Avertissements clairs** : Notifications avant redémarrage/arrêt
- **Confirmation obligatoire** : Tapez "OUI" pour confirmer
- **Délai configurable** : 2 minutes par défaut avant action
- **Annulation possible** : `shutdown /a` pour annuler
- **Compte à rebours visuel** : Minuteur avec progression

#### Types d'Optimisation + Alimentation
```powershell
# Optimisation rapide + redémarrage
Optimize-AndRestart -OptimizationType "Quick" -DelayMinutes 2

# Optimisation complète + arrêt
Optimize-AndShutdown -OptimizationType "Complete" -DelayMinutes 5

# Optimisation arrière-plan + redémarrage
Optimize-AndRestart -OptimizationType "Background" -DelayMinutes 1
```

### 🛠️ Utilisation des Fonctionnalités Avancées

#### Scénarios d'Usage

**1. Maintenance Nocturne Automatique**
```powershell
# Planification quotidienne à 2h du matin
# Profil : Background (non-intrusif)
# Idéal pour maintenance préventive
```

**2. Optimisation Avant Redémarrage**
```powershell
# Optimisation complète + redémarrage
# Parfait avant installation de mises à jour
# Système propre au redémarrage
```

**3. Nettoyage Avant Arrêt**
```powershell
# Optimisation + arrêt en fin de journée
# Système optimisé pour le prochain démarrage
# Économie d'énergie
```

#### Commandes Rapides
```powershell
# Test des nouvelles fonctionnalités
.\Test-AdvancedFeatures.ps1

# Planification interactive
OptiShell
# Puis choisir option 14

# Optimisation + redémarrage direct
OptiShell
# Puis choisir option 12
```

## 🪟 Intégration Windows

### 🎯 Menu d'Alimentation et Contextuels

OptiShell peut s'intégrer directement dans l'interface Windows pour un accès encore plus rapide :

#### Configuration de l'Intégration
```powershell
# Accès via le menu principal (option 15)
OptiShell
# Puis choisir option 15 : Intégration Windows

# Ou directement :
.\Modules\Windows-Integration.ps1
```

#### Points d'Intégration Disponibles

**1. 🖱️ Menu Contextuel du Bureau**
- Clic droit sur le bureau → OptiShell
- Sous-menus : Optimisation rapide, Optimiser et redémarrer, Optimiser et arrêter

**2. 🚀 Menu Démarrer**
- Dossier "OptiShell" dans le menu Démarrer
- Raccourcis directs vers toutes les fonctions principales

**3. ⚡ Menu Win+X (Administrateur)**
- Accessible via Windows + X
- Accès rapide pour les administrateurs

**4. 🔌 Scripts d'Intégration**
- Scripts `.bat` pour l'intégration système
- Exécution silencieuse en arrière-plan

### 🛠️ Options d'Intégration

#### Menu d'Intégration Complet
```powershell
╔══════════════════════════════════════════════════════════════╗
║                   INTÉGRATION WINDOWS                       ║
╚══════════════════════════════════════════════════════════════╝

1. Ajouter au menu contextuel du bureau
2. Ajouter au menu Démarrer  
3. Ajouter au menu Win+X (administrateur)
4. Intégration complète (tout)
5. Supprimer l'intégration
6. État de l'intégration
```

#### Installation Sélective
```powershell
# Menu contextuel uniquement
.\Modules\Windows-Integration.ps1
# Option 1

# Menu Démarrer uniquement  
.\Modules\Windows-Integration.ps1
# Option 2

# Intégration complète
.\Modules\Windows-Integration.ps1
# Option 4
```

### 🔍 Vérification de l'Intégration

#### État de l'Intégration
```powershell
# Vérifier l'état actuel
.\Test-WindowsIntegration.ps1
# Option 1 : Vérifier l'état actuel

# Résultat affiché :
Menu contextuel bureau : ✅ Installé
Menu Démarrer : ✅ Installé  
Menu Win+X : ✅ Installé
Scripts d'intégration : ✅ Présents
```

#### Test de l'Intégration
```powershell
# Test complet de l'intégration
.\Test-WindowsIntegration.ps1

# Options disponibles :
# 1. Vérifier l'état actuel
# 2. Tester l'installation complète
# 3. Tester le menu contextuel
# 4. Tester le menu Démarrer
# 5. Tester le menu Win+X
# 6. Tester la suppression
```

### 🚀 Utilisation Après Intégration

#### Accès Rapide via Interface Windows

**Menu Contextuel du Bureau :**
```
Clic droit sur le bureau
└── OptiShell - Optimisation Windows
    ├── ⚡ Optimisation rapide
    ├── 🔄 Optimiser et redémarrer  
    └── 🔴 Optimiser et arrêter
```

**Menu Démarrer :**
```
Menu Démarrer
└── OptiShell/
    ├── OptiShell (menu principal)
    ├── Optimisation rapide
    ├── Optimiser et redémarrer
    └── Optimiser et arrêter
```

**Menu Win+X :**
```
Windows + X
├── ... (autres options)
└── OptiShell
```

### 🗑️ Désinstallation de l'Intégration

#### Suppression Complète
```powershell
# Via le menu d'intégration
.\Modules\Windows-Integration.ps1
# Option 5 : Supprimer l'intégration
# Confirmer avec "OUI"

# Ou via le test
.\Test-WindowsIntegration.ps1  
# Option 6 : Tester la suppression
```

#### Suppression Sélective
L'intégration peut être supprimée partiellement :
- Menu contextuel seulement
- Menu Démarrer seulement
- Menu Win+X seulement
- Ou suppression complète

### 🔒 Sécurité et Privilèges

#### Privilèges Requis
- **Administrateur obligatoire** pour l'installation
- Modification du registre Windows
- Création de raccourcis système
- Accès aux dossiers système

#### Sécurité
- Scripts signés et vérifiés
- Pas de modification des fichiers système
- Intégration réversible à 100%
- Logs détaillés de toutes les opérations

## 🔄 Système de Mise à Jour

### 🆕 Gestion Automatique des Mises à Jour

OptiShell v2.0 inclut un système de mise à jour intelligent qui :

#### Détection Automatique
- **Détecte les installations existantes** automatiquement
- **Compare les versions** pour identifier les mises à jour
- **Sauvegarde l'installation actuelle** avant mise à jour
- **Préserve les logs utilisateur** pendant la mise à jour

#### Processus de Mise à Jour
```powershell
# Le processus de mise à jour se déclenche automatiquement lors de l'installation
.\Install-OptiShell.ps1

# Étapes automatiques :
# 1. Détection de l'installation existante
# 2. Affichage des informations de version
# 3. Demande de confirmation utilisateur
# 4. Sauvegarde automatique
# 5. Suppression sécurisée de l'ancienne version
# 6. Installation de la nouvelle version
# 7. Préservation des données utilisateur
```

#### Exemple de Mise à Jour
```
╔══════════════════════════════════════════════════════════════╗
║                    MISE À JOUR DÉTECTÉE                     ║
╚══════════════════════════════════════════════════════════════╝

📦 Version actuelle : v1.0.0
📅 Installée le : 2025-08-20 10:00:00

🆕 Nouvelle version : v2.0.0
🗓️  Date de build : 2025-08-25

🔄 Actions qui seront effectuées :
   • Sauvegarde de l'installation actuelle
   • Suppression des anciens fichiers
   • Installation de la nouvelle version
   • Préservation des logs utilisateur
   • Mise à jour des informations de version

Continuer avec la mise à jour ? (OUI pour confirmer)
```

### 📊 Suivi des Versions

#### Fichier VERSION.txt
OptiShell maintient un fichier `VERSION.txt` contenant :
```json
{
  "Version": "2.0.0",
  "BuildDate": "2025-08-25",
  "InstallDate": "2025-08-25 12:00:00",
  "InstallPath": "C:\\Program Files\\OptiShell"
}
```

#### Commandes de Version
```powershell
# Afficher les informations de version
.\Tests\Test-UpdateSystem.ps1
# Option 1 : Afficher les informations de version

# Vérifier les mises à jour disponibles
.\Tests\Test-UpdateSystem.ps1
# Option 3 : Tester la détection de mise à jour
```

### 🛡️ Sécurité des Mises à Jour

#### Sauvegarde Automatique
- **Sauvegarde complète** de l'installation existante
- **Nom de sauvegarde** : `OptiShell_Backup_YYYYMMDD_HHMMSS`
- **Emplacement** : Même niveau que le dossier d'installation
- **Contenu** : Tous les fichiers et configurations

#### Préservation des Données
- **Logs utilisateur** préservés automatiquement
- **Configurations personnalisées** maintenues
- **Rapports existants** conservés
- **Planifications** préservées

#### Récupération en Cas d'Erreur
```powershell
# En cas de problème, la sauvegarde peut être restaurée manuellement
# Localisation : C:\Program Files\OptiShell_Backup_YYYYMMDD_HHMMSS\
```

### 🧪 Tests du Système de Mise à Jour

#### Script de Test Complet
```powershell
# Test du système de mise à jour
.\Tests\Test-UpdateSystem.ps1

# Options de test disponibles :
# 1. Afficher les informations de version
# 2. Vérifier l'installation existante
# 3. Tester la détection de mise à jour
# 4. Simuler une sauvegarde
# 5. Test complet du processus (simulation)
# 6. Créer un fichier de version de test
# 7. Supprimer le fichier de version de test
```

#### Tests Recommandés
```powershell
# Avant une mise à jour en production
.\Tests\Test-UpdateSystem.ps1
# Options 1, 2, 3 pour vérifier l'état

# Test de sauvegarde
.\Tests\Test-UpdateSystem.ps1
# Option 4 pour tester la sauvegarde

# Simulation complète
.\Tests\Test-UpdateSystem.ps1
# Option 5 pour une simulation sans risque
```

## 🐛 Dépannage

### Erreurs Courantes

#### "Access Denied"
- **Cause** : Manque de privilèges administrateur
- **Solution** : Exécuter PowerShell en tant qu'administrateur

#### "Execution Policy"
- **Cause** : Politique d'exécution PowerShell restrictive
- **Solution** : `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`

#### "Module introuvable"
- **Cause** : Fichier de module manquant
- **Solution** : Vérifier que tous les fichiers sont présents dans le dossier `Modules/`

### Logs d'Erreur
Toutes les erreurs sont enregistrées dans les logs avec le niveau "ERROR". Consultez les fichiers de log pour diagnostiquer les problèmes.

## 📞 Support

### Problèmes Connus
- Certains modules peuvent prendre du temps selon la taille du système
- Les scans antivirus peuvent interférer avec certaines opérations
- Les disques SSD ne nécessitent pas de défragmentation

### Recommandations
- Testez d'abord sur un système de test
- Exécutez les modules individuellement pour identifier les problèmes
- Consultez les logs pour des informations détaillées

## 📄 Licence

Ce projet est fourni "tel quel" sans garantie. Utilisez à vos propres risques.

## 🤝 Contribution

Les contributions sont les bienvenues ! N'hésitez pas à :
- Signaler des bugs
- Proposer des améliorations
- Ajouter de nouvelles fonctionnalités
- Améliorer la documentation

---

**Note** : Ce script est conçu pour Windows 10/11. Testez toujours sur un système de test avant utilisation en production.
