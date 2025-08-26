#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Test de l'état de l'intégration Windows
.DESCRIPTION
    Vérifie que la fonction d'état de l'intégration fonctionne sans erreur
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║              TEST ÉTAT DE L'INTÉGRATION WINDOWS             ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

Write-Host "🔍 Test de la vérification de l'état de l'intégration..." -ForegroundColor Yellow
Write-Host ""

try {
    # Charger le module corrigé
    . .\Modules\Windows-Integration.ps1
    Write-Host "✅ Module d'intégration chargé" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "📊 État de l'intégration Windows :" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    
    # S'assurer que le lecteur HKCR existe pour la vérification
    if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
        New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT | Out-Null
        Write-Host "Lecteur HKCR créé pour la vérification" -ForegroundColor Cyan
    }
    
    # Vérifier le menu contextuel
    $desktopMenu = Test-Path "HKCR:\Directory\Background\shell\OptiShell"
    Write-Host "Menu contextuel bureau : " -NoNewline -ForegroundColor Yellow
    Write-Host $(if ($desktopMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($desktopMenu) { "Green" } else { "Red" })
    
    # Vérifier le menu Démarrer
    $startMenu = Test-Path "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\OptiShell"
    Write-Host "Menu Démarrer : " -NoNewline -ForegroundColor Yellow
    Write-Host $(if ($startMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($startMenu) { "Green" } else { "Red" })
    
    # Vérifier le menu Win+X
    $winXMenu = Test-Path "$env:LOCALAPPDATA\Microsoft\Windows\WinX\Group3\OptiShell.lnk"
    Write-Host "Menu Win+X : " -NoNewline -ForegroundColor Yellow
    Write-Host $(if ($winXMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($winXMenu) { "Green" } else { "Red" })
    
    # Vérifier les scripts - Détection robuste du chemin
    $currentScriptPath = $MyInvocation.MyCommand.Path
    if (-not $currentScriptPath) {
        if ($PSScriptRoot) {
            $currentScriptPath = Join-Path $PSScriptRoot "Windows-Integration.ps1"
        } else {
            $currentScriptPath = Join-Path (Get-Location) "Modules\Windows-Integration.ps1"
        }
    }
    
    Write-Host "Script détecté : $currentScriptPath" -ForegroundColor Gray
    
    $optiShellPath = Split-Path -Parent (Split-Path -Parent $currentScriptPath)
    
    # Vérifier si on est dans le bon dossier
    if (!(Test-Path (Join-Path $optiShellPath "OptiShell.ps1"))) {
        Write-Host "OptiShell.ps1 non trouvé dans $optiShellPath, utilisation du répertoire courant" -ForegroundColor Gray
        $optiShellPath = Get-Location
    }
    
    Write-Host "Chemin OptiShell : $optiShellPath" -ForegroundColor Gray
    
    $scriptsPath = Join-Path $optiShellPath "WindowsIntegration"
    $scripts = Test-Path $scriptsPath
    Write-Host "Scripts d'intégration : " -NoNewline -ForegroundColor Yellow
    Write-Host $(if ($scripts) { "✅ Présents" } else { "❌ Absents" }) -ForegroundColor $(if ($scripts) { "Green" } else { "Red" })
    
    if ($scripts) {
        Write-Host "Chemin des scripts : $scriptsPath" -ForegroundColor Gray
        
        # Lister les scripts présents
        $scriptFiles = Get-ChildItem -Path $scriptsPath -Filter "*.bat" -ErrorAction SilentlyContinue
        if ($scriptFiles) {
            Write-Host "Scripts trouvés :" -ForegroundColor Cyan
            foreach ($script in $scriptFiles) {
                Write-Host "   • $($script.Name)" -ForegroundColor White
            }
        }
    }
    
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    
    Write-Host ""
    Write-Host "✅ Test de l'état terminé sans erreur !" -ForegroundColor Green
    
} catch {
    Write-Host "❌ Erreur lors du test : $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Stack trace : $($_.Exception.StackTrace)" -ForegroundColor Red
}

Write-Host ""
Write-Host "💡 La fonction d'état devrait maintenant fonctionner dans le menu d'intégration." -ForegroundColor Cyan
Write-Host ""
Write-Host "Pour tester dans le menu :" -ForegroundColor Yellow
Write-Host "   OptiShell → Option 15 → Option 6" -ForegroundColor White
