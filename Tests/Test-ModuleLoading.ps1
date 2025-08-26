#Requires -Version 5.1

<#
.SYNOPSIS
    Test de chargement des modules OptiShell
.DESCRIPTION
    Vérifie que tous les modules se chargent correctement sans erreur Export-ModuleMember
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                TEST CHARGEMENT DES MODULES                  ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

$projectPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$modulesPath = Join-Path $projectPath "Modules"

$modules = @(
    "Clean-Temp.ps1",
    "Clean-UpdateCache.ps1", 
    "Optimize-Startup.ps1",
    "Optimize-Services.ps1",
    "Optimize-Memory.ps1",
    "System-Maintenance.ps1",
    "Security-Check.ps1",
    "Get-SystemInfo.ps1",
    "Background-Optimization.ps1",
    "Progress-Utils.ps1",
    "Scheduled-Optimization.ps1",
    "Power-Management.ps1",
    "Windows-Integration.ps1",
    "Version-Manager.ps1",
    "Generate-Report.ps1"
)

$successCount = 0
$errorCount = 0

foreach ($module in $modules) {
    $modulePath = Join-Path $modulesPath $module
    
    Write-Host "🔄 Test de $module..." -ForegroundColor Yellow
    
    if (!(Test-Path $modulePath)) {
        Write-Host "   ❌ Fichier introuvable : $modulePath" -ForegroundColor Red
        $errorCount++
        continue
    }
    
    try {
        # Charger le module avec dot-sourcing
        . $modulePath
        Write-Host "   ✅ Chargé avec succès" -ForegroundColor Green
        $successCount++
    }
    catch {
        Write-Host "   ❌ Erreur de chargement : $($_.Exception.Message)" -ForegroundColor Red
        $errorCount++
    }
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "📊 RÉSUMÉ DU TEST :" -ForegroundColor Cyan
Write-Host "   ✅ Modules chargés avec succès : $successCount" -ForegroundColor Green
Write-Host "   ❌ Modules avec erreurs : $errorCount" -ForegroundColor Red
Write-Host "   📦 Total des modules : $($modules.Count)" -ForegroundColor White

if ($errorCount -eq 0) {
    Write-Host ""
    Write-Host "🎉 TOUS LES MODULES SE CHARGENT CORRECTEMENT !" -ForegroundColor Green
    Write-Host "   L'erreur Export-ModuleMember est corrigée." -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "⚠️  CERTAINS MODULES ONT DES PROBLÈMES" -ForegroundColor Yellow
    Write-Host "   Vérifiez les erreurs ci-dessus." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue


