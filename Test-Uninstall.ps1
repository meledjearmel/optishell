#Requires -Version 5.1

<#
.SYNOPSIS
    Script de test pour vérifier la désinstallation d'OptiShell
.DESCRIPTION
    Vérifie que la désinstallation fonctionne correctement
#>

Write-Host "=== TEST DE DÉSINSTALLATION OPTISHELL ===" -ForegroundColor Cyan
Write-Host ""

# Vérification de l'existence du script de désinstallation
Write-Host "Vérification du script de désinstallation..." -ForegroundColor Yellow
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$uninstallScript = Join-Path $scriptPath "Uninstall-OptiShell.ps1"

if (Test-Path $uninstallScript) {
    Write-Host "✅ Script de désinstallation trouvé : Uninstall-OptiShell.ps1" -ForegroundColor Green
} else {
    Write-Host "❌ Script de désinstallation manquant" -ForegroundColor Red
    Write-Host "   Le script Uninstall-OptiShell.ps1 n'existe pas" -ForegroundColor Yellow
    exit 1
}

# Vérification de l'installation actuelle
Write-Host ""
Write-Host "Vérification de l'installation actuelle..." -ForegroundColor Yellow
$installPath = "C:\Program Files\OptiShell"

if (Test-Path $installPath) {
    Write-Host "✅ OptiShell est actuellement installé" -ForegroundColor Green
    Write-Host "   Dossier : $installPath" -ForegroundColor White
    
    # Vérification des fichiers installés
    $requiredFiles = @(
        "Run-Optimize.ps1",
        "OptiShell.ps1"
    )
    
    $missingFiles = @()
    foreach ($file in $requiredFiles) {
        $filePath = Join-Path $installPath $file
        if (!(Test-Path $filePath)) {
            $missingFiles += $file
        }
    }
    
    if ($missingFiles.Count -gt 0) {
        Write-Host "⚠️  Installation incomplète détectée" -ForegroundColor Yellow
        Write-Host "   Fichiers manquants :" -ForegroundColor White
        foreach ($file in $missingFiles) {
            Write-Host "     - $file" -ForegroundColor White
        }
    } else {
        Write-Host "✅ Installation complète détectée" -ForegroundColor Green
    }
} else {
    Write-Host "ℹ️  OptiShell n'est pas installé" -ForegroundColor Cyan
    Write-Host "   Aucune désinstallation nécessaire" -ForegroundColor White
}

# Vérification de l'alias
Write-Host ""
Write-Host "Vérification de l'alias PowerShell..." -ForegroundColor Yellow
$alias = Get-Alias -Name "OptiShell" -ErrorAction SilentlyContinue
if ($alias) {
    Write-Host "✅ Alias OptiShell trouvé : $($alias.Definition)" -ForegroundColor Green
} else {
    Write-Host "ℹ️  Aucun alias OptiShell trouvé" -ForegroundColor Cyan
}

# Vérification du PATH
Write-Host ""
Write-Host "Vérification du PATH système..." -ForegroundColor Yellow
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
if ($currentPath -like "*$installPath*") {
    Write-Host "✅ Dossier présent dans le PATH système" -ForegroundColor Green
} else {
    Write-Host "ℹ️  Dossier absent du PATH système" -ForegroundColor Cyan
}

# Instructions de désinstallation
Write-Host ""
Write-Host "=== INSTRUCTIONS DE DÉSINSTALLATION ===" -ForegroundColor Cyan

if (Test-Path $installPath) {
    Write-Host "Pour désinstaller OptiShell :" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Ouvrez PowerShell en tant qu'administrateur" -ForegroundColor White
    Write-Host "2. Naviguez vers ce dossier" -ForegroundColor White
    Write-Host "3. Exécutez : .\Uninstall-OptiShell.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "⚠️  ATTENTION : La désinstallation va supprimer :" -ForegroundColor Red
    Write-Host "   - Le dossier C:\Program Files\OptiShell" -ForegroundColor White
    Write-Host "   - L'alias PowerShell OptiShell" -ForegroundColor White
    Write-Host "   - Les références dans le PATH système" -ForegroundColor White
    Write-Host ""
    Write-Host "🔧 Test de désinstallation :" -ForegroundColor Yellow
    Write-Host "   Après la désinstallation, utilisez : .\Test-Installation.ps1" -ForegroundColor White
    Write-Host "   pour vérifier que tout a été correctement supprimé" -ForegroundColor White
} else {
    Write-Host "ℹ️  Aucune désinstallation nécessaire" -ForegroundColor Cyan
    Write-Host "   OptiShell n'est pas installé sur ce système" -ForegroundColor White
}

Write-Host ""
Write-Host "=== RÉSUMÉ ===" -ForegroundColor Cyan

$status = @{
    "Script de désinstallation" = Test-Path $uninstallScript
    "OptiShell installé" = Test-Path $installPath
    "Alias présent" = $alias -ne $null
    "Dans le PATH" = $currentPath -like "*$installPath*"
}

foreach ($check in $status.GetEnumerator()) {
    $statusText = if ($check.Value) { "✅ OUI" } else { "❌ NON" }
    $color = if ($check.Value) { "Green" } else { "Red" }
    Write-Host "$($check.Key) : $statusText" -ForegroundColor $color
}

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
