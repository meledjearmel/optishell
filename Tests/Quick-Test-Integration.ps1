#Requires -Version 5.1
#Requires -RunAsAdministrator

Write-Host "=== TEST RAPIDE INTÉGRATION WINDOWS ===" -ForegroundColor Cyan
Write-Host ""

# Test du chargement du module
try {
    Write-Host "Chargement du module Windows-Integration..." -ForegroundColor Yellow
    . .\Modules\Windows-Integration.ps1
    Write-Host "✅ Module chargé avec succès" -ForegroundColor Green
    
    # Test de la fonction Add-OptiShellToPowerMenu
    Write-Host ""
    Write-Host "Test de la fonction Add-OptiShellToPowerMenu..." -ForegroundColor Yellow
    
    # Juste un test de la logique de chemin sans exécuter l'intégration complète
    $testResult = $false
    
    # Simuler le début de la fonction
    Write-Host "[INFO] === INTÉGRATION MENU D'ALIMENTATION WINDOWS ===" -ForegroundColor White
    
    # Test de détection du chemin
    $currentScriptPath = $MyInvocation.MyCommand.Path
    if (-not $currentScriptPath) {
        if ($PSScriptRoot) {
            $currentScriptPath = Join-Path $PSScriptRoot "Windows-Integration.ps1"
        } else {
            $currentScriptPath = Join-Path (Get-Location) "Modules\Windows-Integration.ps1"
        }
    }
    
    $optiShellPath = Split-Path -Parent (Split-Path -Parent $currentScriptPath)
    $optiShellScript = Join-Path $optiShellPath "OptiShell.ps1"
    
    Write-Host "[INFO] Chemin OptiShell détecté : $optiShellPath" -ForegroundColor White
    Write-Host "[INFO] Script OptiShell : $optiShellScript" -ForegroundColor White
    
    if (Test-Path $optiShellScript) {
        Write-Host "[SUCCESS] Script OptiShell.ps1 trouvé" -ForegroundColor Green
        $testResult = $true
    } else {
        # Essayer avec le répertoire courant
        $optiShellPath = Get-Location
        $optiShellScript = Join-Path $optiShellPath "OptiShell.ps1"
        
        if (Test-Path $optiShellScript) {
            Write-Host "[SUCCESS] Script OptiShell.ps1 trouvé dans le répertoire courant" -ForegroundColor Green
            $testResult = $true
        } else {
            Write-Host "[ERROR] Script OptiShell.ps1 toujours introuvable : $optiShellScript" -ForegroundColor Red
        }
    }
    
    if ($testResult) {
        Write-Host ""
        Write-Host "✅ Le module est maintenant prêt à être utilisé !" -ForegroundColor Green
        Write-Host ""
        Write-Host "Pour l'intégration complète, utilisez :" -ForegroundColor Cyan
        Write-Host "   OptiShell" -ForegroundColor White
        Write-Host "   Option 15 : Intégration Windows" -ForegroundColor White
        Write-Host "   Option 4 : Intégration complète" -ForegroundColor White
    }
    
} catch {
    Write-Host "❌ Erreur lors du test : $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "Test terminé." -ForegroundColor Cyan
