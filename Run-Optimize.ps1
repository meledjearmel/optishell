#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script principal d'optimisation Windows
.DESCRIPTION
    Script de nettoyage et d'optimisation complet pour Windows
    Inclut : nettoyage temporaires, optimisation démarrage, services, mémoire, maintenance système et sécurité
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

# Configuration
$ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$ModulesPath = Join-Path $ScriptPath "Modules"
$LogsPath = Join-Path $ScriptPath "Logs"

# Création des dossiers si ils n'existent pas
if (!(Test-Path $ModulesPath)) { New-Item -ItemType Directory -Path $ModulesPath -Force | Out-Null }
if (!(Test-Path $LogsPath)) { New-Item -ItemType Directory -Path $LogsPath -Force | Out-Null }

# Variables globales
$Global:OptimizationLog = @()
$Global:StartTime = Get-Date
$Global:LogFile = Join-Path $LogsPath "optimize-log-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"

# Fonction pour ajouter des entrées au log
function Add-LogEntry {
    param(
        [string]$Message,
        [string]$Type = "INFO"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Type] $Message"
    $Global:OptimizationLog += $logEntry
    Write-Host $logEntry -ForegroundColor $(if ($Type -eq "ERROR") { "Red" } elseif ($Type -eq "SUCCESS") { "Green" } else { "White" })
}

# Fonction pour afficher le menu principal
function Show-MainMenu {
    Clear-Host
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║                    OPTIMISATION WINDOWS                     ║" -ForegroundColor Cyan
    Write-Host "║                        Version 1.0                          ║" -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Choisissez une option :" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Optimisation complète (tous les modules)" -ForegroundColor White
    Write-Host "2. Nettoyage fichiers temporaires" -ForegroundColor White
    Write-Host "3. Nettoyage cache Windows Update" -ForegroundColor White
    Write-Host "4. Optimisation programmes de démarrage" -ForegroundColor White
    Write-Host "5. Optimisation des services" -ForegroundColor White
    Write-Host "6. Optimisation mémoire et processus" -ForegroundColor White
    Write-Host "7. Maintenance système (SFC, DISM, CHKDSK)" -ForegroundColor White
    Write-Host "8. Vérification sécurité" -ForegroundColor White
    Write-Host "9. Informations système détaillées" -ForegroundColor White
    Write-Host "10. Optimisation en arrière-plan (non-intrusive)" -ForegroundColor Green
    Write-Host "11. Afficher le dernier rapport" -ForegroundColor White
    Write-Host "0. Quitter" -ForegroundColor Red
    Write-Host ""
}

# Fonction pour exécuter un module spécifique
function Invoke-Module {
    param(
        [string]$ModuleName,
        [string]$ModuleFile
    )
    $modulePath = Join-Path $ModulesPath $ModuleFile
    if (Test-Path $modulePath) {
        Add-LogEntry "Exécution du module : $ModuleName"
        try {
            & $modulePath
            Add-LogEntry "Module $ModuleName terminé avec succès" "SUCCESS"
        }
        catch {
            Add-LogEntry "Erreur lors de l'exécution du module $ModuleName : $($_.Exception.Message)" "ERROR"
        }
    }
    else {
        Add-LogEntry "Module $ModuleFile introuvable" "ERROR"
    }
}

# Fonction pour l'optimisation complète
function Start-CompleteOptimization {
    Add-LogEntry "=== DÉBUT OPTIMISATION COMPLÈTE ===" "INFO"
    
    # Chargement et exécution de tous les modules
    Invoke-Module "Nettoyage temporaires" "Clean-Temp.ps1"
    Invoke-Module "Nettoyage cache Windows Update" "Clean-UpdateCache.ps1"
    Invoke-Module "Optimisation démarrage" "Optimize-Startup.ps1"
    Invoke-Module "Optimisation services" "Optimize-Services.ps1"
    Invoke-Module "Optimisation mémoire" "Optimize-Memory.ps1"
    Invoke-Module "Maintenance système" "System-Maintenance.ps1"
    Invoke-Module "Vérification sécurité" "Security-Check.ps1"
    Invoke-Module "Génération rapport" "Generate-Report.ps1"
    
    Add-LogEntry "=== OPTIMISATION COMPLÈTE TERMINÉE ===" "SUCCESS"
}

