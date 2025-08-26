#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Module de gestion d'alimentation pour OptiShell
.DESCRIPTION
    Gère les options d'optimisation avec redémarrage et arrêt du système
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

# Import des utilitaires de progression
$progressUtilsPath = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "Progress-Utils.ps1"
if (Test-Path $progressUtilsPath) {
    . $progressUtilsPath
}

<#
.SYNOPSIS
    Optimise le système puis redémarre l'ordinateur
.PARAMETER OptimizationType
    Type d'optimisation : Quick, Complete, Background
.PARAMETER DelayMinutes
    Délai avant redémarrage en minutes (défaut: 2)
#>
function Optimize-AndRestart {
    param(
        [Parameter(Mandatory=$false)]
        [ValidateSet("Quick", "Complete", "Background")]
        [string]$OptimizationType = "Complete",
        
        [Parameter(Mandatory=$false)]
        [ValidateRange(1, 60)]
        [int]$DelayMinutes = 2
    )
    
    Add-LogEntry "=== OPTIMISATION AVEC REDÉMARRAGE ==="
    Add-LogEntry "Type d'optimisation : $OptimizationType"
    Add-LogEntry "Délai avant redémarrage : $DelayMinutes minutes"
    
    # Affichage de l'avertissement
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║                    ⚠️  AVERTISSEMENT ⚠️                     ║" -ForegroundColor Red
    Write-Host "╠══════════════════════════════════════════════════════════════╣" -ForegroundColor Red
    Write-Host "║  L'ordinateur sera REDÉMARRÉ après l'optimisation !         ║" -ForegroundColor Red
    Write-Host "║                                                              ║" -ForegroundColor Red
    Write-Host "║  • Sauvegardez tous vos travaux en cours                    ║" -ForegroundColor Red
    Write-Host "║  • Fermez toutes les applications importantes               ║" -ForegroundColor Red
    Write-Host "║  • Le redémarrage aura lieu dans $DelayMinutes minutes après la fin    ║" -ForegroundColor Red
    Write-Host "║                                                              ║" -ForegroundColor Red
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Red
    Write-Host ""
    
    $confirm = Read-Host "Êtes-vous sûr de vouloir continuer ? (OUI pour confirmer)"
    
    if ($confirm -ne "OUI") {
        Add-LogEntry "Optimisation avec redémarrage annulée par l'utilisateur"
        Write-Host "❌ Opération annulée." -ForegroundColor Yellow
        return $false
    }
    
    try {
        # Démarrer l'optimisation
        Write-Host ""
        Write-Host "🚀 Début de l'optimisation..." -ForegroundColor Green
        Add-LogEntry "Début de l'optimisation $OptimizationType"
        
        # Exécuter l'optimisation selon le type
        $scriptPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
        $success = Execute-OptimizationByType -Type $OptimizationType -ScriptPath $scriptPath
        
        if ($success) {
            Add-LogEntry "Optimisation terminée avec succès" "SUCCESS"
            Write-Host "✅ Optimisation terminée avec succès !" -ForegroundColor Green
            
            # Préparation du redémarrage
            Write-Host ""
            Write-Host "🔄 Préparation du redémarrage..." -ForegroundColor Yellow
            Add-LogEntry "Programmation du redémarrage dans $DelayMinutes minutes"
            
            # Créer un message de notification
            $message = "OptiShell : Optimisation terminée. Redémarrage dans $DelayMinutes minutes."
            
            # Afficher le compte à rebours
            Show-RestartCountdown -Minutes $DelayMinutes -Message $message
            
            # Programmer le redémarrage
            $delaySeconds = $DelayMinutes * 60
            shutdown /r /t $delaySeconds /c "OptiShell : Redémarrage après optimisation"
            
            Add-LogEntry "Redémarrage programmé avec succès" "SUCCESS"
            return $true
        }
        else {
            Add-LogEntry "Échec de l'optimisation - redémarrage annulé" "ERROR"
            Write-Host "❌ Échec de l'optimisation. Redémarrage annulé." -ForegroundColor Red
            return $false
        }
    }
    catch {
        Add-LogEntry "Erreur lors de l'optimisation avec redémarrage : $($_.Exception.Message)" "ERROR"
        Write-Host "❌ Erreur : $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

<#
.SYNOPSIS
    Optimise le système puis arrête l'ordinateur
.PARAMETER OptimizationType
    Type d'optimisation : Quick, Complete, Background
.PARAMETER DelayMinutes
    Délai avant arrêt en minutes (défaut: 2)
#>
function Optimize-AndShutdown {
    param(
        [Parameter(Mandatory=$false)]
        [ValidateSet("Quick", "Complete", "Background")]
        [string]$OptimizationType = "Complete",
        
        [Parameter(Mandatory=$false)]
        [ValidateRange(1, 60)]
        [int]$DelayMinutes = 2
    )
    
    Add-LogEntry "=== OPTIMISATION AVEC ARRÊT ==="
    Add-LogEntry "Type d'optimisation : $OptimizationType"
    Add-LogEntry "Délai avant arrêt : $DelayMinutes minutes"
    
    # Affichage de l'avertissement
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║                    ⚠️  AVERTISSEMENT ⚠️                     ║" -ForegroundColor Red
    Write-Host "╠══════════════════════════════════════════════════════════════╣" -ForegroundColor Red
    Write-Host "║  L'ordinateur sera ARRÊTÉ après l'optimisation !            ║" -ForegroundColor Red
    Write-Host "║                                                              ║" -ForegroundColor Red
    Write-Host "║  • Sauvegardez tous vos travaux en cours                    ║" -ForegroundColor Red
    Write-Host "║  • Fermez toutes les applications importantes               ║" -ForegroundColor Red
    Write-Host "║  • L'arrêt aura lieu dans $DelayMinutes minutes après la fin        ║" -ForegroundColor Red
    Write-Host "║                                                              ║" -ForegroundColor Red
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Red
    Write-Host ""
    
    $confirm = Read-Host "Êtes-vous sûr de vouloir continuer ? (OUI pour confirmer)"
    
    if ($confirm -ne "OUI") {
        Add-LogEntry "Optimisation avec arrêt annulée par l'utilisateur"
        Write-Host "❌ Opération annulée." -ForegroundColor Yellow
        return $false
    }
    
    try {
        # Démarrer l'optimisation
        Write-Host ""
        Write-Host "🚀 Début de l'optimisation..." -ForegroundColor Green
        Add-LogEntry "Début de l'optimisation $OptimizationType"
        
        # Exécuter l'optimisation selon le type
        $scriptPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
        $success = Execute-OptimizationByType -Type $OptimizationType -ScriptPath $scriptPath
        
        if ($success) {
            Add-LogEntry "Optimisation terminée avec succès" "SUCCESS"
            Write-Host "✅ Optimisation terminée avec succès !" -ForegroundColor Green
            
            # Préparation de l'arrêt
            Write-Host ""
            Write-Host "🔴 Préparation de l'arrêt..." -ForegroundColor Yellow
            Add-LogEntry "Programmation de l'arrêt dans $DelayMinutes minutes"
            
            # Créer un message de notification
            $message = "OptiShell : Optimisation terminée. Arrêt dans $DelayMinutes minutes."
            
            # Afficher le compte à rebours
            Show-ShutdownCountdown -Minutes $DelayMinutes -Message $message
            
            # Programmer l'arrêt
            $delaySeconds = $DelayMinutes * 60
            shutdown /s /t $delaySeconds /c "OptiShell : Arrêt après optimisation"
            
            Add-LogEntry "Arrêt programmé avec succès" "SUCCESS"
            return $true
        }
        else {
            Add-LogEntry "Échec de l'optimisation - arrêt annulé" "ERROR"
            Write-Host "❌ Échec de l'optimisation. Arrêt annulé." -ForegroundColor Red
            return $false
        }
    }
    catch {
        Add-LogEntry "Erreur lors de l'optimisation avec arrêt : $($_.Exception.Message)" "ERROR"
        Write-Host "❌ Erreur : $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

<#
.SYNOPSIS
    Exécute l'optimisation selon le type spécifié
.PARAMETER Type
    Type d'optimisation
.PARAMETER ScriptPath
    Chemin vers le dossier du script principal
#>
function Execute-OptimizationByType {
    param(
        [string]$Type,
        [string]$ScriptPath
    )
    
    try {
        switch ($Type) {
            "Quick" {
                # Optimisation rapide : nettoyage + mémoire
                & (Join-Path $ScriptPath "Modules\Clean-Temp.ps1")
                & (Join-Path $ScriptPath "Modules\Optimize-Memory.ps1")
                & (Join-Path $ScriptPath "Modules\Generate-Report.ps1")
            }
            "Complete" {
                # Optimisation complète : tous les modules
                & (Join-Path $ScriptPath "Modules\Clean-Temp.ps1")
                & (Join-Path $ScriptPath "Modules\Clean-UpdateCache.ps1")
                & (Join-Path $ScriptPath "Modules\Optimize-Startup.ps1")
                & (Join-Path $ScriptPath "Modules\Optimize-Services.ps1")
                & (Join-Path $ScriptPath "Modules\Optimize-Memory.ps1")
                & (Join-Path $ScriptPath "Modules\System-Maintenance.ps1")
                & (Join-Path $ScriptPath "Modules\Security-Check.ps1")
                & (Join-Path $ScriptPath "Modules\Generate-Report.ps1")
            }
            "Background" {
                # Optimisation en arrière-plan : non-intrusive
                & (Join-Path $ScriptPath "Modules\Background-Optimization.ps1")
                & (Join-Path $ScriptPath "Modules\Get-SystemInfo.ps1")
                & (Join-Path $ScriptPath "Modules\Generate-Report.ps1")
            }
        }
        return $true
    }
    catch {
        Write-Host "❌ Erreur lors de l'exécution de l'optimisation : $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

<#
.SYNOPSIS
    Affiche un compte à rebours avant redémarrage
.PARAMETER Minutes
    Nombre de minutes
.PARAMETER Message
    Message à afficher
#>
function Show-RestartCountdown {
    param(
        [int]$Minutes,
        [string]$Message
    )
    
    Write-Host ""
    Write-Host "🔄 REDÉMARRAGE PROGRAMMÉ" -ForegroundColor Yellow
    Write-Host "══════════════════════════════════════════════════════════" -ForegroundColor Yellow
    Write-Host $Message -ForegroundColor White
    Write-Host ""
    Write-Host "Pour annuler le redémarrage, exécutez : shutdown /a" -ForegroundColor Cyan
    Write-Host ""
    
    # Afficher le minuteur
    Show-TimerProgress -Duration ($Minutes * 60) -TaskName "Redémarrage système"
}

<#
.SYNOPSIS
    Affiche un compte à rebours avant arrêt
.PARAMETER Minutes
    Nombre de minutes
.PARAMETER Message
    Message à afficher
#>
function Show-ShutdownCountdown {
    param(
        [int]$Minutes,
        [string]$Message
    )
    
    Write-Host ""
    Write-Host "🔴 ARRÊT PROGRAMMÉ" -ForegroundColor Red
    Write-Host "══════════════════════════════════════════════════════════" -ForegroundColor Red
    Write-Host $Message -ForegroundColor White
    Write-Host ""
    Write-Host "Pour annuler l'arrêt, exécutez : shutdown /a" -ForegroundColor Cyan
    Write-Host ""
    
    # Afficher le minuteur
    Show-TimerProgress -Duration ($Minutes * 60) -TaskName "Arrêt système"
}

<#
.SYNOPSIS
    Annule un redémarrage ou arrêt programmé
#>
function Cancel-ScheduledPowerAction {
    Add-LogEntry "=== ANNULATION D'ACTION D'ALIMENTATION ==="
    
    try {
        shutdown /a
        Add-LogEntry "Action d'alimentation annulée avec succès" "SUCCESS"
        Write-Host "✅ Redémarrage/arrêt programmé annulé avec succès." -ForegroundColor Green
        return $true
    }
    catch {
        Add-LogEntry "Erreur lors de l'annulation : $($_.Exception.Message)" "ERROR"
        Write-Host "❌ Erreur lors de l'annulation : $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

<#
.SYNOPSIS
    Menu interactif pour les options d'alimentation
#>
function Show-PowerManagementMenu {
    Add-LogEntry "=== MENU GESTION D'ALIMENTATION ==="
    
    while ($true) {
        Write-Host ""
        Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
        Write-Host "║                  GESTION D'ALIMENTATION                     ║" -ForegroundColor Magenta
        Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
        Write-Host ""
        Write-Host "1. Optimiser et redémarrer (rapide)" -ForegroundColor White
        Write-Host "2. Optimiser et redémarrer (complet)" -ForegroundColor White
        Write-Host "3. Optimiser et arrêter (rapide)" -ForegroundColor White
        Write-Host "4. Optimiser et arrêter (complet)" -ForegroundColor White
        Write-Host "5. Optimiser et redémarrer (arrière-plan)" -ForegroundColor White
        Write-Host "6. Optimiser et arrêter (arrière-plan)" -ForegroundColor White
        Write-Host "7. Annuler un redémarrage/arrêt programmé" -ForegroundColor Yellow
        Write-Host "0. Retour au menu principal" -ForegroundColor Red
        Write-Host ""
        
        $choice = Read-Host "Votre choix"
        
        switch ($choice) {
            "1" { Optimize-AndRestart -OptimizationType "Quick" }
            "2" { Optimize-AndRestart -OptimizationType "Complete" }
            "3" { Optimize-AndShutdown -OptimizationType "Quick" }
            "4" { Optimize-AndShutdown -OptimizationType "Complete" }
            "5" { Optimize-AndRestart -OptimizationType "Background" }
            "6" { Optimize-AndShutdown -OptimizationType "Background" }
            "7" { Cancel-ScheduledPowerAction }
            "0" { return }
            default { 
                Write-Host "❌ Choix invalide." -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        }
    }
}

# Début du module si exécuté directement
if ($MyInvocation.InvocationName -eq $MyInvocation.MyCommand.Name) {
    Show-PowerManagementMenu
}

Add-LogEntry "=== MODULE GESTION D'ALIMENTATION CHARGÉ ===" "SUCCESS"
