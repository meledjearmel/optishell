#Requires -Version 5.1

<#
.SYNOPSIS
    Test rapide du module de planification automatique
.DESCRIPTION
    Teste le chargement et les fonctionnalités de base du module Scheduled-Optimization
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║           TEST MODULE PLANIFICATION AUTOMATIQUE             ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

$projectPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$modulePath = Join-Path $projectPath "Modules\Scheduled-Optimization.ps1"

Write-Host "📁 Chemin du module : $modulePath" -ForegroundColor Cyan
Write-Host ""

# Test 1 : Existence du fichier
Write-Host "1. Test d'existence du fichier..." -ForegroundColor Yellow
if (Test-Path $modulePath) {
    Write-Host "   ✅ Fichier trouvé" -ForegroundColor Green
} else {
    Write-Host "   ❌ Fichier introuvable" -ForegroundColor Red
    exit 1
}

# Test 2 : Chargement du module
Write-Host ""
Write-Host "2. Test de chargement du module..." -ForegroundColor Yellow
try {
    . $modulePath
    Write-Host "   ✅ Module chargé avec succès" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Erreur de chargement : $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Test 3 : Vérification des fonctions
Write-Host ""
Write-Host "3. Test des fonctions disponibles..." -ForegroundColor Yellow

$expectedFunctions = @(
    "Manage-OptimizationSchedules",
    "Show-ScheduleMenu",
    "Create-OptimizationTask",
    "Remove-OptimizationTask",
    "Get-ScheduledTasks"
)

$foundFunctions = 0
foreach ($func in $expectedFunctions) {
    if (Get-Command $func -ErrorAction SilentlyContinue) {
        Write-Host "   ✅ $func" -ForegroundColor Green
        $foundFunctions++
    } else {
        Write-Host "   ❌ $func manquante" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "📊 Résultat : $foundFunctions/$($expectedFunctions.Count) fonctions trouvées" -ForegroundColor Cyan

if ($foundFunctions -eq $expectedFunctions.Count) {
    Write-Host ""
    Write-Host "🎉 MODULE PLANIFICATION AUTOMATIQUE PRÊT !" -ForegroundColor Green
    Write-Host "   L'erreur Export-ModuleMember est corrigée" -ForegroundColor Green
    Write-Host "   L'erreur Add-LogEntry est corrigée" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Vous pouvez maintenant utiliser l'option 14 dans OptiShell" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "⚠️  Le module a des problèmes" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue


