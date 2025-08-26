#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script d'installation d'OptiShell pour Windows 10/11
.DESCRIPTION
    Installe OptiShell comme une commande système accessible depuis PowerShell
    Crée un alias et ajoute le dossier au PATH système
    Optimisé pour Windows 10/11 avec PowerShell 5.1+
.AUTHOR
    Expert Windows PowerShell
.VERSION
    2.0
#>

# Vérification des privilèges administrateur
function Test-IsAdmin {
    try {
        $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    }
    catch {
        return $false
    }
}

if (-not (Test-IsAdmin)) {
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║                    ERREUR D'AUTORISATION                    ║" -ForegroundColor Red
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Red
    Write-Host ""
    Write-Host "❌ INSTALLATION IMPOSSIBLE" -ForegroundColor Red
    Write-Host ""
    Write-Host "Ce script DOIT être exécuté avec des privilèges administrateur." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "🔧 SOLUTION :" -ForegroundColor Cyan
    Write-Host "1. Clic droit sur PowerShell" -ForegroundColor White
    Write-Host "2. Sélectionner 'Exécuter en tant qu'administrateur'" -ForegroundColor White
    Write-Host "3. Relancer ce script d'installation" -ForegroundColor White
    Write-Host ""
    Write-Host "💡 Ou utilisez cette commande :" -ForegroundColor Cyan
    Write-Host "Start-Process PowerShell -Verb RunAs -ArgumentList '-File `"$($MyInvocation.MyCommand.Path)`"'" -ForegroundColor Gray
    Write-Host ""
    Write-Host "⚠️  Les privilèges administrateur sont nécessaires pour :" -ForegroundColor Yellow
    Write-Host "   • Créer des dossiers dans Program Files" -ForegroundColor White
    Write-Host "   • Modifier la variable PATH système" -ForegroundColor White
    Write-Host "   • Créer des alias PowerShell" -ForegroundColor White
    Write-Host ""
    Read-Host "Appuyez sur Entree pour quitter"
    exit 1
}

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                    INSTALLATION OPTISHELL                    ║" -ForegroundColor Cyan
Write-Host "║                        Version 2.0                           ║" -ForegroundColor Cyan
Write-Host "║                    Windows 10/11 Optimisé                    ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "✅ Privilèges administrateur confirmés" -ForegroundColor Green
Write-Host ""

# Vérification de la version Windows
Write-Host "🔍 Vérification de la version Windows..." -ForegroundColor Yellow
try {
    $os = Get-WmiObject -Class Win32_OperatingSystem
    $version = [System.Version]$os.Version
    
    if ($version.Major -eq 10) {
        Write-Host "✅ Windows 10 détecté - Compatible" -ForegroundColor Green
    } elseif ($version.Major -eq 11) {
        Write-Host "✅ Windows 11 détecté - Compatible" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Version Windows détectée : $($os.Caption)" -ForegroundColor Yellow
        Write-Host "   Ce script est optimisé pour Windows 10/11" -ForegroundColor White
        Write-Host "   L'installation peut continuer mais certaines fonctionnalités peuvent ne pas être disponibles" -ForegroundColor White
    }
} catch {
    Write-Host "⚠️  Impossible de détecter la version Windows" -ForegroundColor Yellow
    Write-Host "   L'installation continuera..." -ForegroundColor White
}

Write-Host ""

# Vérification de la version PowerShell
Write-Host "🔍 Vérification de la version PowerShell..." -ForegroundColor Yellow
$psVersion = $PSVersionTable.PSVersion
Write-Host "   Version PowerShell : $psVersion" -ForegroundColor White

if ($psVersion.Major -ge 5) {
    Write-Host "✅ Version PowerShell compatible (5.1+)" -ForegroundColor Green
} else {
    Write-Host "❌ Version PowerShell insuffisante (requis : 5.1+)" -ForegroundColor Red
    Write-Host "   Version actuelle : $psVersion" -ForegroundColor Red
    Write-Host ""
    Write-Host "💡 Solutions :" -ForegroundColor Cyan
    Write-Host "   1. Mettre à jour PowerShell via Windows Update" -ForegroundColor White
    Write-Host "   2. Télécharger PowerShell 7 depuis : https://aka.ms/install-powershell" -ForegroundColor White
    Write-Host "   3. Redémarrer après installation" -ForegroundColor White
    Write-Host ""
    Read-Host "Appuyez sur Entree pour quitter"
    exit 1
}

Write-Host ""

# Définition des chemins du projet
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$scriptsPath = Join-Path $projectRoot "Scripts"
$modulesPath = Join-Path $projectRoot "Modules"

Write-Host "📁 Vérification de l'arborescence du projet..." -ForegroundColor Yellow

# Vérification des dossiers requis
$requiredFolders = @(
    "Scripts",
    "Modules"
)

$missingFolders = @()
foreach ($folder in $requiredFolders) {
    $folderPath = Join-Path $projectRoot $folder
    if (!(Test-Path $folderPath)) {
        $missingFolders += $folder
    }
}

if ($missingFolders.Count -gt 0) {
    Write-Host "❌ DOSSIERS MANQUANTS DÉTECTÉS" -ForegroundColor Red
    Write-Host "Dossiers manquants :" -ForegroundColor Red
    foreach ($folder in $missingFolders) {
        Write-Host "  - $folder" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Veuillez vous assurer que tous les dossiers sont présents avant l'installation." -ForegroundColor Yellow
    Read-Host "Appuyez sur Entree pour quitter"
    exit 1
}

Write-Host "✅ Tous les dossiers requis sont présents" -ForegroundColor Green

# Vérification des fichiers requis
Write-Host "📄 Vérification des fichiers requis..." -ForegroundColor Yellow

$requiredFiles = @(
    "Scripts\Run-Optimize.ps1",
    "Modules\Clean-Temp.ps1",
    "Modules\Clean-UpdateCache.ps1",
    "Modules\Optimize-Startup.ps1",
    "Modules\Optimize-Services.ps1",
    "Modules\Optimize-Memory.ps1",
    "Modules\System-Maintenance.ps1",
    "Modules\Security-Check.ps1",
    "Modules\Get-SystemInfo.ps1",
    "Modules\Generate-Report.ps1",
    "Modules\Windows-Integration.ps1",
    "Modules\Version-Manager.ps1",
    "Modules\Progress-Utils.ps1"
)

$missingFiles = @()
foreach ($file in $requiredFiles) {
    $filePath = Join-Path $projectRoot $file
    if (!(Test-Path $filePath)) {
        $missingFiles += $file
    }
}

if ($missingFiles.Count -gt 0) {
    Write-Host "❌ FICHIERS MANQUANTS DÉTECTÉS" -ForegroundColor Red
    Write-Host "Fichiers manquants :" -ForegroundColor Red
    foreach ($file in $missingFiles) {
        Write-Host "  - $file" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Veuillez vous assurer que tous les fichiers sont présents avant l'installation." -ForegroundColor Yellow
    Read-Host "Appuyez sur Entree pour quitter"
    exit 1
}

Write-Host "✅ Tous les fichiers requis sont présents" -ForegroundColor Green
Write-Host ""

# Création du dossier d'installation système
Write-Host "📁 Création du dossier d'installation système..." -ForegroundColor Yellow

$installPath = "C:\Program Files\OptiShell"
if (!(Test-Path $installPath)) {
    New-Item -ItemType Directory -Path $installPath -Force | Out-Null
    Write-Host "✅ Dossier d'installation créé : $installPath" -ForegroundColor Green
} else {
    Write-Host "✅ Dossier d'installation existant : $installPath" -ForegroundColor Green
}

# Copie des fichiers vers le dossier d'installation
Write-Host "📋 Copie des fichiers vers le dossier d'installation..." -ForegroundColor Yellow

# Copie du dossier Scripts
$installScriptsPath = Join-Path $installPath "Scripts"
if (Test-Path $installScriptsPath) {
    Remove-Item -Path $installScriptsPath -Recurse -Force
}
Copy-Item -Path $scriptsPath -Destination $installPath -Recurse -Force
Write-Host "✅ Dossier Scripts copié" -ForegroundColor Green

# Copie du dossier Modules
$installModulesPath = Join-Path $installPath "Modules"
if (Test-Path $installModulesPath) {
    Remove-Item -Path $installModulesPath -Recurse -Force
}
Copy-Item -Path $modulesPath -Destination $installPath -Recurse -Force
Write-Host "✅ Dossier Modules copié" -ForegroundColor Green

# Création du script wrapper principal dans le dossier d'installation
$installWrapperPath = Join-Path $installPath "OptiShell.ps1"
$installWrapperScript = @"
#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    OptiShell - Script d'optimisation Windows
.DESCRIPTION
    Lance le script principal d'optimisation Windows
    Version installée : $installPath
    Compatible Windows 10/11
#>

# Chemin vers le script principal
`$scriptPath = Split-Path -Parent `$MyInvocation.MyCommand.Path
`$mainScript = Join-Path `$scriptPath "Scripts\Run-Optimize.ps1"

# Vérification de l'existence du script principal
if (!(Test-Path `$mainScript)) {
    Write-Host "❌ ERREUR : Script principal introuvable" -ForegroundColor Red
    Write-Host "Veuillez réinstaller OptiShell" -ForegroundColor Yellow
    exit 1
}

