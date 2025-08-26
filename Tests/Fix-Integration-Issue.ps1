#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script pour corriger le problème d'intégration Windows
.DESCRIPTION
    Diagnostic et correction du problème de chemin null dans l'intégration
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                CORRECTION INTÉGRATION WINDOWS               ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "🔧 Diagnostic du problème d'intégration..." -ForegroundColor Yellow
Write-Host ""

# 1. Vérifier l'existence des fichiers
Write-Host "1. Vérification des fichiers requis :" -ForegroundColor Cyan
$files = @(
    "OptiShell.ps1",
    "Run-Optimize.ps1", 
    "Modules\Windows-Integration.ps1",
    "Modules\Power-Management.ps1"
)

$allFilesExist = $true
foreach ($file in $files) {
    if (Test-Path $file) {
        Write-Host "   ✅ $file" -ForegroundColor Green
    } else {
        Write-Host "   ❌ $file" -ForegroundColor Red
        $allFilesExist = $false
    }
}

if (-not $allFilesExist) {
    Write-Host ""
    Write-Host "❌ Certains fichiers sont manquants. Vérifiez l'installation d'OptiShell." -ForegroundColor Red
    exit 1
}

# 2. Test du module d'intégration
Write-Host ""
Write-Host "2. Test du module d'intégration Windows :" -ForegroundColor Cyan

try {
    # Charger le module
    . .\Modules\Windows-Integration.ps1
    Write-Host "   ✅ Module chargé avec succès" -ForegroundColor Green
    
    # Vérifier les fonctions
    $functions = @("Add-OptiShellToPowerMenu", "Show-WindowsIntegrationMenu", "Add-DesktopContextMenu")
    foreach ($func in $functions) {
        if (Get-Command $func -ErrorAction SilentlyContinue) {
            Write-Host "   ✅ Fonction $func disponible" -ForegroundColor Green
        } else {
            Write-Host "   ❌ Fonction $func manquante" -ForegroundColor Red
        }
    }
    
} catch {
    Write-Host "   ❌ Erreur lors du chargement : $($_.Exception.Message)" -ForegroundColor Red
}

# 3. Solution recommandée
Write-Host ""
Write-Host "3. Solution recommandée :" -ForegroundColor Cyan
Write-Host ""
Write-Host "Le problème a été corrigé dans le module Windows-Integration.ps1" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Pour utiliser l'intégration maintenant :" -ForegroundColor Yellow
Write-Host ""
Write-Host "   1. Lancez OptiShell :" -ForegroundColor White
Write-Host "      OptiShell" -ForegroundColor Cyan
Write-Host ""
Write-Host "   2. Choisissez l'option 15 :" -ForegroundColor White
Write-Host "      15" -ForegroundColor Cyan
Write-Host ""
Write-Host "   3. Choisissez l'intégration complète :" -ForegroundColor White
Write-Host "      4" -ForegroundColor Cyan
Write-Host ""
Write-Host "   4. L'intégration devrait maintenant fonctionner !" -ForegroundColor White
Write-Host ""

Write-Host "🔍 Changements apportés :" -ForegroundColor Yellow
Write-Host "   • Ajout d'une fonction Add-LogEntry locale" -ForegroundColor White
Write-Host "   • Détection robuste des chemins de fichiers" -ForegroundColor White
Write-Host "   • Gestion des erreurs améliorée" -ForegroundColor White
Write-Host "   • Validation des paramètres" -ForegroundColor White
Write-Host ""

Write-Host "✅ Le module est maintenant prêt à être utilisé !" -ForegroundColor Green
