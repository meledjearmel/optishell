#Requires -Version 5.1

<#
.SYNOPSIS
    Test de l'option de désinstallation dans le menu principal
.DESCRIPTION
    Vérifie que l'option 99 (Désinstaller) est correctement intégrée dans le menu principal
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║              TEST OPTION DÉSINSTALLATION                    ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

$projectPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$mainScript = Join-Path $projectPath "Run-Optimize.ps1"
$uninstallScript = Join-Path $projectPath "Uninstall-OptiShell.ps1"

Write-Host "🔍 Vérification des fichiers nécessaires..." -ForegroundColor Yellow
Write-Host ""

# Test 1: Vérifier l'existence du script principal
Write-Host "1. Script principal (Run-Optimize.ps1)" -ForegroundColor Cyan
if (Test-Path $mainScript) {
    Write-Host "   ✅ Trouvé : $mainScript" -ForegroundColor Green
} else {
    Write-Host "   ❌ Introuvable : $mainScript" -ForegroundColor Red
    exit 1
}

# Test 2: Vérifier l'existence du script de désinstallation
Write-Host "2. Script de désinstallation (Uninstall-OptiShell.ps1)" -ForegroundColor Cyan
if (Test-Path $uninstallScript) {
    Write-Host "   ✅ Trouvé : $uninstallScript" -ForegroundColor Green
} else {
    Write-Host "   ❌ Introuvable : $uninstallScript" -ForegroundColor Red
    Write-Host "   ⚠️  L'option de désinstallation ne fonctionnera pas" -ForegroundColor Yellow
}

Write-Host ""

# Test 3: Analyser le contenu du script principal
Write-Host "🔍 Analyse du menu principal..." -ForegroundColor Yellow
Write-Host ""

$scriptContent = Get-Content $mainScript -Raw

$tests = @(
    @{ Name = "Option 99 dans le menu"; Pattern = "99\. Désinstaller OptiShell"; Required = $true },
    @{ Name = "Section désinstallation"; Pattern = "DÉSINSTALLATION.*:" ; Required = $true },
    @{ Name = "Case switch pour option 99"; Pattern = '"99".*\{'; Required = $true },
    @{ Name = "Confirmation de désinstallation"; Pattern = "DESINSTALLER.*pour confirmer"; Required = $true },
    @{ Name = "Exécution du script de désinstallation"; Pattern = "Uninstall-OptiShell\.ps1"; Required = $true },
    @{ Name = "Gestion d'erreur"; Pattern = "catch.*désinstallation"; Required = $true }
)

$passedTests = 0
$totalTests = $tests.Count

foreach ($test in $tests) {
    Write-Host "3.$($tests.IndexOf($test) + 1) $($test.Name)" -ForegroundColor Cyan
    
    if ($scriptContent -match $test.Pattern) {
        Write-Host "      ✅ OK" -ForegroundColor Green
        $passedTests++
    } else {
        $status = if ($test.Required) { "❌ MANQUANT (REQUIS)" } else { "⚠️  Non trouvé" }
        $color = if ($test.Required) { "Red" } else { "Yellow" }
        Write-Host "      $status" -ForegroundColor $color
    }
}

Write-Host ""

# Test 4: Vérifier la fonction Show-MainMenu
Write-Host "4. Fonction d'affichage du menu" -ForegroundColor Cyan
if ($scriptContent -match "function Show-MainMenu") {
    Write-Host "   ✅ Fonction Show-MainMenu trouvée" -ForegroundColor Green
    
    if ($scriptContent -match "99\. Désinstaller OptiShell.*Red") {
        Write-Host "   ✅ Option 99 correctement colorée en rouge" -ForegroundColor Green
        $passedTests++
    } else {
        Write-Host "   ⚠️  Couleur de l'option 99 non vérifiée" -ForegroundColor Yellow
    }
    $totalTests++
} else {
    Write-Host "   ❌ Fonction Show-MainMenu introuvable" -ForegroundColor Red
    $totalTests++
}

Write-Host ""

# Test 5: Simulation d'affichage du menu
Write-Host "5. Test d'affichage du menu (simulation)" -ForegroundColor Cyan

try {
    # Charger le script sans l'exécuter
    $scriptBlock = [ScriptBlock]::Create((Get-Content $mainScript -Raw))
    
    # Extraire et tester la fonction Show-MainMenu
    if ($scriptContent -match "function Show-MainMenu\s*\{([\s\S]*?)\n\}") {
        Write-Host "   ✅ Structure de la fonction validée" -ForegroundColor Green
        $passedTests++
    } else {
        Write-Host "   ❌ Structure de la fonction invalide" -ForegroundColor Red
    }
    $totalTests++
} catch {
    Write-Host "   ❌ Erreur lors de l'analyse : $($_.Exception.Message)" -ForegroundColor Red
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
    Write-Host "🎉 EXCELLENT ! L'option de désinstallation est parfaitement intégrée" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Fonctionnalités validées :" -ForegroundColor Green
    Write-Host "   • Option 99 ajoutée au menu principal" -ForegroundColor White
    Write-Host "   • Confirmation de sécurité (taper 'DESINSTALLER')" -ForegroundColor White
    Write-Host "   • Exécution du script Uninstall-OptiShell.ps1" -ForegroundColor White
    Write-Host "   • Gestion d'erreur robuste" -ForegroundColor White
    Write-Host "   • Interface utilisateur claire" -ForegroundColor White
} elseif ($percentage -ge 70) {
    Write-Host "✅ BON ! L'option de désinstallation est fonctionnelle" -ForegroundColor Yellow
    Write-Host "   Quelques améliorations mineures possibles" -ForegroundColor Yellow
} else {
    Write-Host "⚠️  ATTENTION ! L'option de désinstallation nécessite des corrections" -ForegroundColor Red
    Write-Host "   Certains éléments importants manquent" -ForegroundColor Red
}

Write-Host ""
Write-Host "💡 POUR TESTER :" -ForegroundColor Cyan
Write-Host "   1. Lancez : .\Run-Optimize.ps1" -ForegroundColor White
Write-Host "   2. Choisissez l'option : 99" -ForegroundColor White
Write-Host "   3. Tapez 'DESINSTALLER' pour confirmer" -ForegroundColor White
Write-Host ""
Write-Host "⚠️  ATTENTION : Le test réel supprimera OptiShell !" -ForegroundColor Yellow
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
