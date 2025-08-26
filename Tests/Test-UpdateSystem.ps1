#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Test du système de mise à jour OptiShell
.DESCRIPTION
    Teste les fonctionnalités de détection et gestion des mises à jour
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                TEST SYSTÈME DE MISE À JOUR                  ║" -ForegroundColor Blue
Write-Host "║                      OptiShell v2.0                         ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

# Vérification des privilèges administrateur
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    Write-Host "❌ ERREUR : Ce script nécessite des privilèges administrateur" -ForegroundColor Red
    Write-Host "   Relancez PowerShell en tant qu'administrateur" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Privilèges administrateur confirmés" -ForegroundColor Green
Write-Host ""

# Chemin vers le gestionnaire de versions
$scriptPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$versionManagerPath = Join-Path $scriptPath "Modules\Version-Manager.ps1"

if (-not (Test-Path $versionManagerPath)) {
    Write-Host "❌ ERREUR : Module Version-Manager.ps1 introuvable" -ForegroundColor Red
    Write-Host "   Chemin attendu : $versionManagerPath" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Module Version-Manager.ps1 trouvé" -ForegroundColor Green
Write-Host ""

# Chargement du module
try {
    . $versionManagerPath
    Write-Host "✅ Module gestionnaire de versions chargé" -ForegroundColor Green
}
catch {
    Write-Host "❌ Erreur lors du chargement du module : $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Menu de test
while ($true) {
    Write-Host ""
    Write-Host "🧪 TESTS DU SYSTÈME DE MISE À JOUR" -ForegroundColor Blue
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
    Write-Host ""
    Write-Host "1. Afficher les informations de version" -ForegroundColor White
    Write-Host "2. Vérifier l'installation existante" -ForegroundColor White
    Write-Host "3. Tester la détection de mise à jour" -ForegroundColor White
    Write-Host "4. Simuler une sauvegarde" -ForegroundColor White
    Write-Host "5. Test complet du processus de mise à jour (simulation)" -ForegroundColor Green
    Write-Host "6. Créer un fichier de version de test" -ForegroundColor Yellow
    Write-Host "7. Supprimer le fichier de version de test" -ForegroundColor Yellow
    Write-Host "0. Quitter" -ForegroundColor Red
    Write-Host ""
    
    $choice = Read-Host "Votre choix"
    
    switch ($choice) {
        "1" {
            Write-Host ""
            Write-Host "📊 Informations de version :" -ForegroundColor Cyan
            Show-VersionInfo
        }
        
        "2" {
            Write-Host ""
            Write-Host "🔍 Vérification de l'installation existante..." -ForegroundColor Yellow
            
            $installed = Get-InstalledVersion
            if ($installed) {
                Write-Host "✅ Installation détectée :" -ForegroundColor Green
                Write-Host "   Version : v$($installed.Version)" -ForegroundColor White
                Write-Host "   Date d'installation : $($installed.InstallDate)" -ForegroundColor White
                Write-Host "   Chemin : $($installed.InstallPath)" -ForegroundColor White
            } else {
                Write-Host "❌ Aucune installation détectée" -ForegroundColor Red
            }
        }
        
        "3" {
            Write-Host ""
            Write-Host "🔄 Test de détection de mise à jour..." -ForegroundColor Yellow
            
            $updateInfo = Test-IsUpdate
            
            Write-Host "Résultat de la détection :" -ForegroundColor Cyan
            Write-Host "   Est une mise à jour : $($updateInfo.IsUpdate)" -ForegroundColor White
            Write-Host "   Chemin d'installation : $($updateInfo.InstallPath)" -ForegroundColor White
            
            if ($updateInfo.ExistingVersion) {
                Write-Host "   Version existante : v$($updateInfo.ExistingVersion.Version)" -ForegroundColor White
                Write-Host "   Version plus récente : $($updateInfo.IsNewer)" -ForegroundColor White
            } else {
                Write-Host "   Aucune version existante détectée" -ForegroundColor Yellow
            }
        }
        
        "4" {
            Write-Host ""
            Write-Host "💾 Test de sauvegarde..." -ForegroundColor Yellow
            
            $installPath = "C:\Program Files\OptiShell"
            if (Test-Path $installPath) {
                Write-Host "Installation existante détectée, test de sauvegarde..." -ForegroundColor Cyan
                
                $confirm = Read-Host "Créer une vraie sauvegarde ? (O/N)"
                if ($confirm -eq "O" -or $confirm -eq "o") {
                    $backupPath = Backup-ExistingInstallation -InstallPath $installPath
                    if ($backupPath) {
                        Write-Host "✅ Sauvegarde créée : $backupPath" -ForegroundColor Green
                    } else {
                        Write-Host "❌ Échec de la sauvegarde" -ForegroundColor Red
                    }
                }
            } else {
                Write-Host "❌ Aucune installation à sauvegarder" -ForegroundColor Red
            }
        }
        
        "5" {
            Write-Host ""
            Write-Host "🎯 Test complet du processus de mise à jour (simulation)..." -ForegroundColor Green
            Write-Host ""
            
            # Étape 1 : Vérification
            Write-Host "Étape 1 : Vérification de l'installation existante" -ForegroundColor Cyan
            $updateInfo = Test-IsUpdate
            
            if ($updateInfo.IsUpdate) {
                Write-Host "✅ Installation existante détectée" -ForegroundColor Green
                Show-UpdateInfo -UpdateInfo $updateInfo
                
                Write-Host ""
                Write-Host "⚠️  SIMULATION - Aucune action réelle ne sera effectuée" -ForegroundColor Yellow
                Write-Host ""
                
                $simulate = Read-Host "Continuer avec la simulation ? (O/N)"
                if ($simulate -eq "O" -or $simulate -eq "o") {
                    Write-Host ""
                    Write-Host "📋 Simulation du processus :" -ForegroundColor Cyan
                    Write-Host "   1. ✅ Sauvegarde de l'installation (simulée)" -ForegroundColor Green
                    Write-Host "   2. ✅ Arrêt des processus OptiShell (simulé)" -ForegroundColor Green
                    Write-Host "   3. ✅ Suppression de l'ancienne version (simulée)" -ForegroundColor Green
                    Write-Host "   4. ✅ Installation de la nouvelle version (simulée)" -ForegroundColor Green
                    Write-Host "   5. ✅ Sauvegarde des informations de version (simulée)" -ForegroundColor Green
                    Write-Host ""
                    Write-Host "🎉 Simulation terminée avec succès !" -ForegroundColor Green
                }
            } else {
                Write-Host "✅ Nouvelle installation détectée" -ForegroundColor Green
                Write-Host "   Aucune mise à jour nécessaire" -ForegroundColor White
            }
        }
        
        "6" {
            Write-Host ""
            Write-Host "📝 Création d'un fichier de version de test..." -ForegroundColor Yellow
            
            $testInstallPath = "C:\Program Files\OptiShell"
            
            if (!(Test-Path $testInstallPath)) {
                Write-Host "Création du dossier de test : $testInstallPath" -ForegroundColor Cyan
                try {
                    New-Item -ItemType Directory -Path $testInstallPath -Force | Out-Null
                    Write-Host "✅ Dossier créé" -ForegroundColor Green
                }
                catch {
                    Write-Host "❌ Erreur lors de la création du dossier : $($_.Exception.Message)" -ForegroundColor Red
                    continue
                }
            }
            
            # Créer un fichier de version de test avec une version antérieure
            $testVersion = @{
                Version = "1.0.0"
                BuildDate = "2025-08-20"
                InstallDate = "2025-08-20 10:00:00"
                InstallPath = $testInstallPath
            }
            
            $versionFile = Join-Path $testInstallPath "VERSION.txt"
            try {
                $testVersion | ConvertTo-Json -Depth 2 | Out-File -FilePath $versionFile -Encoding UTF8
                Write-Host "✅ Fichier de version de test créé : $versionFile" -ForegroundColor Green
                Write-Host "   Version de test : v$($testVersion.Version)" -ForegroundColor White
            }
            catch {
                Write-Host "❌ Erreur lors de la création du fichier : $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
        "7" {
            Write-Host ""
            Write-Host "🗑️  Suppression du fichier de version de test..." -ForegroundColor Yellow
            
            $testInstallPath = "C:\Program Files\OptiShell"
            $versionFile = Join-Path $testInstallPath "VERSION.txt"
            
            if (Test-Path $versionFile) {
                try {
                    Remove-Item -Path $versionFile -Force
                    Write-Host "✅ Fichier de version de test supprimé" -ForegroundColor Green
                }
                catch {
                    Write-Host "❌ Erreur lors de la suppression : $($_.Exception.Message)" -ForegroundColor Red
                }
            } else {
                Write-Host "❌ Aucun fichier de version de test trouvé" -ForegroundColor Red
            }
            
            # Supprimer le dossier de test s'il est vide
            if ((Test-Path $testInstallPath) -and ((Get-ChildItem $testInstallPath).Count -eq 0)) {
                try {
                    Remove-Item -Path $testInstallPath -Force
                    Write-Host "✅ Dossier de test supprimé" -ForegroundColor Green
                }
                catch {
                    Write-Host "⚠️  Dossier de test non supprimé (peut contenir d'autres fichiers)" -ForegroundColor Yellow
                }
            }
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
Write-Host "🎯 RÉSUMÉ DES FONCTIONNALITÉS DE MISE À JOUR" -ForegroundColor Blue
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host ""
Write-Host "✅ Fonctionnalités implémentées :" -ForegroundColor Green
Write-Host "   • Détection automatique des installations existantes" -ForegroundColor White
Write-Host "   • Comparaison de versions" -ForegroundColor White
Write-Host "   • Sauvegarde automatique avant mise à jour" -ForegroundColor White
Write-Host "   • Suppression sécurisée de l'ancienne version" -ForegroundColor White
Write-Host "   • Préservation des logs utilisateur" -ForegroundColor White
Write-Host "   • Suivi des versions avec fichier VERSION.txt" -ForegroundColor White
Write-Host ""
Write-Host "🚀 Le système de mise à jour est prêt à être utilisé !" -ForegroundColor Green
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue



