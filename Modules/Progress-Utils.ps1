#Requires -Version 5.1

<#
.SYNOPSIS
    Utilitaires de progression pour OptiShell
.DESCRIPTION
    Fonctions pour afficher des barres de progression et des indicateurs visuels
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

# Variables globales pour la progression
$Global:ProgressBarWidth = 50
$Global:ProgressChar = "█"
$Global:ProgressEmptyChar = "░"

<#
.SYNOPSIS
    Affiche une barre de progression
.PARAMETER CurrentStep
    Étape actuelle
.PARAMETER TotalSteps
    Nombre total d'étapes
.PARAMETER TaskName
    Nom de la tâche en cours
.PARAMETER Status
    Statut actuel (optionnel)
#>
function Show-ProgressBar {
    param(
        [int]$CurrentStep,
        [int]$TotalSteps,
        [string]$TaskName,
        [string]$Status = ""
    )
    
    # Calcul du pourcentage
    $percentage = [math]::Round(($CurrentStep / $TotalSteps) * 100, 1)
    $filledLength = [math]::Round(($percentage / 100) * $Global:ProgressBarWidth)
    
    # Construction de la barre
    $filledBar = $Global:ProgressChar * $filledLength
    $emptyBar = $Global:ProgressEmptyChar * ($Global:ProgressBarWidth - $filledLength)
    $progressBar = "$filledBar$emptyBar"
    
    # Affichage avec couleurs
    Write-Host "`r" -NoNewline
    Write-Host "📊 " -ForegroundColor Cyan -NoNewline
    Write-Host $TaskName -ForegroundColor White -NoNewline
    Write-Host " [" -ForegroundColor Gray -NoNewline
    Write-Host $progressBar -ForegroundColor Green -NoNewline
    Write-Host "] " -ForegroundColor Gray -NoNewline
    Write-Host "$percentage%" -ForegroundColor Yellow -NoNewline
    Write-Host " ($CurrentStep/$TotalSteps)" -ForegroundColor Gray -NoNewline
    
    if ($Status) {
        Write-Host " - $Status" -ForegroundColor Cyan -NoNewline
    }
    
    # Nouvelle ligne si terminé
    if ($CurrentStep -eq $TotalSteps) {
        Write-Host ""
        Write-Host "✅ $TaskName terminée !" -ForegroundColor Green
        Write-Host ""
    }
}

<#
.SYNOPSIS
    Affiche un indicateur de progression en rotation
.PARAMETER Message
    Message à afficher
.PARAMETER Duration
    Durée en secondes (optionnel)