# Lancement du script principal
try {
    & `$mainScript
}
catch {
    Write-Host "❌ ERREUR lors de l'exécution : `$(`$_.Exception.Message)" -ForegroundColor Red
    exit 1
}
"@

$installWrapperScript | Out-File -FilePath $installWrapperPath -Encoding UTF8
Write-Host "✅ Script wrapper principal créé" -ForegroundColor Green

# Création du script wrapper principal à la racine du projet
$projectWrapperPath = Join-Path $projectRoot "OptiShell.ps1"
$projectWrapperScript = @"
#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    OptiShell - Script d'optimisation Windows
.DESCRIPTION
    Lance le script principal d'optimisation Windows
    Version installée : $installPath
    Compatible Windows 10/11
#>

# Chemin vers le script principal
`$scriptPath = Split-Path -Parent `$MyInvocation.MyCommand.Path
`$mainScript = Join-Path `$scriptPath "Scripts\Run-Optimize.ps1"

# Vérification de l'existence du script principal
if (!(Test-Path `$mainScript)) {
    Write-Host "❌ ERREUR : Script principal introuvable" -ForegroundColor Red
    Write-Host "Veuillez réinstaller OptiShell" -ForegroundColor Yellow
    exit 1
}

# Lancement du script principal
try {
    & `$mainScript
}
catch {
    Write-Host "❌ ERREUR lors de l'exécution : `$(`$_.Exception.Message)" -ForegroundColor Red
    exit 1
}
"@

$projectWrapperScript | Out-File -FilePath $projectWrapperPath -Encoding UTF8
Write-Host "✅ Script wrapper principal créé à la racine" -ForegroundColor Green

# Création du script de désinstallation
Write-Host "🗑️  Création du script de désinstallation..." -ForegroundColor Yellow

$uninstallScript = @"
#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script de désinstallation d'OptiShell
.DESCRIPTION
    Supprime OptiShell du système et retire l'alias
    Compatible Windows 10/11
#>

Write-Host "🗑️  Désinstallation d'OptiShell..." -ForegroundColor Yellow

# Suppression du dossier d'installation
`$installPath = "C:\Program Files\OptiShell"
if (Test-Path `$installPath) {
    Remove-Item -Path `$installPath -Recurse -Force
    Write-Host "✅ Dossier d'installation supprimé" -ForegroundColor Green
}

# Retrait du PATH
`$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
`$newPath = (`$currentPath -split ';' | Where-Object { `$_ -ne `$installPath }) -join ';'
[Environment]::SetEnvironmentVariable("PATH", `$newPath, "Machine")
Write-Host "✅ Retiré du PATH système" -ForegroundColor Green

# Suppression de l'alias du profil
`$profilePath = `$PROFILE.CurrentUserAllHosts
if (Test-Path `$profilePath) {
    `$content = Get-Content `$profilePath -Raw
    
    # Supprimer les blocs OptiShell
    `$patterns = @(
        '# OptiShell Alias[\s\S]*?^}',
        'Set-Alias.*OptiShell.*',
        'function.*OptiShell.*\{[\s\S]*?^}',
        '# OptiShell.*',
        '.*OptiShell.*'
    )
    
    `$newContent = `$content
    `$hasChanges = `$false
    
    foreach (`$pattern in `$patterns) {
        `$originalContent = `$newContent
        `$newContent = `$newContent -replace `$pattern, ''
        if (`$originalContent -ne `$newContent) {
            `$hasChanges = `$true
        }
    }
    
    if (`$hasChanges) {
        # Nettoyer les lignes vides multiples
        `$newContent = `$newContent -replace '\n\s*\n\s*\n+', "`n`n"
        `$newContent = `$newContent.Trim()
        
        # Si le contenu est vide, créer un profil minimal
        if ([string]::IsNullOrWhiteSpace(`$newContent)) {
            `$newContent = "# Profil PowerShell - Nettoyé après désinstallation OptiShell"
        }
        
        `$newContent | Out-File -FilePath `$profilePath -Encoding UTF8 -NoNewline
        Write-Host "✅ Profil PowerShell nettoyé" -ForegroundColor Green
    } else {
        Write-Host "✅ Aucune modification nécessaire du profil" -ForegroundColor Green
    }
}

Write-Host "✅ Désinstallation terminée" -ForegroundColor Green
Write-Host "Redémarrez PowerShell pour que les changements prennent effet" -ForegroundColor Yellow
"@

# Création du script de désinstallation à la racine du projet
$projectUninstallPath = Join-Path $projectRoot "uninstall.ps1"
$uninstallScript | Out-File -FilePath $projectUninstallPath -Encoding UTF8
Write-Host "✅ Script de désinstallation créé à la racine" -ForegroundColor Green

# Ajout au PATH système
Write-Host "🔗 Ajout au PATH système..." -ForegroundColor Yellow

$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
if ($currentPath -notlike "*$installPath*") {
    $newPath = "$currentPath;$installPath"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, "Machine")
    Write-Host "✅ Dossier ajouté au PATH système" -ForegroundColor Green
} else {
    Write-Host "✅ Dossier déjà présent dans le PATH" -ForegroundColor Green
}

# Création de l'alias PowerShell
Write-Host "🔗 Création de l'alias PowerShell..." -ForegroundColor Yellow

$profilePath = $PROFILE.CurrentUserAllHosts
$profileDir = Split-Path -Parent $profilePath

# Création du dossier du profil s'il n'existe pas
if (!(Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
}

# Contenu à ajouter au profil
$profileContent = @"

# Alias OptiShell
if (Test-Path "$installPath\OptiShell.ps1") {
    Set-Alias -Name OptiShell -Value "$installPath\OptiShell.ps1" -Scope Global
}
"@

# Vérification si l'alias existe déjà dans le profil
if (Test-Path $profilePath) {
    $existingContent = Get-Content $profilePath -Raw
    if ($existingContent -notlike "*OptiShell*") {
        Add-Content -Path $profilePath -Value $profileContent
        Write-Host "✅ Alias ajouté au profil PowerShell" -ForegroundColor Green
    } else {
        Write-Host "✅ Alias déjà présent dans le profil" -ForegroundColor Green
    }
} else {
    $profileContent | Out-File -FilePath $profilePath -Encoding UTF8
    Write-Host "✅ Profil PowerShell créé avec l'alias" -ForegroundColor Green
}

# Création de la documentation d'installation
Write-Host "📚 Création de la documentation d'installation..." -ForegroundColor Yellow

$installReadme = @"
# OptiShell - Installation Windows 10/11

## Installation terminée avec succès !

### Utilisation

Pour utiliser OptiShell, ouvrez PowerShell en tant qu'administrateur et tapez :

```powershell
OptiShell
```

### Fichiers installés

- **Dossier d'installation** : C:\Program Files\OptiShell
- **Script principal** : C:\Program Files\OptiShell\Scripts\Run-Optimize.ps1
- **Modules** : C:\Program Files\OptiShell\Modules\
- **Alias** : OptiShell (disponible dans PowerShell)

### Désinstallation

Pour désinstaller OptiShell, utilisez l'option 99 du menu principal :

```powershell
OptiShell
# Puis choisir l'option 99
```

Ou exécutez directement :

```powershell
C:\Program Files\OptiShell\Uninstall-OptiShell.ps1
```

### Notes importantes

1. **Redémarrez PowerShell** après l'installation pour que l'alias soit disponible
2. **Privilèges administrateur** requis pour l'exécution
3. **Profil PowerShell** modifié pour inclure l'alias
4. **Optimisé pour Windows 10/11** avec PowerShell 5.1+

### Support

En cas de problème, vérifiez que :
- PowerShell est exécuté en tant qu'administrateur
- Le dossier C:\Program Files\OptiShell existe
- L'alias est présent dans votre profil PowerShell
- Vous utilisez Windows 10/11 avec PowerShell 5.1+

Installation effectuée le : $(Get-Date)
"@

$installReadmePath = Join-Path $installPath "INSTALLATION-README.md"
$installReadme | Out-File -FilePath $installReadmePath -Encoding UTF8
Write-Host "✅ Documentation d'installation créée" -ForegroundColor Green

# Intégration Windows automatique
Write-Host ""
Write-Host "🔧 Intégration Windows en cours..." -ForegroundColor Yellow

try {
    # Charger le module d'intégration Windows
    $integrationModulePath = Join-Path $installPath "Modules\Windows-Integration.ps1"
    if (Test-Path $integrationModulePath) {
        . $integrationModulePath
        
        # Exécuter l'intégration complète
        $integrationSuccess = Add-OptiShellToPowerMenu
        
        if ($integrationSuccess) {
            Write-Host "✅ Intégration Windows terminée avec succès" -ForegroundColor Green
            Write-Host "   • Menu contextuel du bureau configuré" -ForegroundColor White
            Write-Host "   • Menu Démarrer mis à jour" -ForegroundColor White
            Write-Host "   • Menu Win+X configuré" -ForegroundColor White
        } else {
            Write-Host "⚠️  Intégration Windows partiellement réussie" -ForegroundColor Yellow
            Write-Host "   Vous pourrez la configurer manuellement via le menu principal" -ForegroundColor White
        }
    } else {
        Write-Host "⚠️  Module d'intégration Windows introuvable" -ForegroundColor Yellow
        Write-Host "   L'intégration pourra être configurée manuellement" -ForegroundColor White
    }
} catch {
    Write-Host "⚠️  Erreur lors de l'intégration Windows : $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host "   L'intégration pourra être configurée manuellement via le menu principal" -ForegroundColor White
}

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                    INSTALLATION TERMINÉE                     ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "✅ OptiShell a été installé avec succès !" -ForegroundColor Green
Write-Host ""
Write-Host "📁 Dossier d'installation : C:\Program Files\OptiShell" -ForegroundColor White
Write-Host "🔗 Alias créé : OptiShell" -ForegroundColor White
Write-Host "🖥️  Optimisé pour : Windows 10/11" -ForegroundColor White
Write-Host ""
Write-Host "🚀 Pour utiliser OptiShell :" -ForegroundColor Yellow
Write-Host "1. Redémarrez PowerShell" -ForegroundColor White
Write-Host "2. Ouvrez PowerShell en tant qu'administrateur" -ForegroundColor White
Write-Host "3. Tapez : OptiShell" -ForegroundColor White
Write-Host ""
Write-Host "📋 Fichiers créés :" -ForegroundColor Yellow
Write-Host "  - C:\Program Files\OptiShell\OptiShell.ps1 (wrapper principal)" -ForegroundColor White
Write-Host "  - C:\Program Files\OptiShell\INSTALLATION-README.md (documentation)" -ForegroundColor White
Write-Host "  - C:\Program Files\OptiShell\Scripts\ (scripts principaux)" -ForegroundColor White
Write-Host "  - C:\Program Files\OptiShell\Modules\ (tous les modules d'optimisation)" -ForegroundColor White
Write-Host "  - $projectRoot\OptiShell.ps1 (wrapper principal à la racine)" -ForegroundColor White
Write-Host "  - $projectRoot\uninstall.ps1 (désinstallation à la racine)" -ForegroundColor White
Write-Host ""
Write-Host "⚠️  IMPORTANT : Redémarrez PowerShell pour que l'alias soit disponible" -ForegroundColor Yellow
Write-Host ""

# Nettoyage des fichiers temporaires à la racine
Write-Host "🧹 Nettoyage des fichiers temporaires..." -ForegroundColor Yellow

# Suppression du script wrapper principal à la racine
if (Test-Path $projectWrapperPath) {
    Remove-Item -Path $projectWrapperPath -Force
    Write-Host "✅ Fichier OptiShell.ps1 supprimé de la racine" -ForegroundColor Green
}

# Suppression du script de désinstallation à la racine
if (Test-Path $projectUninstallPath) {
    Remove-Item -Path $projectUninstallPath -Force
    Write-Host "✅ Fichier uninstall.ps1 supprimé de la racine" -ForegroundColor Green
}

Write-Host ""
Write-Host "🎯 Installation terminée avec succès !" -ForegroundColor Green
Write-Host ""
Read-Host "Appuyez sur Entree pour terminer"
