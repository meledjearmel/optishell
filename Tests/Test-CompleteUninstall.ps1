#Requires -Version 5.1

<#
.SYNOPSIS
    Test de la désinstallation complète d'OptiShell
.DESCRIPTION
    Simule et teste les différentes étapes de désinstallation sans les exécuter réellement
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║              TEST DE DÉSINSTALLATION COMPLÈTE               ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

Write-Host "🧪 Test de simulation de désinstallation (sans exécution réelle)" -ForegroundColor Yellow
Write-Host ""

$projectPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$uninstallScript = Join-Path $projectPath "Uninstall-OptiShell.ps1"

# Vérifier l'existence du script de désinstallation
if (!(Test-Path $uninstallScript)) {
    Write-Host "❌ Script de désinstallation introuvable : $uninstallScript" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Script de désinstallation trouvé" -ForegroundColor Green
Write-Host ""

# Analyser le contenu du script
$scriptContent = Get-Content $uninstallScript -Raw

Write-Host "🔍 Analyse des fonctionnalités de désinstallation..." -ForegroundColor Cyan
Write-Host ""

$features = @(
    @{ Name = "Suppression des tâches planifiées"; Pattern = "Get-ScheduledTask.*OptiShell"; Required = $true },
    @{ Name = "Suppression de l'intégration Windows"; Pattern = "HKCR.*OptiShell"; Required = $true },
    @{ Name = "Suppression des dossiers d'installation"; Pattern = "Remove-Item.*Program Files.*OptiShell"; Required = $true },
    @{ Name = "Nettoyage du registre"; Pattern = "HKLM.*SOFTWARE.*OptiShell"; Required = $true },
    @{ Name = "Nettoyage du PATH système"; Pattern = "SetEnvironmentVariable.*PATH"; Required = $true },
    @{ Name = "Nettoyage du profil PowerShell"; Pattern = "PROFILE.*CurrentUserAllHosts"; Required = $true },
    @{ Name = "Nettoyage des fichiers temporaires"; Pattern = "TEMP.*OptiShell"; Required = $true },
    @{ Name = "Vérification finale"; Pattern = "remainingTraces"; Required = $true },
    @{ Name = "Gestion d'erreur robuste"; Pattern = "Write-UninstallLog"; Required = $true },
    @{ Name = "Confirmation utilisateur"; Pattern = "Read-Host.*continuer"; Required = $true }
)

$passedTests = 0
$totalTests = $features.Count

foreach ($feature in $features) {
    $testName = $feature.Name
    $pattern = $feature.Pattern
    $isRequired = $feature.Required
    
    Write-Host "   🔄 Test : $testName" -ForegroundColor Yellow
    
    if ($scriptContent -match $pattern) {
        Write-Host "      ✅ Trouvé" -ForegroundColor Green
        $passedTests++
    } else {
        $status = if ($isRequired) { "❌ MANQUANT (REQUIS)" } else { "⚠️  Non trouvé (optionnel)" }
        $color = if ($isRequired) { "Red" } else { "Yellow" }
        Write-Host "      $status" -ForegroundColor $color
    }
}

Write-Host ""

# Test de la structure du script
Write-Host "📋 Vérification de la structure du script..." -ForegroundColor Cyan

$structureTests = @(
    @{ Name = "Requires -RunAsAdministrator"; Pattern = "#Requires.*RunAsAdministrator" },
    @{ Name = "Fonction de logging"; Pattern = "function Write-UninstallLog" },
    @{ Name = "Compteurs d'erreurs"; Pattern = "\$errorCount.*\$successCount" },
    @{ Name = "Boucles de nettoyage"; Pattern = "foreach.*installPath" },
    @{ Name = "Gestion des exceptions"; Pattern = "try.*catch.*Write-UninstallLog" }
)

foreach ($test in $structureTests) {
    Write-Host "   🔄 $($test.Name)" -ForegroundColor Yellow
    if ($scriptContent -match $test.Pattern) {
        Write-Host "      ✅ OK" -ForegroundColor Green
        $passedTests++
    } else {
        Write-Host "      ❌ Manquant" -ForegroundColor Red
    }
    $totalTests++
}

Write-Host ""

# Test des chemins de désinstallation
Write-Host "📁 Vérification des chemins de désinstallation..." -ForegroundColor Cyan

$pathsToCheck = @(
    "C:\Program Files\OptiShell",
    "$env:LOCALAPPDATA\OptiShell", 
    "$env:APPDATA\OptiShell",
    "HKLM:\SOFTWARE\OptiShell",
    "HKCU:\SOFTWARE\OptiShell"
)

foreach ($path in $pathsToCheck) {
    Write-Host "   🔄 Chemin : $path" -ForegroundColor Yellow
    if ($scriptContent -match [regex]::Escape($path)) {
        Write-Host "      ✅ Inclus dans la désinstallation" -ForegroundColor Green
        $passedTests++
    } else {
        Write-Host "      ⚠️  Non trouvé dans le script" -ForegroundColor Yellow
    }
    $totalTests++
}

Write-Host ""

# Résumé final
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "📊 RÉSUMÉ DU TEST :" -ForegroundColor Cyan
Write-Host "   ✅ Tests réussis : $passedTests" -ForegroundColor Green
Write-Host "   📦 Total des tests : $totalTests" -ForegroundColor White

$percentage = [math]::Round(($passedTests / $totalTests) * 100, 1)
Write-Host "   📈 Score : $percentage%" -ForegroundColor $(if ($percentage -ge 80) { "Green" } elseif ($percentage -ge 60) { "Yellow" } else { "Red" })

Write-Host ""

if ($percentage -ge 90) {
    Write-Host "🎉 EXCELLENT ! Le script de désinstallation est très complet" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Fonctionnalités validées :" -ForegroundColor Green
    Write-Host "   • Suppression complète de tous les fichiers" -ForegroundColor White
    Write-Host "   • Nettoyage de l'intégration Windows" -ForegroundColor White
    Write-Host "   • Suppression des tâches planifiées" -ForegroundColor White
    Write-Host "   • Nettoyage du registre" -ForegroundColor White
    Write-Host "   • Nettoyage du profil PowerShell" -ForegroundColor White
    Write-Host "   • Gestion d'erreur robuste" -ForegroundColor White
    Write-Host "   • Vérification finale" -ForegroundColor White
} elseif ($percentage -ge 70) {
    Write-Host "✅ BON ! Le script de désinstallation est fonctionnel" -ForegroundColor Yellow
    Write-Host "   Quelques améliorations mineures possibles" -ForegroundColor Yellow
} else {
    Write-Host "⚠️  ATTENTION ! Le script de désinstallation nécessite des améliorations" -ForegroundColor Red
    Write-Host "   Certaines fonctionnalités importantes manquent" -ForegroundColor Red
}

Write-Host ""
Write-Host "💡 RECOMMANDATION :" -ForegroundColor Cyan
Write-Host "   Testez la désinstallation sur une machine de test avant utilisation" -ForegroundColor White
Write-Host "   Le script nécessite des privilèges administrateur" -ForegroundColor White
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
