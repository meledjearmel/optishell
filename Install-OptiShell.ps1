#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script d'installation d'OptiShell
.DESCRIPTION
    Installe OptiShell comme une commande système accessible depuis PowerShell
    Crée un alias et ajoute le dossier au PATH système
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                    INSTALLATION OPTISHELL                   ║" -ForegroundColor Cyan
Write-Host "║                        Version 1.0                          ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Vérification de l'intégrité du projet
Write-Host "Vérification de l'intégrité du projet..." -ForegroundColor Yellow

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$mainScript = Join-Path $scriptPath "Run-Optimize.ps1"
$modulesPath = Join-Path $scriptPath "Modules"

# Vérification des fichiers requis
$requiredFiles = @(
    "Run-Optimize.ps1",
    "Modules\Clean-Temp.ps1",
    "Modules\Clean-UpdateCache.ps1",
    "Modules\Optimize-Startup.ps1",
    "Modules\Optimize-Services.ps1",
    "Modules\Optimize-Memory.ps1",
    "Modules\System-Maintenance.ps1",
    "Modules\Security-Check.ps1",
    "Modules\Get-SystemInfo.ps1",
    "Modules\Background-Optimization.ps1",
    "Modules\Generate-Report.ps1"
)

$missingFiles = @()
foreach ($file in $requiredFiles) {
    $filePath = Join-Path $scriptPath $file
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
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

Write-Host "✅ Tous les fichiers requis sont présents" -ForegroundColor Green
Write-Host ""

# Création du script wrapper OptiShell.ps1
Write-Host "Création du script wrapper..." -ForegroundColor Yellow

$wrapperScript = @"
#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Wrapper pour OptiShell
.DESCRIPTION
    Lance le script principal d'optimisation Windows
#>

# Chemin vers le script principal
`$scriptPath = Split-Path -Parent `$MyInvocation.MyCommand.Path
`$mainScript = Join-Path `$scriptPath "Run-Optimize.ps1"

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

$wrapperPath = Join-Path $scriptPath "OptiShell.ps1"
$wrapperScript | Out-File -FilePath $wrapperPath -Encoding UTF8

Write-Host "✅ Script wrapper créé : OptiShell.ps1" -ForegroundColor Green

# Création du dossier d'installation système
Write-Host "Création du dossier d'installation système..." -ForegroundColor Yellow

$installPath = "C:\Program Files\OptiShell"
if (!(Test-Path $installPath)) {
    New-Item -ItemType Directory -Path $installPath -Force | Out-Null
}

# Copie des fichiers vers le dossier d'installation
Write-Host "Copie des fichiers vers le dossier d'installation..." -ForegroundColor Yellow

# Copie du script principal
Copy-Item -Path $mainScript -Destination $installPath -Force

# Copie du dossier Modules
$installModulesPath = Join-Path $installPath "Modules"
if (Test-Path $installModulesPath) {
    Remove-Item -Path $installModulesPath -Recurse -Force
}
Copy-Item -Path $modulesPath -Destination $installPath -Recurse -Force

# Création du script wrapper dans le dossier d'installation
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
#>

# Chemin vers le script principal
`$scriptPath = Split-Path -Parent `$MyInvocation.MyCommand.Path
`$mainScript = Join-Path `$scriptPath "Run-Optimize.ps1"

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

Write-Host "✅ Fichiers copiés vers : $installPath" -ForegroundColor Green

# Ajout au PATH système
Write-Host "Ajout au PATH système..." -ForegroundColor Yellow

$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
if ($currentPath -notlike "*$installPath*") {
    $newPath = "$currentPath;$installPath"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, "Machine")
    Write-Host "✅ Dossier ajouté au PATH système" -ForegroundColor Green
} else {
    Write-Host "✅ Dossier déjà présent dans le PATH" -ForegroundColor Green
}

# Création de l'alias PowerShell
Write-Host "Création de l'alias PowerShell..." -ForegroundColor Yellow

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

