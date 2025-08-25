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
├── Test-Installation.ps1    # Test d'installation
├── Test-Uninstall.ps1      # Test de désinstallation
└── Test-ProgressBars.ps1   # Test des barres de progression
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
