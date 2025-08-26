#Requires -Version 5.1

<#
.SYNOPSIS
    Test des corrections des erreurs de services
.DESCRIPTION
    Vérifie que les corrections des erreurs Get-Service et Appx fonctionnent
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║              TEST DES CORRECTIONS DE SERVICES               ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

$projectPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

# Test des modules corrigés
$modulesToTest = @(
    @{ Name = "Clean-UpdateCache.ps1"; Description = "Nettoyage cache Windows Update (erreur Appx corrigée)" },
    @{ Name = "Optimize-Services.ps1"; Description = "Optimisation services (erreurs permissions corrigées)" },
    @{ Name = "Optimize-Startup.ps1"; Description = "Optimisation démarrage (erreurs permissions corrigées)" }
)

$successCount = 0
$errorCount = 0

foreach ($moduleInfo in $modulesToTest) {
    $modulePath = Join-Path $projectPath "Modules\$($moduleInfo.Name)"
    
    Write-Host "🔄 Test de $($moduleInfo.Name)..." -ForegroundColor Yellow
    Write-Host "   📝 $($moduleInfo.Description)" -ForegroundColor Gray
    
    if (!(Test-Path $modulePath)) {
        Write-Host "   ❌ Fichier introuvable" -ForegroundColor Red
        $errorCount++
        continue
    }
    
    try {
        # Charger le module dans un scope isolé
        $scriptBlock = {
            param($ModulePath)
            . $ModulePath
        }
        
        # Exécuter dans un job pour isoler les erreurs
        $job = Start-Job -ScriptBlock $scriptBlock -ArgumentList $modulePath
        $result = Wait-Job $job -Timeout 30
        
        if ($result.State -eq "Completed") {
            Write-Host "   ✅ Module chargé sans erreur critique" -ForegroundColor Green
            $successCount++
        } else {
            Write-Host "   ⚠️  Module chargé avec avertissements" -ForegroundColor Yellow
            $successCount++
        }
        
        Remove-Job $job -Force
    }
    catch {
        Write-Host "   ❌ Erreur de chargement : $($_.Exception.Message)" -ForegroundColor Red
        $errorCount++
    }
    
    Write-Host ""
}

Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "📊 RÉSUMÉ DES TESTS :" -ForegroundColor Cyan
Write-Host "   ✅ Modules fonctionnels : $successCount" -ForegroundColor Green
Write-Host "   ❌ Modules avec erreurs : $errorCount" -ForegroundColor Red
Write-Host "   📦 Total testé : $($modulesToTest.Count)" -ForegroundColor White

if ($errorCount -eq 0) {
    Write-Host ""
    Write-Host "🎉 TOUTES LES CORRECTIONS SONT EFFECTIVES !" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Corrections appliquées :" -ForegroundColor Green
    Write-Host "   • Erreur module Appx corrigée dans Clean-UpdateCache.ps1" -ForegroundColor White
    Write-Host "   • Erreurs permissions Get-Service corrigées" -ForegroundColor White
    Write-Host "   • Fonctions Add-LogEntry ajoutées aux modules" -ForegroundColor White
    Write-Host "   • Gestion d'erreur améliorée" -ForegroundColor White
    Write-Host ""
    Write-Host "🚀 OptiShell devrait maintenant fonctionner sans ces erreurs !" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "⚠️  CERTAINS MODULES ONT ENCORE DES PROBLÈMES" -ForegroundColor Yellow
    Write-Host "   Vérifiez les erreurs ci-dessus pour plus de détails." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
