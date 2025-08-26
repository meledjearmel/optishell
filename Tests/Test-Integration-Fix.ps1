#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Test des corrections d'intégration Windows
.DESCRIPTION
    Vérifie que les corrections apportées au module d'intégration fonctionnent
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                TEST DES CORRECTIONS D'INTÉGRATION           ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "🔧 Test des corrections apportées..." -ForegroundColor Yellow
Write-Host ""

# Test 1 : Vérification du lecteur HKCR
Write-Host "1. Test du lecteur HKCR :" -ForegroundColor Cyan
try {
    if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
        New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT | Out-Null
        Write-Host "   ✅ Lecteur HKCR créé avec succès" -ForegroundColor Green
    } else {
        Write-Host "   ✅ Lecteur HKCR déjà disponible" -ForegroundColor Green
    }
    
    # Test d'accès
    if (Test-Path "HKCR:\Directory") {
        Write-Host "   ✅ Accès HKCR:\Directory confirmé" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Impossible d'accéder à HKCR:\Directory" -ForegroundColor Red
    }
} catch {
    Write-Host "   ❌ Erreur avec HKCR : $($_.Exception.Message)" -ForegroundColor Red
}

# Test 2 : Chargement du module corrigé
Write-Host ""
Write-Host "2. Test du module d'intégration corrigé :" -ForegroundColor Cyan
try {
    . .\Modules\Windows-Integration.ps1
    Write-Host "   ✅ Module chargé sans erreur" -ForegroundColor Green
    
    # Vérifier les fonctions
    $functions = @("Add-OptiShellToPowerMenu", "Add-DesktopContextMenu", "Add-OptiShellToWinXMenu")
    foreach ($func in $functions) {
        if (Get-Command $func -ErrorAction SilentlyContinue) {
            Write-Host "   ✅ Fonction $func disponible" -ForegroundColor Green
        } else {
            Write-Host "   ❌ Fonction $func manquante" -ForegroundColor Red
        }
    }
} catch {
    Write-Host "   ❌ Erreur de chargement : $($_.Exception.Message)" -ForegroundColor Red
}

# Test 3 : Test de détection de chemin
Write-Host ""
Write-Host "3. Test de détection des chemins :" -ForegroundColor Cyan
try {
    # Simuler la logique de détection de chemin
    $currentScriptPath = $MyInvocation.MyCommand.Path
    if (-not $currentScriptPath) {
        if ($PSScriptRoot) {
            $currentScriptPath = Join-Path $PSScriptRoot "Windows-Integration.ps1"
        } else {
            $currentScriptPath = Join-Path (Get-Location) "Modules\Windows-Integration.ps1"
        }
    }
    
    Write-Host "   📁 Script actuel : $currentScriptPath" -ForegroundColor White
    
    $optiShellPath = Split-Path -Parent (Split-Path -Parent $currentScriptPath)
    Write-Host "   📁 Chemin OptiShell détecté : $optiShellPath" -ForegroundColor White
    
    $optiShellScript = Join-Path $optiShellPath "OptiShell.ps1"
    if (Test-Path $optiShellScript) {
        Write-Host "   ✅ OptiShell.ps1 trouvé : $optiShellScript" -ForegroundColor Green
    } else {
        # Fallback
        $optiShellPath = Get-Location
        $optiShellScript = Join-Path $optiShellPath "OptiShell.ps1"
        if (Test-Path $optiShellScript) {
            Write-Host "   ✅ OptiShell.ps1 trouvé (fallback) : $optiShellScript" -ForegroundColor Green
        } else {
            Write-Host "   ❌ OptiShell.ps1 non trouvé" -ForegroundColor Red
        }
    }
} catch {
    Write-Host "   ❌ Erreur de détection : $($_.Exception.Message)" -ForegroundColor Red
}

# Test 4 : Vérification des dossiers Win+X
Write-Host ""
Write-Host "4. Test des dossiers Win+X :" -ForegroundColor Cyan
$winXPath = "$env:LOCALAPPDATA\Microsoft\Windows\WinX"
$group3Path = "$winXPath\Group3"

if (Test-Path $group3Path) {
    Write-Host "   ✅ Dossier Win+X Group3 trouvé : $group3Path" -ForegroundColor Green
} else {
    Write-Host "   ❌ Dossier Win+X Group3 introuvable : $group3Path" -ForegroundColor Red
    Write-Host "   💡 Cela peut être normal sur certains systèmes" -ForegroundColor Yellow
}

# Résumé
Write-Host ""
Write-Host "📋 RÉSUMÉ DES CORRECTIONS APPORTÉES :" -ForegroundColor Yellow
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Yellow
Write-Host ""
Write-Host "✅ Corrections implémentées :" -ForegroundColor Green
Write-Host "   • Création automatique du lecteur HKCR" -ForegroundColor White
Write-Host "   • Détection robuste des chemins de fichiers" -ForegroundColor White
Write-Host "   • Gestion des cas où MyInvocation.MyCommand.Path est null" -ForegroundColor White
Write-Host "   • Fallback vers le répertoire courant" -ForegroundColor White
Write-Host "   • Validation des chemins avant utilisation" -ForegroundColor White
Write-Host ""
Write-Host "🚀 L'intégration devrait maintenant fonctionner !" -ForegroundColor Green
Write-Host ""
Write-Host "Pour tester l'intégration complète :" -ForegroundColor Cyan
Write-Host "   OptiShell → Option 15 → Option 4" -ForegroundColor White
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Yellow
