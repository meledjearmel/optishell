#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script de test pour l'intégration Windows d'OptiShell
.DESCRIPTION
    Teste l'intégration d'OptiShell dans les menus Windows
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║              TEST INTÉGRATION WINDOWS OPTISHELL             ║" -ForegroundColor Blue
Write-Host "║                        Version 1.0                          ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

# Vérification des privilèges administrateur
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    Write-Host "❌ ERREUR : Ce script nécessite des privilèges administrateur" -ForegroundColor Red
    Write-Host "   Relancez PowerShell en tant qu'administrateur" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "💡 L'intégration Windows nécessite des droits administrateur pour :" -ForegroundColor Cyan
    Write-Host "   • Modifier le registre Windows" -ForegroundColor White
    Write-Host "   • Créer des raccourcis système" -ForegroundColor White
    Write-Host "   • Accéder aux dossiers système" -ForegroundColor White
    exit 1
}

Write-Host "✅ Privilèges administrateur confirmés" -ForegroundColor Green
Write-Host ""

# Vérification du module d'intégration
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$integrationModule = Join-Path $scriptPath "Modules\Windows-Integration.ps1"

if (-not (Test-Path $integrationModule)) {
    Write-Host "❌ ERREUR : Module Windows-Integration.ps1 introuvable" -ForegroundColor Red
    Write-Host "   Chemin attendu : $integrationModule" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Module d'intégration trouvé" -ForegroundColor Green
Write-Host ""

# Chargement du module
try {
    . $integrationModule
    Write-Host "✅ Module d'intégration chargé avec succès" -ForegroundColor Green
}
catch {
    Write-Host "❌ ERREUR lors du chargement du module : $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Fonction de test pour vérifier l'état actuel
function Test-CurrentIntegration {
    Write-Host ""
    Write-Host "🔍 ÉTAT ACTUEL DE L'INTÉGRATION" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    
    # Test du menu contextuel
    $desktopMenu = Test-Path "HKCR:\Directory\Background\shell\OptiShell"
    Write-Host "Menu contextuel bureau : " -NoNewline -ForegroundColor Yellow
    Write-Host $(if ($desktopMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($desktopMenu) { "Green" } else { "Red" })
    
    # Test du menu Démarrer
    $startMenu = Test-Path "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\OptiShell"
    Write-Host "Menu Démarrer : " -NoNewline -ForegroundColor Yellow
    Write-Host $(if ($startMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($startMenu) { "Green" } else { "Red" })
    
    # Test du menu Win+X
    $winXMenu = Test-Path "$env:LOCALAPPDATA\Microsoft\Windows\WinX\Group3\OptiShell.lnk"
    Write-Host "Menu Win+X : " -NoNewline -ForegroundColor Yellow
    Write-Host $(if ($winXMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($winXMenu) { "Green" } else { "Red" })
    
    # Test des scripts
    $scriptsPath = Join-Path $scriptPath "WindowsIntegration"
    $scripts = Test-Path $scriptsPath
    Write-Host "Scripts d'intégration : " -NoNewline -ForegroundColor Yellow
    Write-Host $(if ($scripts) { "✅ Présents" } else { "❌ Absents" }) -ForegroundColor $(if ($scripts) { "Green" } else { "Red" })
    
    if ($scripts) {
        $scriptFiles = @(
            "OptimizeAndRestart.bat",
            "OptimizeAndShutdown.bat", 
            "QuickOptimize.bat"
        )
        
        Write-Host ""
        Write-Host "📄 Détails des scripts :" -ForegroundColor Cyan
        foreach ($script in $scriptFiles) {
            $scriptFile = Join-Path $scriptsPath $script
            $exists = Test-Path $scriptFile
            Write-Host "   $script : " -NoNewline -ForegroundColor Yellow
            Write-Host $(if ($exists) { "✅" } else { "❌" }) -ForegroundColor $(if ($exists) { "Green" } else { "Red" })
        }
    }
    
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    
    return @{
        DesktopMenu = $desktopMenu
        StartMenu = $startMenu
        WinXMenu = $winXMenu
        Scripts = $scripts
    }
}

# Menu de test
while ($true) {
    Write-Host ""
    Write-Host "🧪 TESTS D'INTÉGRATION WINDOWS" -ForegroundColor Blue
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
    Write-Host ""
    Write-Host "1. Vérifier l'état actuel de l'intégration" -ForegroundColor White
    Write-Host "2. Tester l'installation complète" -ForegroundColor White
    Write-Host "3. Tester l'installation du menu contextuel" -ForegroundColor White
    Write-Host "4. Tester l'installation du menu Démarrer" -ForegroundColor White
    Write-Host "5. Tester l'installation du menu Win+X" -ForegroundColor White
    Write-Host "6. Tester la suppression de l'intégration" -ForegroundColor Yellow
    Write-Host "7. Ouvrir le menu d'intégration complet" -ForegroundColor Green
    Write-Host "0. Quitter" -ForegroundColor Red
    Write-Host ""
    
    $choice = Read-Host "Votre choix"
    
    switch ($choice) {
        "1" {
            $status = Test-CurrentIntegration
            
            Write-Host ""
            if ($status.DesktopMenu -and $status.StartMenu -and $status.WinXMenu -and $status.Scripts) {
                Write-Host "🎉 INTÉGRATION COMPLÈTE DÉTECTÉE !" -ForegroundColor Green
                Write-Host ""
                Write-Host "📋 Vous pouvez maintenant utiliser OptiShell via :" -ForegroundColor Cyan
                Write-Host "   • Clic droit sur le bureau → OptiShell" -ForegroundColor White
                Write-Host "   • Menu Démarrer → OptiShell" -ForegroundColor White
                Write-Host "   • Touches Win+X → OptiShell" -ForegroundColor White
                Write-Host "   • Menu d'alimentation (bouton marche/arrêt)" -ForegroundColor White
            }
            elseif ($status.DesktopMenu -or $status.StartMenu -or $status.WinXMenu) {
                Write-Host "⚠️  INTÉGRATION PARTIELLE DÉTECTÉE" -ForegroundColor Yellow
                Write-Host "   Certains éléments sont installés, d'autres non." -ForegroundColor Yellow
            }
            else {
                Write-Host "ℹ️  AUCUNE INTÉGRATION DÉTECTÉE" -ForegroundColor Cyan
                Write-Host "   OptiShell n'est pas encore intégré dans Windows." -ForegroundColor White
            }
        }
        
        "2" {
            Write-Host ""
            Write-Host "🔧 Test d'installation complète..." -ForegroundColor Green
            Write-Host ""
            Write-Host "⚠️  ATTENTION : Cette opération va :" -ForegroundColor Yellow
            Write-Host "   • Modifier le registre Windows" -ForegroundColor White
            Write-Host "   • Créer des raccourcis dans le menu Démarrer" -ForegroundColor White
            Write-Host "   • Ajouter des entrées au menu Win+X" -ForegroundColor White
            Write-Host "   • Créer des scripts d'intégration" -ForegroundColor White
            Write-Host ""
            
            $confirm = Read-Host "Continuer avec l'installation complète ? (OUI pour confirmer)"
            
            if ($confirm -eq "OUI") {
                try {
                    Write-Host ""
                    Write-Host "🚀 Installation en cours..." -ForegroundColor Cyan
                    
                    $success = Add-OptiShellToPowerMenu
                    if ($success) {
                        Add-OptiShellToWinXMenu
                        Write-Host ""
                        Write-Host "✅ Installation complète terminée !" -ForegroundColor Green
                        
                        # Vérification post-installation
                        Test-CurrentIntegration | Out-Null
                    } else {
                        Write-Host "❌ Échec de l'installation" -ForegroundColor Red
                    }
                }
                catch {
                    Write-Host "❌ Erreur lors de l'installation : $($_.Exception.Message)" -ForegroundColor Red
                }
            }
        }
        
        "3" {
            Write-Host ""
            Write-Host "🖱️  Test d'installation du menu contextuel..." -ForegroundColor Yellow
            
            try {
                $scriptsPath = Join-Path $scriptPath "WindowsIntegration"
                if (!(Test-Path $scriptsPath)) {
                    New-Item -ItemType Directory -Path $scriptsPath -Force | Out-Null
                    Write-Host "Dossier WindowsIntegration créé" -ForegroundColor Cyan
                }
                
                Add-DesktopContextMenu -ScriptsPath $scriptsPath
                Write-Host "✅ Menu contextuel installé" -ForegroundColor Green
                Write-Host ""
                Write-Host "💡 Testez en faisant un clic droit sur le bureau" -ForegroundColor Cyan
            }
            catch {
                Write-Host "❌ Erreur : $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
        "4" {
            Write-Host ""
            Write-Host "🚀 Test d'installation du menu Démarrer..." -ForegroundColor Yellow
            
            try {
                $scriptsPath = Join-Path $scriptPath "WindowsIntegration"
                if (!(Test-Path $scriptsPath)) {
                    New-Item -ItemType Directory -Path $scriptsPath -Force | Out-Null
                    Write-Host "Dossier WindowsIntegration créé" -ForegroundColor Cyan
                }
                
                Add-StartMenuShortcuts -ScriptsPath $scriptsPath
                Write-Host "✅ Raccourcis menu Démarrer installés" -ForegroundColor Green
                Write-Host ""
                Write-Host "💡 Cherchez 'OptiShell' dans le menu Démarrer" -ForegroundColor Cyan
            }
            catch {
                Write-Host "❌ Erreur : $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
        "5" {
            Write-Host ""
            Write-Host "⚡ Test d'installation du menu Win+X..." -ForegroundColor Yellow
            
            try {
                Add-OptiShellToWinXMenu
                Write-Host "💡 Testez avec les touches Windows + X" -ForegroundColor Cyan
            }
            catch {
                Write-Host "❌ Erreur : $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
        "6" {
            Write-Host ""
            Write-Host "🗑️  Test de suppression de l'intégration..." -ForegroundColor Yellow
            Write-Host ""
            Write-Host "⚠️  Cette action va supprimer TOUS les éléments d'intégration :" -ForegroundColor Red
            Write-Host "   • Menu contextuel du bureau" -ForegroundColor White
            Write-Host "   • Raccourcis du menu Démarrer" -ForegroundColor White
            Write-Host "   • Entrée du menu Win+X" -ForegroundColor White
            Write-Host "   • Scripts d'intégration" -ForegroundColor White
            Write-Host ""
            
            $confirm = Read-Host "Confirmer la suppression complète ? (OUI pour confirmer)"
            
            if ($confirm -eq "OUI") {
                Remove-OptiShellIntegration
            }
        }
        
        "7" {
            Write-Host ""
            Write-Host "🎛️  Ouverture du menu d'intégration complet..." -ForegroundColor Green
            Show-WindowsIntegrationMenu
        }
        
        "0" {
            Write-Host ""
            Write-Host "👋 Test terminé !" -ForegroundColor Green
            break
        }
        
        default {
            Write-Host "❌ Choix invalide" -ForegroundColor Red
        }
    }
    
    Write-Host ""
    Write-Host "Appuyez sur Entrée pour continuer..." -ForegroundColor Gray
    Read-Host
}

Write-Host ""
Write-Host "🎯 RÉSUMÉ DES FONCTIONNALITÉS D'INTÉGRATION" -ForegroundColor Blue
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host ""
Write-Host "Une fois l'intégration installée, OptiShell sera accessible via :" -ForegroundColor White
Write-Host ""
Write-Host "🖱️  Menu contextuel (clic droit sur le bureau) :" -ForegroundColor Cyan
Write-Host "   • OptiShell → ⚡ Optimisation rapide" -ForegroundColor White
Write-Host "   • OptiShell → 🔄 Optimiser et redémarrer" -ForegroundColor White
Write-Host "   • OptiShell → 🔴 Optimiser et arrêter" -ForegroundColor White
Write-Host ""
Write-Host "🚀 Menu Démarrer :" -ForegroundColor Cyan
Write-Host "   • OptiShell (menu principal)" -ForegroundColor White
Write-Host "   • Optimisation rapide" -ForegroundColor White
Write-Host "   • Optimiser et redémarrer" -ForegroundColor White
Write-Host "   • Optimiser et arrêter" -ForegroundColor White
Write-Host ""
Write-Host "⚡ Menu Win+X (Windows + X) :" -ForegroundColor Cyan
Write-Host "   • OptiShell (accès rapide administrateur)" -ForegroundColor White
Write-Host ""
Write-Host "🔌 Menu d'alimentation (bouton marche/arrêt) :" -ForegroundColor Cyan
Write-Host "   • Options d'optimisation avant redémarrage/arrêt" -ForegroundColor White
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
