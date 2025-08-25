#Requires -Version 5.1

<#
.SYNOPSIS
    Script de test pour vérifier l'intégrité du projet d'optimisation
.DESCRIPTION
    Vérifie que tous les modules sont présents et que la structure est correcte
#>

Write-Host "=== TEST D'INTÉGRITÉ DU PROJET D'OPTIMISATION ===" -ForegroundColor Cyan
Write-Host ""

# Vérification de la structure des dossiers
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$modulesPath = Join-Path $scriptPath "Modules"
$logsPath = Join-Path $scriptPath "Logs"

Write-Host "Vérification de la structure des dossiers..." -ForegroundColor Yellow

# Vérification du dossier Modules
if (Test-Path $modulesPath) {
    Write-Host "✓ Dossier Modules : OK" -ForegroundColor Green
} else {
    Write-Host "✗ Dossier Modules : MANQUANT" -ForegroundColor Red
}

# Vérification du dossier Logs
if (Test-Path $logsPath) {
    Write-Host "✓ Dossier Logs : OK" -ForegroundColor Green
} else {
    Write-Host "✗ Dossier Logs : MANQUANT" -ForegroundColor Red
}

Write-Host ""

# Vérification des modules
Write-Host "Vérification des modules..." -ForegroundColor Yellow

$requiredModules = @(
    "Clean-Temp.ps1",
    "Clean-UpdateCache.ps1", 
    "Optimize-Startup.ps1",
    "Optimize-Services.ps1",
    "Optimize-Memory.ps1",
    "System-Maintenance.ps1",
    "Security-Check.ps1",
    "Get-SystemInfo.ps1",
    "Background-Optimization.ps1",
    "Generate-Report.ps1"
)

$missingModules = @()

foreach ($module in $requiredModules) {
    $modulePath = Join-Path $modulesPath $module
    if (Test-Path $modulePath) {
        Write-Host "✓ $module : OK" -ForegroundColor Green
    } else {
        Write-Host "✗ $module : MANQUANT" -ForegroundColor Red
        $missingModules += $module
    }
}

Write-Host ""

# Vérification des scripts principaux
Write-Host "Vérification des scripts principaux..." -ForegroundColor Yellow

$mainScripts = @(
    "Run-Optimize.ps1",
    "Install-OptiShell.ps1",
    "Uninstall-OptiShell.ps1",
    "OptiShell.ps1"
)

foreach ($script in $mainScripts) {
    $scriptFullPath = Join-Path $scriptPath $script
    if (Test-Path $scriptFullPath) {
        Write-Host "✓ $script : OK" -ForegroundColor Green
    } else {
        Write-Host "✗ $script : MANQUANT" -ForegroundColor Red
    }
}

Write-Host ""

# Vérification du README
Write-Host "Vérification de la documentation..." -ForegroundColor Yellow
$readmePath = Join-Path $scriptPath "README.md"
if (Test-Path $readmePath) {
    Write-Host "✓ README.md : OK" -ForegroundColor Green
} else {
    Write-Host "✗ README.md : MANQUANT" -ForegroundColor Red
}

Write-Host ""

# Résumé
Write-Host "=== RÉSUMÉ DU TEST ===" -ForegroundColor Cyan

if ($missingModules.Count -eq 0) {
    Write-Host "✅ TOUS LES FICHIERS SONT PRÉSENTS" -ForegroundColor Green
    Write-Host ""
    Write-Host "Le projet est prêt à être utilisé !" -ForegroundColor Green
    Write-Host ""
    Write-Host "Pour lancer l'optimisation :" -ForegroundColor Yellow
    Write-Host "1. Ouvrez PowerShell en tant qu'administrateur" -ForegroundColor White
    Write-Host "2. Naviguez vers ce dossier" -ForegroundColor White
    Write-Host "3. Exécutez : .\Run-Optimize.ps1" -ForegroundColor White
} else {
    Write-Host "❌ FICHIERS MANQUANTS DÉTECTÉS" -ForegroundColor Red
    Write-Host ""
    Write-Host "Modules manquants :" -ForegroundColor Red
    foreach ($module in $missingModules) {
        Write-Host "  - $module" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Veuillez recréer les fichiers manquants avant utilisation." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
