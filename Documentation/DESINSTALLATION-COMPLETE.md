# 🗑️ Désinstallation Complète d'OptiShell

## 🎯 **Objectif**
Supprimer **TOUTES** les traces d'OptiShell de votre système Windows, sans laisser aucun fichier, paramètre ou configuration résiduelle.

## ⚠️ **Prérequis**
- **Privilèges Administrateur** obligatoires
- **PowerShell 5.1** ou supérieur
- **Sauvegarde** recommandée avant désinstallation

## 🚀 **Méthode Recommandée**

### **1. Désinstallation Automatique**
```powershell
# Ouvrir PowerShell en tant qu'Administrateur
.\Uninstall-OptiShell.ps1
```

Le script va supprimer **automatiquement** :

## 📋 **Éléments Supprimés**

### **1. 🕒 Tâches Planifiées**
- `OptiShell-Auto-Complete`
- `OptiShell-Auto-Quick` 
- `OptiShell-Auto-Background`
- Toutes les tâches contenant "OptiShell"

### **2. 🔧 Intégration Windows**
- **Menu contextuel du bureau** (`HKCR:\Directory\Background\shell\OptiShell`)
- **Raccourcis menu Démarrer** (`%ProgramData%\Microsoft\Windows\Start Menu\Programs\OptiShell`)
- **Menu Win+X** (`%LOCALAPPDATA%\Microsoft\Windows\WinX\Group3\OptiShell.lnk`)
- **Scripts d'intégration** (`WindowsIntegration\`)

### **3. 📁 Fichiers et Dossiers**
- `C:\Program Files\OptiShell\`
- `C:\OptiShell\`
- `%LOCALAPPDATA%\OptiShell\`
- `%APPDATA%\OptiShell\`
- `WindowsIntegration\` (dossier des scripts d'intégration)

### **4. 🗃️ Entrées du Registre**
- `HKLM:\SOFTWARE\OptiShell`
- `HKCU:\SOFTWARE\OptiShell`
- `HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\OptiShell`

### **5. 🛤️ Variables d'Environnement**
- Suppression de tous les chemins OptiShell du `PATH` système

### **6. ⚙️ Profils PowerShell**
- Nettoyage de **tous** les profils PowerShell :
  - `$PROFILE.CurrentUserAllHosts`
  - `$PROFILE.CurrentUserCurrentHost`
  - `$PROFILE.AllUsersAllHosts`
  - `$PROFILE.AllUsersCurrentHost`
- Suppression des alias et fonctions OptiShell
- Correction des erreurs de syntaxe

### **7. 🧹 Fichiers Temporaires**
- `%TEMP%\OptiShell*`
- `%LOCALAPPDATA%\Temp\OptiShell*`
- `%APPDATA%\OptiShell*`

## 🔍 **Vérification Finale**
Le script effectue une **vérification automatique** pour s'assurer qu'aucune trace ne subsiste :
- Scan des tâches planifiées restantes
- Vérification des entrées de registre
- Contrôle des dossiers d'installation

## 📊 **Rapport de Désinstallation**
À la fin, vous obtiendrez :
- ✅ **Nombre d'opérations réussies**
- ❌ **Nombre d'erreurs rencontrées**
- 📋 **Liste détaillée des éléments supprimés**
- ⚠️ **Traces restantes** (si applicable)

## 🔄 **Après la Désinstallation**

### **Actions Recommandées :**
1. **Redémarrer l'ordinateur** pour finaliser la suppression
2. **Redémarrer PowerShell** pour recharger les profils nettoyés
3. **Vérifier** qu'aucune erreur n'apparaît au démarrage de PowerShell

### **Vérifications Manuelles :**
```powershell
# Vérifier qu'OptiShell n'est plus accessible
OptiShell
# Résultat attendu : "OptiShell n'est pas reconnu..."

# Vérifier les tâches planifiées
Get-ScheduledTask | Where-Object { $_.TaskName -like "*OptiShell*" }
# Résultat attendu : Aucun résultat

# Vérifier le profil PowerShell
Get-Content $PROFILE.CurrentUserAllHosts
# Résultat attendu : Aucune référence à OptiShell
```

## 🛠️ **Désinstallation Manuelle** (Si Nécessaire)

Si le script automatique échoue, vous pouvez effectuer une désinstallation manuelle :

### **1. Supprimer les Tâches Planifiées**
```powershell
Get-ScheduledTask | Where-Object { $_.TaskName -like "*OptiShell*" } | Unregister-ScheduledTask -Confirm:$false
```

### **2. Nettoyer le Registre**
```powershell
Remove-Item "HKLM:\SOFTWARE\OptiShell" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "HKCU:\SOFTWARE\OptiShell" -Recurse -Force -ErrorAction SilentlyContinue
```

### **3. Supprimer les Dossiers**
```powershell
Remove-Item "C:\Program Files\OptiShell" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\OptiShell" -Recurse -Force -ErrorAction SilentlyContinue
```

### **4. Nettoyer le Profil PowerShell**
```powershell
# Éditer manuellement le fichier
notepad $PROFILE.CurrentUserAllHosts
# Supprimer toutes les lignes contenant "OptiShell"
```

## 🆘 **Support et Dépannage**

### **Erreurs Communes :**

**1. "Accès refusé"**
- ✅ Exécuter PowerShell en tant qu'Administrateur

**2. "Fichier en cours d'utilisation"**
- ✅ Fermer toutes les instances de PowerShell
- ✅ Redémarrer l'ordinateur

**3. "Registre non accessible"**
- ✅ Vérifier les permissions administrateur
- ✅ Désactiver temporairement l'antivirus

### **Scripts de Réparation :**
- `Repair-PowerShellProfile.ps1` - Répare les erreurs de profil PowerShell
- `Tests\Test-CompleteUninstall.ps1` - Teste la désinstallation sans l'exécuter

## ✅ **Confirmation de Désinstallation Réussie**

Votre désinstallation est **complète** si :
- ✅ Aucune erreur PowerShell au démarrage
- ✅ `OptiShell` n'est plus reconnu comme commande
- ✅ Aucune tâche planifiée OptiShell
- ✅ Aucun menu contextuel OptiShell
- ✅ Aucun dossier OptiShell dans Program Files

---

## 🎉 **Félicitations !**
OptiShell a été **complètement supprimé** de votre système. Aucune trace ne subsiste.

*Merci d'avoir utilisé OptiShell ! 👋*
