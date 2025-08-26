# 🚀 OptiShell - Optimiseur Windows Automatique

## 📋 **Vue d'ensemble**

OptiShell est un outil d'optimisation Windows complet et automatisé, développé en PowerShell. Il offre une interface utilisateur intuitive et des fonctionnalités avancées pour maintenir et optimiser votre système Windows.

## 🏗️ **Structure du Projet**

```
OptiShell/
├── 📁 Installation/           # Scripts d'installation et désinstallation
│   ├── Install-OptiShell.ps1
│   ├── Install-OptiShell.bat
│   ├── Install-PowerShell.ps1
│   ├── Uninstall-OptiShell.ps1
│   ├── Uninstall-OptiShell.bat
│   └── Setup-ContextMenu.ps1
├── 📁 Scripts/                # Scripts principaux
│   ├── Run-Optimize.ps1       # Script principal d'optimisation
│   ├── OptiShell.ps1          # Wrapper pour l'alias
│   └── Project-Status.ps1     # Statut du projet
├── 📁 Modules/                # Modules d'optimisation
│   ├── Clean-Temp.ps1         # Nettoyage fichiers temporaires
│   ├── Clean-UpdateCache.ps1  # Nettoyage cache Windows Update
│   ├── Optimize-Startup.ps1   # Optimisation démarrage
│   ├── Optimize-Services.ps1  # Gestion des services
│   ├── Optimize-Memory.ps1    # Optimisation mémoire
│   ├── System-Maintenance.ps1 # Maintenance système
│   ├── Security-Check.ps1     # Vérifications sécurité
│   ├── Get-SystemInfo.ps1     # Informations système
│   ├── Generate-Report.ps1    # Génération rapports
│   ├── Progress-Utils.ps1     # Utilitaires de progression
│   ├── Background-Optimization.ps1
│   ├── Scheduled-Optimization.ps1
│   ├── Power-Management.ps1
│   ├── Windows-Integration.ps1
│   └── Version-Manager.ps1
├── 📁 Tests/                  # Scripts de test
│   ├── Test-Installation.ps1
│   ├── Test-PowerShellInstallation.ps1
│   ├── Test-BatFiles.ps1
│   └── ... (autres tests)
├── 📁 Documentation/          # Documentation complète
│   ├── README.md              # Documentation principale
│   ├── INSTALLATION-BAT.md
│   ├── SECURITE-ADMIN.md
│   └── ... (autres docs)
├── 📁 Utilities/              # Utilitaires de maintenance
│   ├── Repair-PowerShellProfile.ps1
│   └── Fix-ModulesLogEntry.ps1
├── 📁 Logs/                   # Logs et rapports
└── .gitignore                 # Fichiers ignorés par Git
```

## 🚀 **Installation Rapide**

### **Méthode 1 : Installation Simplifiée (Recommandée)**
1. **Clic droit** sur `Install.bat` (à la racine)
2. **Sélectionner** "Exécuter en tant qu'administrateur"
3. **L'installation se fait automatiquement** (PowerShell inclus si nécessaire)

### **Méthode 2 : Installation Avancée**
1. **Clic droit** sur `Installation\Install-OptiShell.bat`
2. **Sélectionner** "Exécuter en tant qu'administrateur"
3. **L'installation se fait automatiquement** (PowerShell inclus si nécessaire)

### **Méthode 3 : Installation Manuelle**
```powershell
# Ouvrir PowerShell en tant qu'administrateur
cd "C:\chemin\vers\OptiShell"
.\Installation\Install-OptiShell.ps1
```

## 🎯 **Utilisation**

### **Lancement Simple**
```powershell
# Après installation, utilisez simplement :
OptiShell
```

### **Fonctionnalités Principales**
- 🔧 **Optimisation automatique** : Nettoyage, maintenance, sécurité
- 📊 **Rapports détaillés** : Logs et statistiques d'optimisation
- ⏰ **Planification** : Optimisation automatique programmée
- 🔄 **Intégration Windows** : Menu Démarrer, Win+X, raccourcis (automatique)
- 🛡️ **Sécurité** : Vérifications Windows Defender et mises à jour
- 💾 **Gestion mémoire** : Optimisation RAM et processus
- 📈 **Statut système** : Informations détaillées sur l'état d'OptiShell

## 📚 **Documentation**

### **Guides d'Installation**
- [Installation avec fichiers .bat](Documentation/INSTALLATION-BAT.md)
- [Sécurité et privilèges administrateur](Documentation/SECURITE-ADMIN.md)

### **Architecture**
- [Structure des fichiers](Documentation/ARCHITECTURE-FICHIERS.md)
- [Planification améliorée](Documentation/PLANIFICATION-AMELIOREE.md)

## 🧪 **Tests**

### **Tests Disponibles**
```powershell
# Test de compatibilité Windows 7/8/10/11
.\Tests\Test-WindowsCompatibility.ps1

# Test d'intégrité après réorganisation
.\Tests\Test-Integrity.ps1

# Test des nouvelles fonctionnalités
.\Tests\Test-NewFeatures.ps1

# Test d'installation
.\Tests\Test-Installation.ps1

# Test d'installation PowerShell
.\Tests\Test-PowerShellInstallation.ps1

# Test des fichiers .bat
.\Tests\Test-BatFiles.ps1

# Test complet du projet
.\Scripts\Project-Status.ps1
```

## 🛠️ **Maintenance**

### **Utilitaires de Réparation**
```powershell
# Réparer le profil PowerShell
.\Utilities\Repair-PowerShellProfile.ps1

# Corriger les modules
.\Utilities\Fix-ModulesLogEntry.ps1
```

### **Désinstallation**
```powershell
# Désinstallation complète
.\Installation\Uninstall-OptiShell.bat
```

## 🔧 **Configuration**

### **Prérequis**
- **Windows 7+** (Windows 10/11 recommandé)
- **PowerShell 2.0+** (PowerShell 5.1+ recommandé, installation automatique incluse)
- **Privilèges administrateur** (requis pour l'installation)

### **Fonctionnalités Avancées**
- **Optimisation en arrière-plan** : Exécution sans interruption
- **Planification hebdomadaire** : Choix du jour et de l'heure
- **Intégration Windows automatique** : Menu Démarrer et raccourcis
- **Gestion des versions** : Mises à jour automatiques
- **Statut système intégré** : Vérification complète de l'état d'OptiShell

## 📊 **Statistiques**

- **15 modules** d'optimisation spécialisés
- **20+ tests** de validation
- **Installation automatique** de PowerShell
- **Interface utilisateur** intuitive
- **Rapports détaillés** en HTML et TXT

## 🤝 **Support**

### **Problèmes Courants**
1. **PowerShell manquant** → Installation automatique incluse
2. **Privilèges insuffisants** → Exécuter en tant qu'administrateur
3. **Modules non chargés** → Utiliser `Fix-ModulesLogEntry.ps1`

### **Logs et Diagnostics**
- **Logs détaillés** dans le dossier `Logs\`
- **Rapports d'optimisation** générés automatiquement
- **Tests de diagnostic** disponibles dans `Tests\`

## 🎉 **Avantages**

✅ **Installation automatique** de PowerShell si nécessaire  
✅ **Interface utilisateur** intuitive et colorée  
✅ **Optimisation complète** du système Windows  
✅ **Planification automatique** des optimisations  
✅ **Intégration Windows** native  
✅ **Rapports détaillés** et logs complets  
✅ **Gestion des erreurs** robuste  
✅ **Tests complets** de validation  

---

**OptiShell : L'optimisation Windows simplifiée et automatisée !** 🚀