#>
function Show-SpinnerProgress {
    param(
        [string]$Message,
        [int]$Duration = 3
    )
    
    $spinner = @('|', '/', '-', '\')
    $counter = 0
    $endTime = (Get-Date).AddSeconds($Duration)
    
    while ((Get-Date) -lt $endTime) {
        $spinChar = $spinner[$counter % 4]
        Write-Host "`r🔄 $spinChar $Message" -ForegroundColor Cyan -NoNewline
        Start-Sleep -Milliseconds 200
        $counter++
    }
    
    Write-Host "`r✅ $Message - Terminé!" -ForegroundColor Green
}

<#
.SYNOPSIS
    Affiche une progression de fichiers
.PARAMETER CurrentFile
    Fichier actuel
.PARAMETER TotalFiles
    Nombre total de fichiers
.PARAMETER FileName
    Nom du fichier en cours
.PARAMETER Action
    Action en cours
#>
function Show-FileProgress {
    param(
        [int]$CurrentFile,
        [int]$TotalFiles,
        [string]$FileName,
        [string]$Action = "Traitement"
    )
    
    $percentage = [math]::Round(($CurrentFile / $TotalFiles) * 100, 1)
    
    Write-Host "`r📁 " -ForegroundColor Blue -NoNewline
    Write-Host "$Action " -ForegroundColor White -NoNewline
    Write-Host "($CurrentFile/$TotalFiles - $percentage%)" -ForegroundColor Yellow -NoNewline
    Write-Host " : " -ForegroundColor Gray -NoNewline
    Write-Host $FileName -ForegroundColor Cyan -NoNewline
    
    if ($CurrentFile -eq $TotalFiles) {
        Write-Host ""
        Write-Host "✅ Tous les fichiers traités !" -ForegroundColor Green
        Write-Host ""
    }
}

<#
.SYNOPSIS
    Affiche une progression de taille de données
.PARAMETER ProcessedSize
    Taille traitée en octets
.PARAMETER TotalSize
    Taille totale en octets
.PARAMETER TaskName
    Nom de la tâche
#>
function Show-DataProgress {
    param(
        [long]$ProcessedSize,
        [long]$TotalSize,
        [string]$TaskName
    )
    
    $percentage = if ($TotalSize -gt 0) { [math]::Round(($ProcessedSize / $TotalSize) * 100, 1) } else { 0 }
    
    # Conversion en unités lisibles
    $processedFormatted = Format-FileSize $ProcessedSize
    $totalFormatted = Format-FileSize $TotalSize
    
    Write-Host "`r💾 " -ForegroundColor Magenta -NoNewline
    Write-Host "$TaskName " -ForegroundColor White -NoNewline
    Write-Host "($percentage%)" -ForegroundColor Yellow -NoNewline
    Write-Host " : " -ForegroundColor Gray -NoNewline
    Write-Host "$processedFormatted" -ForegroundColor Green -NoNewline
    Write-Host " / " -ForegroundColor Gray -NoNewline
    Write-Host "$totalFormatted" -ForegroundColor Cyan -NoNewline
    
    if ($ProcessedSize -ge $TotalSize -and $TotalSize -gt 0) {
        Write-Host ""
        Write-Host "✅ $TaskName terminée !" -ForegroundColor Green
        Write-Host ""
    }
}

<#
.SYNOPSIS
    Formate une taille de fichier en unités lisibles
.PARAMETER Size
    Taille en octets
#>
function Format-FileSize {
    param([long]$Size)
    
    $units = @("B", "KB", "MB", "GB", "TB")
    $unitIndex = 0
    $sizeDouble = [double]$Size
    
    while ($sizeDouble -ge 1024 -and $unitIndex -lt ($units.Length - 1)) {
        $sizeDouble = $sizeDouble / 1024
        $unitIndex++
    }
    
    return "{0:N2} {1}" -f $sizeDouble, $units[$unitIndex]
}

<#
.SYNOPSIS
    Affiche un minuteur de progression
.PARAMETER Duration
    Durée en secondes
.PARAMETER TaskName
    Nom de la tâche
#>
function Show-TimerProgress {
    param(
        [int]$Duration,
        [string]$TaskName
    )
    
    for ($i = $Duration; $i -gt 0; $i--) {
        $minutes = [math]::Floor($i / 60)
        $seconds = $i % 60
        $timeString = "{0:D2}:{1:D2}" -f $minutes, $seconds
        
        Write-Host "`r⏱️  $TaskName - Temps restant : $timeString" -ForegroundColor Yellow -NoNewline
        Start-Sleep -Seconds 1
    }
    
    Write-Host ""
    Write-Host "✅ $TaskName terminée !" -ForegroundColor Green
    Write-Host ""
}

<#
.SYNOPSIS
    Affiche une progression multi-étapes
.PARAMETER Steps
    Tableau des étapes
.PARAMETER CurrentStepIndex
    Index de l'étape actuelle
#>
function Show-MultiStepProgress {
    param(
        [string[]]$Steps,
        [int]$CurrentStepIndex
    )
    
    Write-Host ""
    Write-Host "📋 Progression des étapes :" -ForegroundColor Cyan
    Write-Host ""
    
    for ($i = 0; $i -lt $Steps.Length; $i++) {
        $stepNumber = $i + 1
        $step = $Steps[$i]
        
        if ($i -lt $CurrentStepIndex) {
            # Étape terminée
            Write-Host "  ✅ $stepNumber. $step" -ForegroundColor Green
        }
        elseif ($i -eq $CurrentStepIndex) {
            # Étape en cours
            Write-Host "  🔄 $stepNumber. $step" -ForegroundColor Yellow
        }
        else {
            # Étape à venir
            Write-Host "  ⏳ $stepNumber. $step" -ForegroundColor Gray
        }
    }
    
    Write-Host ""
}

<#
.SYNOPSIS
    Démonstration des différents types de progression
#>
function Test-ProgressBars {
    Write-Host "=== DÉMONSTRATION DES BARRES DE PROGRESSION ===" -ForegroundColor Cyan
    Write-Host ""
    
    # Test barre de progression simple
    Write-Host "1. Barre de progression simple :" -ForegroundColor Yellow
    for ($i = 1; $i -le 10; $i++) {
        Show-ProgressBar -CurrentStep $i -TotalSteps 10 -TaskName "Test Simple" -Status "Étape $i"
        Start-Sleep -Milliseconds 300
    }
    
    # Test spinner
    Write-Host "2. Indicateur rotatif :" -ForegroundColor Yellow
    Show-SpinnerProgress -Message "Traitement en cours..." -Duration 3
    Write-Host ""
    
    # Test progression de fichiers
    Write-Host "3. Progression de fichiers :" -ForegroundColor Yellow
    $files = @("config.txt", "data.log", "cache.tmp", "settings.ini", "backup.zip")
    for ($i = 0; $i -lt $files.Length; $i++) {
        Show-FileProgress -CurrentFile ($i + 1) -TotalFiles $files.Length -FileName $files[$i] -Action "Nettoyage"
        Start-Sleep -Milliseconds 500
    }
    
    # Test progression de données
    Write-Host "4. Progression de données :" -ForegroundColor Yellow
    $totalSize = 1024 * 1024 * 100  # 100 MB
    for ($i = 1; $i -le 10; $i++) {
        $processed = ($totalSize / 10) * $i
        Show-DataProgress -ProcessedSize $processed -TotalSize $totalSize -TaskName "Nettoyage cache"
        Start-Sleep -Milliseconds 300
    }
    
    # Test multi-étapes
    Write-Host "5. Progression multi-étapes :" -ForegroundColor Yellow
    $steps = @(
        "Analyse du système",
        "Nettoyage des fichiers temporaires",
        "Optimisation de la mémoire",
        "Vérification de la sécurité",
        "Génération du rapport"
    )
    
    for ($i = 0; $i -lt $steps.Length; $i++) {
        Show-MultiStepProgress -Steps $steps -CurrentStepIndex $i
        Start-Sleep -Seconds 1
    }
    
    Write-Host "✅ Démonstration terminée !" -ForegroundColor Green
}

# Export des fonctions
Export-ModuleMember -Function Show-ProgressBar, Show-SpinnerProgress, Show-FileProgress, Show-DataProgress, Format-FileSize, Show-TimerProgress, Show-MultiStepProgress, Test-ProgressBars
