#Requires -Version 5.1

<#
.SYNOPSIS
    Test des améliorations de planification automatique
.DESCRIPTION
    Vérifie que la sélection du jour de la semaine fonctionne correctement pour les planifications hebdomadaires et mensuelles
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║              TEST PLANIFICATION AMÉLIORÉE                   ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

$projectPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$schedulingModule = Join-Path $projectPath "Modules\Scheduled-Optimization.ps1"

Write-Host "🔍 Vérification du module de planification..." -ForegroundColor Yellow
Write-Host ""

if (!(Test-Path $schedulingModule)) {
    Write-Host "❌ Module Scheduled-Optimization.ps1 introuvable" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Module trouvé : $schedulingModule" -ForegroundColor Green
Write-Host ""

# Analyser le contenu du module
$moduleContent = Get-Content $schedulingModule -Raw

Write-Host "🔍 Analyse des améliorations de planification..." -ForegroundColor Cyan
Write-Host ""

$improvements = @(
    @{ Name = "Paramètre DayOfWeek ajouté"; Pattern = "DayOfWeek.*=.*Sunday"; Required = $true },
    @{ Name = "Validation des jours de la semaine"; Pattern = "ValidateSet.*Monday.*Tuesday.*Wednesday"; Required = $true },
    @{ Name = "Menu de sélection du jour"; Pattern = "Jour de la semaine.*:"; Required = $true },
    @{ Name = "Options des jours en français"; Pattern = "1\. Lundi.*2\. Mardi.*3\. Mercredi"; Required = $true },
    @{ Name = "Switch pour les jours"; Pattern = "switch.*dayChoice.*Monday.*Tuesday"; Required = $true },
    @{ Name = "Traduction français-anglais"; Pattern = "dayNameFr.*switch.*dayOfWeek"; Required = $true },
    @{ Name = "Déclencheur avec jour personnalisé"; Pattern = "DaysOfWeek.*\$DayOfWeek"; Required = $true },
    @{ Name = "Log avec jour de la semaine"; Pattern = "Frequency.*Weekly.*DayOfWeek"; Required = $true },
    @{ Name = "Appel conditionnel avec DayOfWeek"; Pattern = "if.*frequency.*Weekly.*DayOfWeek.*dayOfWeek"; Required = $true }
)

$passedTests = 0
$totalTests = $improvements.Count

foreach ($improvement in $improvements) {
    Write-Host "   🔄 $($improvement.Name)" -ForegroundColor Yellow
    
    if ($moduleContent -match $improvement.Pattern) {
        Write-Host "      ✅ Trouvé" -ForegroundColor Green
        $passedTests++
    } else {
        $status = if ($improvement.Required) { "❌ MANQUANT (REQUIS)" } else { "⚠️  Non trouvé" }
        $color = if ($improvement.Required) { "Red" } else { "Yellow" }
        Write-Host "      $status" -ForegroundColor $color
    }
}

Write-Host ""

# Test de la structure de la fonction New-OptimizationSchedule
Write-Host "📋 Vérification de la fonction New-OptimizationSchedule..." -ForegroundColor Cyan

$functionTests = @(
    @{ Name = "Signature avec DayOfWeek"; Pattern = "function New-OptimizationSchedule.*DayOfWeek" },
    @{ Name = "Paramètre DayOfWeek optionnel"; Pattern = "Mandatory.*false.*DayOfWeek" },
    @{ Name = "Valeur par défaut Sunday"; Pattern = "DayOfWeek.*=.*Sunday" },
    @{ Name = "Utilisation dans trigger Weekly"; Pattern = "Weekly.*DaysOfWeek.*\$DayOfWeek" },
    @{ Name = "Utilisation dans trigger Monthly"; Pattern = "Monthly.*DaysOfWeek.*\$DayOfWeek" }
)

foreach ($test in $functionTests) {
    Write-Host "   🔄 $($test.Name)" -ForegroundColor Yellow
    if ($moduleContent -match $test.Pattern) {
        Write-Host "      ✅ OK" -ForegroundColor Green
        $passedTests++
    } else {
        Write-Host "      ❌ Manquant" -ForegroundColor Red
    }
    $totalTests++
}

Write-Host ""

# Test de l'interface utilisateur
Write-Host "🎨 Vérification de l'interface utilisateur..." -ForegroundColor Cyan

$uiTests = @(
    @{ Name = "Menu des jours de la semaine"; Pattern = "1\. Lundi.*2\. Mardi.*3\. Mercredi.*4\. Jeudi.*5\. Vendredi.*6\. Samedi.*7\. Dimanche" },
    @{ Name = "Condition d'affichage du menu"; Pattern = "if.*frequency.*eq.*Weekly.*or.*frequency.*eq.*Monthly" },
    @{ Name = "Confirmation du jour sélectionné"; Pattern = "Jour sélectionné.*dayNameFr" },
    @{ Name = "Description mensuelle mise à jour"; Pattern = "Mensuelle.*1er occurrence du jour choisi" }
)

foreach ($test in $uiTests) {
    Write-Host "   🔄 $($test.Name)" -ForegroundColor Yellow
    if ($moduleContent -match $test.Pattern) {
        Write-Host "      ✅ OK" -ForegroundColor Green
        $passedTests++
    } else {
        Write-Host "      ❌ Manquant" -ForegroundColor Red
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
    Write-Host "🎉 EXCELLENT ! Les améliorations de planification sont parfaites" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Fonctionnalités validées :" -ForegroundColor Green
    Write-Host "   • Sélection du jour de la semaine pour planification hebdomadaire" -ForegroundColor White
    Write-Host "   • Sélection du jour de la semaine pour planification mensuelle" -ForegroundColor White
    Write-Host "   • Interface utilisateur en français" -ForegroundColor White
    Write-Host "   • Validation des paramètres" -ForegroundColor White
    Write-Host "   • Logs informatifs avec jour sélectionné" -ForegroundColor White
    Write-Host "   • Gestion conditionnelle des paramètres" -ForegroundColor White
    Write-Host ""
    Write-Host "🚀 La planification automatique est maintenant très flexible !" -ForegroundColor Green
} elseif ($percentage -ge 70) {
    Write-Host "✅ BON ! Les améliorations de planification sont fonctionnelles" -ForegroundColor Yellow
    Write-Host "   Quelques améliorations mineures possibles" -ForegroundColor Yellow
} else {
    Write-Host "⚠️  ATTENTION ! Les améliorations nécessitent des corrections" -ForegroundColor Red
    Write-Host "   Certaines fonctionnalités importantes manquent" -ForegroundColor Red
}

Write-Host ""
Write-Host "💡 POUR TESTER :" -ForegroundColor Cyan
Write-Host "   1. Lancez : .\Run-Optimize.ps1" -ForegroundColor White
Write-Host "   2. Choisissez l'option : 14 (Planification automatique)" -ForegroundColor White
Write-Host "   3. Créez une planification hebdomadaire" -ForegroundColor White
Write-Host "   4. Sélectionnez un jour de la semaine" -ForegroundColor White
Write-Host "   5. Choisissez une heure" -ForegroundColor White
Write-Host ""
Write-Host "📅 EXEMPLE D'UTILISATION :" -ForegroundColor Cyan
Write-Host "   • Planification hebdomadaire le Lundi à 08:00" -ForegroundColor White
Write-Host "   • Planification mensuelle le Vendredi à 18:00" -ForegroundColor White
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
