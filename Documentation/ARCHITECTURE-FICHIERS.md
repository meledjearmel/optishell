# 🏗️ Architecture des Fichiers OptiShell

## 📁 **Structure du Projet**

### **Fichiers de Développement** (dans le repo Git)
```
OptiShell/
├── Run-Optimize.ps1          # Script principal
├── Install-OptiShell.ps1     # Script d'installation
├── Modules/                  # Modules d'optimisation
│   ├── Clean-Temp.ps1
│   ├── Clean-UpdateCache.ps1
│   ├── Optimize-Startup.ps1
│   ├── Optimize-Services.ps1
│   ├── Optimize-Memory.ps1
│   ├── System-Maintenance.ps1
│   ├── Security-Check.ps1
│   ├── Get-SystemInfo.ps1
│   ├── Background-Optimization.ps1
│   ├── Generate-Report.ps1
│   ├── Progress-Utils.ps1
│   ├── Scheduled-Optimization.ps1
│   ├── Power-Management.ps1
│   ├── Windows-Integration.ps1
│   └── Version-Manager.ps1
├── Tests/                    # Scripts de test
│   ├── Test-ModuleLoading.ps1
│   ├── Test-ImprovedScheduling.ps1
│   ├── Test-UninstallOption.ps1
│   └── ...
└── .gitignore               # Exclusions Git
```

### **Fichiers Générés** (créés à l'installation uniquement)
```
# Ces fichiers ne sont PAS dans le repo Git
OptiShell.ps1                # Wrapper local (développement)
Uninstall-OptiShell.ps1      # Script de désinstallation
INSTALLATION-README.md       # Documentation d'installation
Logs/                        # Dossier des logs
WindowsIntegration/          # Scripts d'intégration Windows
```

## ⚙️ **Logique de Génération**

### **1. Mode Développement**
Quand vous travaillez dans le dossier de développement :
- ❌ `OptiShell.ps1` n'existe pas
- ❌ `Uninstall-OptiShell.ps1` n'existe pas
- ✅ Lancement via `.\Run-Optimize.ps1`
- ✅ Désinstallation via script temporaire

### **2. Mode Installation**
Quand vous exécutez `.\Install-OptiShell.ps1` :
1. **Génère** `OptiShell.ps1` (wrapper local)
2. **Génère** `Uninstall-OptiShell.ps1` (désinstallation)
3. **Copie** tout vers `C:\Program Files\OptiShell\`
4. **Crée** l'alias PowerShell
5. **Ajoute** au PATH système

### **3. Mode Installé**
Après installation système :
- ✅ `C:\Program Files\OptiShell\OptiShell.ps1`
- ✅ `C:\Program Files\OptiShell\Uninstall-OptiShell.ps1`
- ✅ Commande `OptiShell` disponible partout
- ✅ Désinstallation via option 99 du menu

## 🔄 **Flux de Désinstallation**

### **Détection Automatique du Mode**
```powershell
$currentPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$isInstalled = $currentPath -like "*Program Files*OptiShell*"
```

### **Mode Développement** 
```
Run-Optimize.ps1 (option 99)
├── Détecte : Mode développement
├── Crée : Script temporaire dans %TEMP%
├── Exécute : Désinstallation
├── Supprime : Script temporaire
└── Résultat : Installation système supprimée
```

### **Mode Installé**
```
OptiShell (commande système)
├── Lance : C:\Program Files\OptiShell\Run-Optimize.ps1
├── Option 99 : Désinstallation
├── Utilise : C:\Program Files\OptiShell\Uninstall-OptiShell.ps1
└── Résultat : Suppression complète + alias + PATH
```

## 📋 **Avantages de cette Architecture**

### **✅ Développement Propre**
- Repo Git sans fichiers générés
- Pas de pollution du code source
- Tests possibles sans installation

### **✅ Installation Robuste**
- Fichiers générés à la volée
- Versions cohérentes
- Désinstallation garantie

### **✅ Flexibilité**
- Fonctionne en mode dev ET installé
- Détection automatique du contexte
- Scripts temporaires si nécessaire

## 🛠️ **Commandes Utiles**

### **Développement**
```powershell
# Lancer OptiShell
.\Run-Optimize.ps1

# Installer OptiShell
.\Install-OptiShell.ps1

# Tester les modules
.\Tests\Test-ModuleLoading.ps1
```

### **Après Installation**
```powershell
# Lancer OptiShell (partout)
OptiShell

# Désinstaller (via menu option 99)
# ou manuellement :
C:\Program Files\OptiShell\Uninstall-OptiShell.ps1
```

## 🔒 **Sécurité**

### **Fichiers Sensibles**
- `Uninstall-OptiShell.ps1` : Généré uniquement à l'installation
- `OptiShell.ps1` : Wrapper sécurisé avec vérifications
- Scripts temporaires : Supprimés après usage

### **Permissions**
- Installation : Privilèges administrateur requis
- Exécution : Privilèges administrateur requis
- Désinstallation : Nettoyage complet garanti

---

**Cette architecture garantit une séparation claire entre développement et production, tout en maintenant la flexibilité et la robustesse du système.** 🎯
