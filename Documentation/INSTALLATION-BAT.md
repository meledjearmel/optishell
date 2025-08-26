# 🚀 Installation avec Fichiers .bat - OptiShell

## 🎯 **Problème Résolu**

Par défaut, Windows n'affiche pas l'option **"Exécuter en tant qu'administrateur"** dans le menu contextuel des fichiers `.ps1`. Les fichiers `.bat` ont cette option par défaut.

## 📁 **Fichiers de Lancement Créés**

### **1. Install-OptiShell.bat**
```batch
@echo off
REM Lancement de l'installation OptiShell
powershell -ExecutionPolicy Bypass -File "Install-OptiShell.ps1"
```

### **2. Uninstall-OptiShell.bat**
```batch
@echo off
REM Lancement de la désinstallation OptiShell
powershell -ExecutionPolicy Bypass -Command "& { $installPath = 'C:\Program Files\OptiShell'; if (Test-Path $installPath) { & '$installPath\Uninstall-OptiShell.ps1' } else { Write-Host 'OptiShell n''est pas installé.' -ForegroundColor Yellow } }"
```

## 🔧 **Méthodes d'Installation**

### **Méthode 1 : Fichiers .bat (Recommandée)**
1. **Clic droit** sur `Install-OptiShell.bat`
2. **Sélectionner** "Exécuter en tant qu'administrateur"
3. **Confirmer** l'élévation de privilèges
4. **L'installation se lance automatiquement**

### **Méthode 2 : PowerShell Direct**
1. **Ouvrir PowerShell en tant qu'administrateur**
2. **Naviguer** vers le dossier OptiShell
3. **Exécuter** : `.\Install-OptiShell.ps1`

### **Méthode 3 : Commande de Relancement**
```powershell
Start-Process PowerShell -Verb RunAs -ArgumentList '-File ".\Install-OptiShell.ps1"'
```

## 🛠️ **Configuration du Menu Contextuel**

### **Optionnel : Configurer l'option pour les .ps1**

Si vous voulez que les fichiers `.ps1` aient aussi l'option "Exécuter en tant qu'administrateur" :

1. **Exécuter** `Setup-ContextMenu.ps1` en tant qu'administrateur
2. **Le script configure** automatiquement le registre Windows
3. **Redémarre** l'explorateur Windows
4. **Les fichiers .ps1** auront maintenant l'option dans le menu contextuel

### **Script de Configuration**
```powershell
# Exécuter en tant qu'administrateur
.\Setup-ContextMenu.ps1
```

## 📋 **Avantages des Fichiers .bat**

### **✅ Facilité d'Utilisation**
- **Menu contextuel** avec "Exécuter en tant qu'administrateur"
- **Double-clic** possible (lance PowerShell automatiquement)
- **Interface familière** pour les utilisateurs Windows

### **✅ Sécurité Maintenue**
- **Vérification PowerShell** intégrée
- **Gestion d'erreurs** robuste
- **Messages informatifs** pour l'utilisateur

### **✅ Compatibilité**
- **Fonctionne** sur toutes les versions Windows
- **Pas de dépendance** supplémentaire
- **Exécution automatique** du script PowerShell

## 🔄 **Flux d'Installation**

### **Avec Install-OptiShell.bat**
```
1. Clic droit → "Exécuter en tant qu'administrateur"
2. Confirmation UAC
3. Lancement automatique de PowerShell
4. Exécution de Install-OptiShell.ps1
5. Vérification des privilèges administrateur
6. Installation d'OptiShell
7. Configuration de l'alias PowerShell
8. Message de succès
```

### **Avec Uninstall-OptiShell.bat**
```
1. Clic droit → "Exécuter en tant qu'administrateur"
2. Confirmation UAC
3. Lancement automatique de PowerShell
4. Vérification de l'installation
5. Exécution de la désinstallation
6. Nettoyage complet du système
7. Message de confirmation
```

## 🧪 **Tests et Validation**

### **Test de l'Installation**
```batch
# Double-clic sur Install-OptiShell.bat
# Ou clic droit → "Exécuter en tant qu'administrateur"
```

### **Test de la Désinstallation**
```batch
# Double-clic sur Uninstall-OptiShell.bat
# Ou clic droit → "Exécuter en tant qu'administrateur"
```

### **Vérification Post-Installation**
```powershell
# Ouvrir PowerShell et tester
OptiShell
```

## ⚠️ **Notes Importantes**

### **Privilèges Administrateur**
- **Toujours requis** pour l'installation
- **Les fichiers .bat** facilitent l'élévation de privilèges
- **L'option apparaît** automatiquement dans le menu contextuel

### **Sécurité**
- **Vérification PowerShell** maintenue
- **Messages d'erreur** clairs si pas d'admin
- **Gestion d'erreurs** robuste

### **Compatibilité**
- **Windows 7+** supporté
- **PowerShell 5.1+** requis
- **UAC activé** recommandé

## 🎉 **Résultat**

Avec les fichiers `.bat`, l'installation d'OptiShell devient **très simple** :

1. **Clic droit** sur `Install-OptiShell.bat`
2. **"Exécuter en tant qu'administrateur"**
3. **L'installation se fait automatiquement**

Plus besoin de se souvenir des commandes PowerShell ! 🚀

---

**Les fichiers .bat rendent l'installation d'OptiShell accessible à tous les utilisateurs Windows.** ✨