# Création du fichier de désinstallation
Write-Host "Création du script de désinstallation..." -ForegroundColor Yellow

$uninstallScript = @"
#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script de désinstallation d'OptiShell
.DESCRIPTION
    Supprime OptiShell du système et retire l'alias
#>

Write-Host "Désinstallation d'OptiShell..." -ForegroundColor Yellow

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
    `$content = Get-Content `$profilePath
    `$newContent = `$content | Where-Object { `$_ -notlike "*OptiShell*" }
    `$newContent | Out-File -FilePath `$profilePath -Encoding UTF8
    Write-Host "✅ Alias retiré du profil PowerShell" -ForegroundColor Green
}

Write-Host "✅ Désinstallation terminée" -ForegroundColor Green
Write-Host "Redémarrez PowerShell pour que les changements prennent effet" -ForegroundColor Yellow
"@

$uninstallPath = Join-Path $scriptPath "Uninstall-OptiShell.ps1"
$uninstallScript | Out-File -FilePath $uninstallPath -Encoding UTF8

Write-Host "✅ Script de désinstallation créé : Uninstall-OptiShell.ps1" -ForegroundColor Green

# Création du fichier README d'installation
$installReadme = @"
# OptiShell - Installation

## Installation terminée avec succès !

### Utilisation

Pour utiliser OptiShell, ouvrez PowerShell en tant qu'administrateur et tapez :

```powershell
OptiShell
```

### Fichiers installés

- **Dossier d'installation** : C:\Program Files\OptiShell
- **Script principal** : C:\Program Files\OptiShell\Run-Optimize.ps1
- **Modules** : C:\Program Files\OptiShell\Modules\
- **Alias** : OptiShell (disponible dans PowerShell)

### Désinstallation

Pour désinstaller OptiShell, exécutez :

```powershell
.\Uninstall-OptiShell.ps1
```

### Notes importantes

1. **Redémarrez PowerShell** après l'installation pour que l'alias soit disponible
2. **Privilèges administrateur** requis pour l'exécution
3. **Profil PowerShell** modifié pour inclure l'alias

### Support

En cas de problème, vérifiez que :
- PowerShell est exécuté en tant qu'administrateur
- Le dossier C:\Program Files\OptiShell existe
- L'alias est présent dans votre profil PowerShell

Installation effectuée le : $(Get-Date)
"@

$installReadmePath = Join-Path $scriptPath "INSTALLATION-README.md"
$installReadme | Out-File -FilePath $installReadmePath -Encoding UTF8

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                    INSTALLATION TERMINÉE                     ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "✅ OptiShell a été installé avec succès !" -ForegroundColor Green
Write-Host ""
Write-Host "📁 Dossier d'installation : C:\Program Files\OptiShell" -ForegroundColor White
Write-Host "🔗 Alias créé : OptiShell" -ForegroundColor White
Write-Host ""
Write-Host "🚀 Pour utiliser OptiShell :" -ForegroundColor Yellow
Write-Host "1. Redémarrez PowerShell" -ForegroundColor White
Write-Host "2. Ouvrez PowerShell en tant qu'administrateur" -ForegroundColor White
Write-Host "3. Tapez : OptiShell" -ForegroundColor White
Write-Host ""
Write-Host "📋 Fichiers créés :" -ForegroundColor Yellow
Write-Host "  - OptiShell.ps1 (wrapper local)" -ForegroundColor White
Write-Host "  - Uninstall-OptiShell.ps1 (désinstallation)" -ForegroundColor White
Write-Host "  - INSTALLATION-README.md (documentation)" -ForegroundColor White
Write-Host ""
Write-Host "⚠️  IMPORTANT : Redémarrez PowerShell pour que l'alias soit disponible" -ForegroundColor Yellow
Write-Host ""
Read-Host "Appuyez sur Entrée pour terminer"
