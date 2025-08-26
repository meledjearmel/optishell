#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Module d'optimisation automatique périodique pour OptiShell
.DESCRIPTION
    Gère la planification automatique des optimisations avec le Planificateur de tâches Windows
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

# Fonction de logging locale si Add-LogEntry n'est pas disponible
if (-not (Get-Command "Add-LogEntry" -ErrorAction SilentlyContinue)) {
    function Add-LogEntry {
        param(
            [string]$Message,
            [string]$Type = "INFO"
        )
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $logEntry = "[$timestamp] [$Type] $Message"
        Write-Host $logEntry -ForegroundColor $(if ($Type -eq "ERROR") { "Red" } elseif ($Type -eq "SUCCESS") { "Green" } else { "White" })
    }
}

# Import des utilitaires de progression
$progressUtilsPath = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "Progress-Utils.ps1"
if (Test-Path $progressUtilsPath) {
    . $progressUtilsPath
}

<#
.SYNOPSIS
    Crée une tâche planifiée pour l'optimisation automatique
.PARAMETER Frequency
    Fréquence d'exécution : Daily, Weekly, Monthly
.PARAMETER Time
    Heure d'exécution (format HH:MM)
.PARAMETER Profile
    Profil d'optimisation : Complete, Quick, Background
#>
function New-OptimizationSchedule {
    param(
        [Parameter(Mandatory=$true)]
        [ValidateSet("Daily", "Weekly", "Monthly")]
        [string]$Frequency,
        
        [Parameter(Mandatory=$true)]
        [ValidatePattern("^([01]?[0-9]|2[0-3]):[0-5][0-9]$")]
        [string]$Time,
        
        [Parameter(Mandatory=$false)]
        [ValidateSet("Complete", "Quick", "Background")]
        [string]$Profile = "Background",
        
        [Parameter(Mandatory=$false)]
        [ValidateSet("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")]
        [string]$DayOfWeek = "Sunday"
    )
    
    Add-LogEntry "=== CRÉATION DE PLANIFICATION AUTOMATIQUE ==="
    if ($Frequency -eq "Weekly" -or $Frequency -eq "Monthly") {
        Add-LogEntry "Fréquence : $Frequency ($DayOfWeek) à $Time"
    } else {
        Add-LogEntry "Fréquence : $Frequency à $Time"
    }
    Add-LogEntry "Profil : $Profile"
    
    try {
        # Détection robuste du chemin vers le script principal
        $scriptPath = $null
        
        # Méthode 1: Via $MyInvocation.MyCommand.Path
        if ($MyInvocation.MyCommand.Path) {
            $scriptPath = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
        }
        
        # Méthode 2: Via $PSScriptRoot (PowerShell 3.0+)
        if (-not $scriptPath -and $PSScriptRoot) {
            $scriptPath = Split-Path -Parent $PSScriptRoot
        }
        
        # Méthode 3: Via Get-Location (fallback)
        if (-not $scriptPath) {
            $currentPath = Get-Location
            if (Test-Path (Join-Path $currentPath "Run-Optimize.ps1")) {
                $scriptPath = $currentPath
            } elseif (Test-Path (Join-Path $currentPath "Modules")) {
                $scriptPath = $currentPath
            }
        }
        
        # Méthode 4: Recherche dans les chemins parents
        if (-not $scriptPath) {
            $searchPath = Get-Location
            for ($i = 0; $i -lt 5; $i++) {
                if (Test-Path (Join-Path $searchPath "Run-Optimize.ps1")) {
                    $scriptPath = $searchPath
                    break
                }
                $parentPath = Split-Path -Parent $searchPath
                if ($parentPath -eq $searchPath) { break }
                $searchPath = $parentPath
            }
        }
        
        if (-not $scriptPath) {
            throw "Impossible de localiser le répertoire OptiShell. Assurez-vous d'exécuter depuis le bon répertoire."
        }
        
        $mainScript = Join-Path $scriptPath "Run-Optimize.ps1"
        
        if (-not (Test-Path $mainScript)) {
            throw "Script principal introuvable : $mainScript"
        }
        
        Add-LogEntry "Script principal localisé : $mainScript"
        
        # Paramètres de la tâche selon le profil
        $arguments = switch ($Profile) {
            "Complete" { "-ExecutionPolicy Bypass -File `"$mainScript`" -AutoMode Complete" }
            "Quick" { "-ExecutionPolicy Bypass -File `"$mainScript`" -AutoMode Quick" }
            "Background" { "-ExecutionPolicy Bypass -File `"$mainScript`" -AutoMode Background" }
        }
        
        # Nom de la tâche
        $taskName = "OptiShell-Auto-$Profile"
        
        # Supprimer la tâche existante si elle existe
        $existingTask = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
        if ($existingTask) {
            Add-LogEntry "Suppression de la tâche existante : $taskName"
            Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
        }
        
        # Créer l'action
        $action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument $arguments
        
        # Créer le déclencheur selon la fréquence
        switch ($Frequency) {
            "Daily" {
                $trigger = New-ScheduledTaskTrigger -Daily -At $Time
                Add-LogEntry "Déclencheur quotidien créé pour $Time"
            }
            "Weekly" {
                $trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek $DayOfWeek -At $Time
                Add-LogEntry "Déclencheur hebdomadaire créé pour $DayOfWeek à $Time"
            }
            "Monthly" {
                $trigger = New-ScheduledTaskTrigger -Weekly -WeeksInterval 4 -DaysOfWeek $DayOfWeek -At $Time
                Add-LogEntry "Déclencheur mensuel créé pour le 1er $DayOfWeek à $Time"
            }
        }
        
        # Paramètres de la tâche
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
        
        # Principal (utilisateur système)
        $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
        
        # Enregistrer la tâche
        Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Description "Optimisation automatique OptiShell - Profil $Profile"
        
        Add-LogEntry "Tâche planifiée créée avec succès : $taskName" "SUCCESS"
        Add-LogEntry "Prochaine exécution : $(Get-Date $Time)"
        
        return $true
    }
    catch {
        Add-LogEntry "Erreur lors de la création de la planification : $($_.Exception.Message)" "ERROR"
        return $false
    }
}

<#
.SYNOPSIS
    Affiche toutes les tâches OptiShell planifiées
#>
function Get-OptimizationSchedules {
    Add-LogEntry "=== AFFICHAGE DES PLANIFICATIONS EXISTANTES ==="
    
    try {
        $tasks = Get-ScheduledTask | Where-Object { $_.TaskName -like "OptiShell-Auto-*" }
        
        if ($tasks) {
            Write-Host ""
            Write-Host "📅 Tâches OptiShell planifiées :" -ForegroundColor Cyan
            Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
            
            foreach ($task in $tasks) {
                $info = Get-ScheduledTaskInfo -TaskName $task.TaskName
                $trigger = $task.Triggers[0]
                
                Write-Host ""
                Write-Host "🔹 Nom : " -NoNewline -ForegroundColor Yellow
                Write-Host $task.TaskName -ForegroundColor White
                
                Write-Host "🔹 État : " -NoNewline -ForegroundColor Yellow
                $stateColor = if ($task.State -eq "Ready") { "Green" } else { "Red" }
                Write-Host $task.State -ForegroundColor $stateColor
                
                Write-Host "🔹 Prochaine exécution : " -NoNewline -ForegroundColor Yellow
                Write-Host $info.NextRunTime -ForegroundColor White
                
                Write-Host "🔹 Dernière exécution : " -NoNewline -ForegroundColor Yellow
                Write-Host $info.LastRunTime -ForegroundColor White
                
                Write-Host "🔹 Résultat : " -NoNewline -ForegroundColor Yellow
                $resultColor = if ($info.LastTaskResult -eq 0) { "Green" } else { "Red" }
                Write-Host $info.LastTaskResult -ForegroundColor $resultColor
                
                Add-LogEntry "Tâche trouvée : $($task.TaskName) - État : $($task.State)"
            }
            
            Write-Host ""
            Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
        }
        else {
            Write-Host ""
            Write-Host "ℹ️  Aucune tâche OptiShell planifiée trouvée." -ForegroundColor Yellow
            Add-LogEntry "Aucune tâche planifiée trouvée"
        }
        
        return $tasks
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des planifications : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

<#
.SYNOPSIS
    Supprime une tâche planifiée OptiShell
.PARAMETER TaskName
    Nom de la tâche à supprimer
#>
function Remove-OptimizationSchedule {
    param(
        [Parameter(Mandatory=$true)]
        [string]$TaskName
    )
    
    Add-LogEntry "=== SUPPRESSION DE PLANIFICATION ==="
    Add-LogEntry "Tâche à supprimer : $TaskName"
    
    try {
        $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
        
        if ($task) {
            Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
            Add-LogEntry "Tâche supprimée avec succès : $TaskName" "SUCCESS"
            Write-Host "✅ Tâche '$TaskName' supprimée avec succès." -ForegroundColor Green
            return $true
        }
        else {
            Add-LogEntry "Tâche non trouvée : $TaskName" "ERROR"
            Write-Host "❌ Tâche '$TaskName' non trouvée." -ForegroundColor Red
            return $false
        }
    }
    catch {
        Add-LogEntry "Erreur lors de la suppression : $($_.Exception.Message)" "ERROR"
        Write-Host "❌ Erreur lors de la suppression : $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

<#
.SYNOPSIS
    Interface interactive pour gérer les planifications
#>
function Manage-OptimizationSchedules {
    Add-LogEntry "=== GESTION DES PLANIFICATIONS AUTOMATIQUES ==="
    
    while ($true) {
        Write-Host ""
        Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
        Write-Host "║                GESTION DES PLANIFICATIONS                   ║" -ForegroundColor Cyan
        Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "1. Créer une nouvelle planification" -ForegroundColor White
        Write-Host "2. Afficher les planifications existantes" -ForegroundColor White
        Write-Host "3. Supprimer une planification" -ForegroundColor White
        Write-Host "4. Tester une planification" -ForegroundColor White
        Write-Host "0. Retour au menu principal" -ForegroundColor Red
        Write-Host ""
        
        $choice = Read-Host "Votre choix"
        
        switch ($choice) {
            "1" {
                Write-Host ""
                Write-Host "🕒 Création d'une nouvelle planification" -ForegroundColor Yellow
                Write-Host ""
                
                # Sélection de la fréquence
                Write-Host "Fréquence d'exécution :" -ForegroundColor Cyan
                Write-Host "1. Quotidienne" -ForegroundColor White
                Write-Host "2. Hebdomadaire" -ForegroundColor White
                Write-Host "3. Mensuelle (1er occurrence du jour choisi)" -ForegroundColor White
                $freqChoice = Read-Host "Choix"
                
                $frequency = switch ($freqChoice) {
                    "1" { "Daily" }
                    "2" { "Weekly" }
                    "3" { "Monthly" }
                    default { "Weekly" }
                }
                
                # Sélection du jour de la semaine (seulement pour Weekly et Monthly)
                $dayOfWeek = "Sunday"  # Valeur par défaut
                if ($frequency -eq "Weekly" -or $frequency -eq "Monthly") {
                    Write-Host ""
                    Write-Host "Jour de la semaine :" -ForegroundColor Cyan
                    Write-Host "1. Lundi" -ForegroundColor White
                    Write-Host "2. Mardi" -ForegroundColor White
                    Write-Host "3. Mercredi" -ForegroundColor White
                    Write-Host "4. Jeudi" -ForegroundColor White
                    Write-Host "5. Vendredi" -ForegroundColor White
                    Write-Host "6. Samedi" -ForegroundColor White
                    Write-Host "7. Dimanche" -ForegroundColor White
                    $dayChoice = Read-Host "Choix"
                    
                    $dayOfWeek = switch ($dayChoice) {
                        "1" { "Monday" }
                        "2" { "Tuesday" }
                        "3" { "Wednesday" }
                        "4" { "Thursday" }
                        "5" { "Friday" }
                        "6" { "Saturday" }
                        "7" { "Sunday" }
                        default { "Sunday" }
                    }
                    
                    $dayNameFr = switch ($dayOfWeek) {
                        "Monday" { "Lundi" }
                        "Tuesday" { "Mardi" }
                        "Wednesday" { "Mercredi" }
                        "Thursday" { "Jeudi" }
                        "Friday" { "Vendredi" }
                        "Saturday" { "Samedi" }
                        "Sunday" { "Dimanche" }
                    }
                    
                    Write-Host "✅ Jour sélectionné : $dayNameFr" -ForegroundColor Green
                }
                
                # Sélection de l'heure
                Write-Host ""
                Write-Host "Heure d'exécution (format HH:MM, ex: 02:00) :" -ForegroundColor Cyan
                $time = Read-Host "Heure"
                
                # Validation du format de l'heure
                if ($time -notmatch "^([01]?[0-9]|2[0-3]):[0-5][0-9]$") {
                    Write-Host "❌ Format d'heure invalide. Utilisation de 02:00 par défaut." -ForegroundColor Red
                    $time = "02:00"
                }
                
                # Sélection du profil
                Write-Host ""
                Write-Host "Profil d'optimisation :" -ForegroundColor Cyan
                Write-Host "1. Arrière-plan (recommandé)" -ForegroundColor White
                Write-Host "2. Rapide" -ForegroundColor White
                Write-Host "3. Complet" -ForegroundColor White
                $profileChoice = Read-Host "Choix"
                
                $profile = switch ($profileChoice) {
                    "1" { "Background" }
                    "2" { "Quick" }
                    "3" { "Complete" }
                    default { "Background" }
                }
                
                # Création de la planification
                Write-Host ""
                Write-Host "🔄 Création de la planification..." -ForegroundColor Yellow
                
                # Appeler la fonction avec ou sans le paramètre DayOfWeek selon la fréquence
                if ($frequency -eq "Weekly" -or $frequency -eq "Monthly") {
                    $success = New-OptimizationSchedule -Frequency $frequency -Time $time -Profile $profile -DayOfWeek $dayOfWeek
                } else {
                    $success = New-OptimizationSchedule -Frequency $frequency -Time $time -Profile $profile
                }
                
                if ($success) {
                    Write-Host "✅ Planification créée avec succès !" -ForegroundColor Green
                } else {
                    Write-Host "❌ Échec de la création de la planification." -ForegroundColor Red
                }
            }
            
            "2" {
                Get-OptimizationSchedules
            }
            
            "3" {
                Write-Host ""
                $tasks = Get-OptimizationSchedules
                
                if ($tasks) {
                    Write-Host ""
                    Write-Host "Entrez le nom de la tâche à supprimer :" -ForegroundColor Cyan
                    $taskToDelete = Read-Host "Nom de la tâche"
                    
                    if ($taskToDelete) {
                        Remove-OptimizationSchedule -TaskName $taskToDelete
                    }
                } else {
                    Write-Host "Aucune tâche à supprimer." -ForegroundColor Yellow
                }
            }
            
            "4" {
                Write-Host ""
                Write-Host "🧪 Test d'une planification..." -ForegroundColor Yellow
                $tasks = Get-OptimizationSchedules
                
                if ($tasks) {
                    Write-Host ""
                    Write-Host "Entrez le nom de la tâche à tester :" -ForegroundColor Cyan
                    $taskToTest = Read-Host "Nom de la tâche"
                    
                    if ($taskToTest) {
                        try {
                            Start-ScheduledTask -TaskName $taskToTest
                            Write-Host "✅ Tâche '$taskToTest' lancée avec succès." -ForegroundColor Green
                        }
                        catch {
                            Write-Host "❌ Erreur lors du lancement : $($_.Exception.Message)" -ForegroundColor Red
                        }
                    }
                }
            }
            
            "0" {
                return
            }
            
            default {
                Write-Host "❌ Choix invalide." -ForegroundColor Red
            }
        }
        
        Write-Host ""
        Write-Host "Appuyez sur Entrée pour continuer..." -ForegroundColor Gray
        Read-Host
    }
}

# Début du module si exécuté directement
if ($MyInvocation.InvocationName -eq $MyInvocation.MyCommand.Name) {
    Manage-OptimizationSchedules
}

Add-LogEntry "=== MODULE PLANIFICATION CHARGÉ ===" "SUCCESS"