# Fonction pour afficher le dernier rapport
function Show-LastReport {
    $reports = Get-ChildItem -Path $LogsPath -Filter "optimize-log-*.txt" | Sort-Object LastWriteTime -Descending
    if ($reports.Count -gt 0) {
        $latestReport = $reports[0].FullName
        Write-Host "Dernier rapport : $latestReport" -ForegroundColor Yellow
        Write-Host ""
        Get-Content $latestReport | Select-Object -Last 20
    }
    else {
        Write-Host "Aucun rapport trouvé." -ForegroundColor Red
    }
}

# Boucle principale du menu
do {
    Show-MainMenu
    $choice = Read-Host "Votre choix"
    
    switch ($choice) {
        "1" {
            Write-Host ""
            Write-Host "⚠️  ATTENTION : L'optimisation complète peut prendre plusieurs minutes." -ForegroundColor Yellow
            Write-Host "Assurez-vous de sauvegarder vos travaux en cours." -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Start-CompleteOptimization
            }
        }
        "2" { 
            Write-Host ""
            Write-Host "⚠️  ATTENTION : Le nettoyage des fichiers temporaires peut fermer certaines applications." -ForegroundColor Yellow
            Write-Host "Sauvegardez vos travaux en cours avant de continuer." -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Invoke-Module "Nettoyage temporaires" "Clean-Temp.ps1"
            }
        }
        "3" { 
            Write-Host ""
            Write-Host "⚠️  ATTENTION : Le nettoyage du cache Windows Update arrête temporairement les services Windows Update." -ForegroundColor Yellow
            Write-Host "Cela peut prendre quelques minutes." -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Invoke-Module "Nettoyage cache Windows Update" "Clean-UpdateCache.ps1"
            }
        }
        "4" { 
            Write-Host ""
            Write-Host "⚠️  ATTENTION : L'optimisation des programmes de démarrage modifie le registre Windows." -ForegroundColor Yellow
            Write-Host "Certains programmes peuvent ne plus se lancer automatiquement." -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Invoke-Module "Optimisation démarrage" "Optimize-Startup.ps1"
            }
        }
        "5" { 
            Write-Host ""
            Write-Host "⚠️  ATTENTION : L'optimisation des services peut arrêter des services système." -ForegroundColor Yellow
            Write-Host "Cela peut affecter certaines fonctionnalités Windows." -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Invoke-Module "Optimisation services" "Optimize-Services.ps1"
            }
        }
        "6" { 
            Write-Host ""
            Write-Host "⚠️  ATTENTION : L'optimisation mémoire peut fermer des processus en cours." -ForegroundColor Yellow
            Write-Host "Sauvegardez vos travaux avant de continuer." -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Invoke-Module "Optimisation mémoire" "Optimize-Memory.ps1"
            }
        }
        "7" { 
            Write-Host ""
            Write-Host "⚠️  ATTENTION : La maintenance système peut prendre 10-30 minutes." -ForegroundColor Yellow
            Write-Host "SFC et DISM peuvent être longs à s'exécuter." -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Invoke-Module "Maintenance système" "System-Maintenance.ps1"
            }
        }
        "8" { 
            Write-Host ""
            Write-Host "⚠️  ATTENTION : La vérification sécurité peut lancer un scan antivirus." -ForegroundColor Yellow
            Write-Host "Cela peut ralentir temporairement le système." -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Invoke-Module "Vérification sécurité" "Security-Check.ps1"
            }
        }
        "9" { Invoke-Module "Informations système détaillées" "Get-SystemInfo.ps1" }
        "10" { Invoke-Module "Optimisation en arrière-plan" "Background-Optimization.ps1" }
        "11" { Show-LastReport }
        "0" { 
            Write-Host "Au revoir !" -ForegroundColor Green
            exit 
        }
        default {
            Write-Host "Choix invalide. Appuyez sur une touche pour continuer..." -ForegroundColor Red
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
    }
    
    if ($choice -ne "0") {
        Write-Host ""
        Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    }
} while ($choice -ne "0")
