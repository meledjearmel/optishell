#Requires -Version 5.1

<#
.SYNOPSIS
    Script de test pour les barres de progression OptiShell
.DESCRIPTION
    Démontre les différents types de barres de progression disponibles
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

# Import des utilitaires de progression
$progressUtilsPath = Join-Path $PSScriptRoot "Modules\Progress-Utils.ps1"
if (Test-Path $progressUtilsPath) {
    . $progressUtilsPath
} else {
    Write-Host "❌ ERREUR : Fichier Progress-Utils.ps1 non trouvé" -ForegroundColor Red
    Write-Host "   Chemin attendu : $progressUtilsPath" -ForegroundColor Yellow
    exit 1
}

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                TEST DES BARRES DE PROGRESSION                ║" -ForegroundColor Cyan
Write-Host "║                        OptiShell v1.0                       ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Menu de sélection
Write-Host "Choisissez le type de test à effectuer :" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Démonstration complète (tous les types)" -ForegroundColor White
Write-Host "2. Barre de progression simple" -ForegroundColor White
Write-Host "3. Indicateur rotatif (spinner)" -ForegroundColor White
Write-Host "4. Progression de fichiers" -ForegroundColor White
Write-Host "5. Progression de données" -ForegroundColor White
Write-Host "6. Progression multi-étapes" -ForegroundColor White
Write-Host "7. Minuteur de progression" -ForegroundColor White
Write-Host "8. Test du module Clean-Temp avec progression" -ForegroundColor White
Write-Host "0. Quitter" -ForegroundColor Red
Write-Host ""

$choice = Read-Host "Votre choix"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "🚀 Lancement de la démonstration complète..." -ForegroundColor Green
        Write-Host ""
        Test-ProgressBars
    }
    
    "2" {
        Write-Host ""
        Write-Host "📊 Test de la barre de progression simple :" -ForegroundColor Green
        Write-Host ""
        for ($i = 1; $i -le 20; $i++) {
            Show-ProgressBar -CurrentStep $i -TotalSteps 20 -TaskName "Test Simple" -Status "Étape $i/20"
            Start-Sleep -Milliseconds 200
        }
    }
    
    "3" {
        Write-Host ""
        Write-Host "🔄 Test de l'indicateur rotatif :" -ForegroundColor Green
        Write-Host ""
        Show-SpinnerProgress -Message "Traitement en cours..." -Duration 5
        Show-SpinnerProgress -Message "Analyse des fichiers..." -Duration 3
        Show-SpinnerProgress -Message "Finalisation..." -Duration 2
    }
    
    "4" {
        Write-Host ""
        Write-Host "📁 Test de la progression de fichiers :" -ForegroundColor Green
        Write-Host ""
        $testFiles = @(
            "document1.txt", "image.jpg", "video.mp4", "archive.zip", 
            "config.ini", "data.xml", "log.txt", "backup.bak",
            "script.ps1", "readme.md"
        )
        
        for ($i = 0; $i -lt $testFiles.Length; $i++) {
            Show-FileProgress -CurrentFile ($i + 1) -TotalFiles $testFiles.Length -FileName $testFiles[$i] -Action "Traitement"
            Start-Sleep -Milliseconds 400
        }
    }
    
    "5" {
        Write-Host ""
        Write-Host "💾 Test de la progression de données :" -ForegroundColor Green
        Write-Host ""
        $totalSize = 1024 * 1024 * 250  # 250 MB
        for ($i = 1; $i -le 25; $i++) {
            $processed = ($totalSize / 25) * $i
            Show-DataProgress -ProcessedSize $processed -TotalSize $totalSize -TaskName "Nettoyage cache"
            Start-Sleep -Milliseconds 150
        }
    }
    
    "6" {
        Write-Host ""
        Write-Host "📋 Test de la progression multi-étapes :" -ForegroundColor Green
        Write-Host ""
        $steps = @(
            "Initialisation du système",
            "Analyse des fichiers temporaires",
            "Nettoyage des caches",
            "Optimisation de la mémoire",
            "Vérification de la sécurité",
            "Génération du rapport final"
        )
        
        for ($i = 0; $i -lt $steps.Length; $i++) {
            Show-MultiStepProgress -Steps $steps -CurrentStepIndex $i
            Start-Sleep -Seconds 2
        }
        
        # Affichage final avec toutes les étapes terminées
        Show-MultiStepProgress -Steps $steps -CurrentStepIndex $steps.Length
    }
    
    "7" {
        Write-Host ""
        Write-Host "⏱️  Test du minuteur de progression :" -ForegroundColor Green
        Write-Host ""
        Show-TimerProgress -Duration 10 -TaskName "Scan antivirus rapide"
    }
    
    "8" {
        Write-Host ""
        Write-Host "🧹 Test du module Clean-Temp avec progression :" -ForegroundColor Green
        Write-Host ""
        Write-Host "⚠️  ATTENTION : Ce test va exécuter le nettoyage réel !" -ForegroundColor Yellow
        Write-Host "Des fichiers temporaires peuvent être supprimés." -ForegroundColor Yellow
        Write-Host ""
        $confirm = Read-Host "Continuer ? (O/N)"
        
        if ($confirm -eq "O" -or $confirm -eq "o") {
            # Import du système de logs
            $runOptimizePath = Join-Path $PSScriptRoot "Run-Optimize.ps1"
            if (Test-Path $runOptimizePath) {
                # Extraction des fonctions de log du script principal
                $logScript = Get-Content $runOptimizePath | Where-Object { $_ -match "function Add-LogEntry|Global:" }
                if ($logScript) {
                    Invoke-Expression ($logScript -join "`n")
                }
            }
            
            # Définir les variables globales de log si elles n'existent pas
            if (-not $Global:LogFile) {
                $Global:LogFile = Join-Path $PSScriptRoot "Logs\test-progress-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
                $Global:LogEntries = @()
                
                # Créer le dossier Logs s'il n'existe pas
                $logsDir = Join-Path $PSScriptRoot "Logs"
                if (!(Test-Path $logsDir)) {
                    New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
                }
                
                # Fonction Add-LogEntry simplifiée pour le test
                function Add-LogEntry {
                    param(
                        [string]$Message,
                        [string]$Type = "INFO"
                    )
                    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
                    $logEntry = "[$timestamp] [$Type] $Message"
                    Write-Host $logEntry -ForegroundColor $(if ($Type -eq "SUCCESS") { "Green" } elseif ($Type -eq "ERROR") { "Red" } else { "White" })
                    $Global:LogEntries += $logEntry
                    Add-Content -Path $Global:LogFile -Value $logEntry
                }
            }
            
            # Exécuter le module de nettoyage
            $cleanTempPath = Join-Path $PSScriptRoot "Modules\Clean-Temp.ps1"
            if (Test-Path $cleanTempPath) {
                & $cleanTempPath
            } else {
                Write-Host "❌ Module Clean-Temp.ps1 non trouvé" -ForegroundColor Red
            }
        } else {
            Write-Host "Test annulé." -ForegroundColor Yellow
        }
    }
    
    "0" {
        Write-Host ""
        Write-Host "👋 Au revoir !" -ForegroundColor Green
    }
    
    default {
        Write-Host ""
        Write-Host "❌ Choix invalide. Veuillez sélectionner un numéro entre 0 et 8." -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "✅ Test terminé !" -ForegroundColor Green
Write-Host ""
