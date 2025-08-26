<#
.SYNOPSIS
    Module de nettoyage des fichiers temporaires
.DESCRIPTION
    Supprime les fichiers temporaires système et utilisateur pour libérer de l'espace disque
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

# Fonction pour obtenir la taille d'un dossier
function Get-FolderSize {
    param([string]$Path)
    if (Test-Path $Path) {
        $size = (Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        return [math]::Round($size / 1MB, 2)
    }
    return 0
}

# Fonction pour nettoyer un dossier avec progression
function Clear-TempFolder {
    param(
        [string]$Path,
        [string]$Description,
        [int]$CurrentStep = 1,
        [int]$TotalSteps = 1
    )
    if (Test-Path $Path) {
        $sizeBefore = Get-FolderSize -Path $Path
        Add-LogEntry "Nettoyage de $Description (Taille avant : $sizeBefore MB)"
        
        # Affichage de la progression
        Show-ProgressBar -CurrentStep $CurrentStep -TotalSteps $TotalSteps -TaskName "Nettoyage temporaires" -Status $Description
        
        try {
            # Obtenir la liste des fichiers pour la progression détaillée
            $files = Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue
            $totalFiles = $files.Count
            $processedSize = 0
            $totalSize = ($files | Measure-Object -Property Length -Sum).Sum
            
            if ($totalFiles -gt 0) {
                $fileCounter = 0
                foreach ($file in $files) {
                    $fileCounter++
                    try {
                        $fileSize = $file.Length
                        Remove-Item -Path $file.FullName -Force -Recurse -ErrorAction SilentlyContinue
                        $processedSize += $fileSize
                        
                        # Mise à jour de la progression des fichiers (tous les 10 fichiers pour éviter le spam)
                        if ($fileCounter % 10 -eq 0 -or $fileCounter -eq $totalFiles) {
                            Show-FileProgress -CurrentFile $fileCounter -TotalFiles $totalFiles -FileName $file.Name -Action "Suppression"
                        }
                        
                        # Mise à jour de la progression des données (tous les 50 fichiers)
                        if ($fileCounter % 50 -eq 0 -or $fileCounter -eq $totalFiles) {
                            Show-DataProgress -ProcessedSize $processedSize -TotalSize $totalSize -TaskName "Nettoyage $Description"
                        }
                    }
                    catch {
                        # Ignorer les erreurs de fichiers individuels
                    }
                }
            }
            
            $sizeAfter = Get-FolderSize -Path $Path
            $freed = $sizeBefore - $sizeAfter
            Add-LogEntry "Nettoyage terminé. Espace libéré : $freed MB" "SUCCESS"
        }
        catch {
            Add-LogEntry "Erreur lors du nettoyage de $Description : $($_.Exception.Message)" "ERROR"
        }
    }
    else {
        Add-LogEntry "Dossier $Description introuvable"
        Show-ProgressBar -CurrentStep $CurrentStep -TotalSteps $TotalSteps -TaskName "Nettoyage temporaires" -Status "$Description - Introuvable"
    }
}

# Début du module
Add-LogEntry "=== DÉBUT NETTOYAGE FICHIERS TEMPORAIRES ==="

# Affichage des étapes
$allSteps = @(
    "Analyse des dossiers temporaires",
    "Nettoyage dossiers système", 
    "Nettoyage caches navigateurs",
    "Nettoyage logs système",
    "Finalisation et rapport"
)

Show-MultiStepProgress -Steps $allSteps -CurrentStepIndex 0

# Nettoyage des dossiers temporaires système
$tempFolders = @(
    @{ Path = "$env:TEMP"; Description = "Dossier temporaire utilisateur" },
    @{ Path = "C:\Windows\Temp"; Description = "Dossier temporaire système" },
    @{ Path = "C:\Windows\Prefetch"; Description = "Dossier Prefetch" },
    @{ Path = "$env:LOCALAPPDATA\Temp"; Description = "Dossier temporaire local" },
    @{ Path = "$env:LOCALAPPDATA\Microsoft\Windows\INetCache"; Description = "Cache Internet Explorer" },
    @{ Path = "$env:LOCALAPPDATA\Microsoft\Windows\WebCache"; Description = "Cache Web" }
)

Show-MultiStepProgress -Steps $allSteps -CurrentStepIndex 1
Add-LogEntry "Nettoyage des dossiers temporaires système..."

$totalFolders = $tempFolders.Count
for ($i = 0; $i -lt $totalFolders; $i++) {
    $folder = $tempFolders[$i]
    Clear-TempFolder -Path $folder.Path -Description $folder.Description -CurrentStep ($i + 1) -TotalSteps $totalFolders
}

# Nettoyage du cache des navigateurs (optionnel)
Show-MultiStepProgress -Steps $allSteps -CurrentStepIndex 2
$browserCaches = @(
    @{ Path = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"; Description = "Cache Chrome" },
    @{ Path = "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles"; Description = "Cache Firefox" },
    @{ Path = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"; Description = "Cache Edge" }
)

Add-LogEntry "Nettoyage des caches navigateurs..."
$totalCaches = $browserCaches.Count
for ($i = 0; $i -lt $totalCaches; $i++) {
    $cache = $browserCaches[$i]
    if (Test-Path $cache.Path) {
        Clear-TempFolder -Path $cache.Path -Description $cache.Description -CurrentStep ($i + 1) -TotalSteps $totalCaches
    } else {
        Show-ProgressBar -CurrentStep ($i + 1) -TotalSteps $totalCaches -TaskName "Nettoyage navigateurs" -Status "$($cache.Description) - Introuvable"
    }
}

# Nettoyage des fichiers de logs anciens (plus de 30 jours)
Show-MultiStepProgress -Steps $allSteps -CurrentStepIndex 3
Add-LogEntry "Suppression des fichiers de logs anciens..."
$logFolders = @(
    "C:\Windows\Logs",
    "C:\Windows\System32\winevt\Logs"
)

$totalLogFolders = $logFolders.Count
for ($i = 0; $i -lt $totalLogFolders; $i++) {
    $logFolder = $logFolders[$i]
    Show-ProgressBar -CurrentStep ($i + 1) -TotalSteps $totalLogFolders -TaskName "Nettoyage logs système" -Status "Analyse $logFolder"
    
    if (Test-Path $logFolder) {
        $oldLogs = Get-ChildItem -Path $logFolder -File -Recurse -ErrorAction SilentlyContinue | 
                   Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-30) }
        
        if ($oldLogs) {
            $count = $oldLogs.Count
            $size = [math]::Round(($oldLogs | Measure-Object -Property Length -Sum).Sum / 1MB, 2)
            Add-LogEntry "Suppression de $count fichiers de logs anciens ($size MB)"
            
            # Progression de suppression des logs
            $processedLogs = 0
            foreach ($log in $oldLogs) {
                Remove-Item -Path $log.FullName -Force -ErrorAction SilentlyContinue
                $processedLogs++
                if ($processedLogs % 10 -eq 0) {
                    Show-FileProgress -CurrentFile $processedLogs -TotalFiles $count -FileName $log.Name -Action "Suppression logs"
                }
            }
        }
    }
}

# Nettoyage du cache Windows Update (fichiers obsolètes)
Show-SpinnerProgress -Message "Analyse du cache Windows Update..." -Duration 2
Add-LogEntry "Nettoyage du cache Windows Update..."
$wuCachePath = "C:\Windows\SoftwareDistribution\Download"
if (Test-Path $wuCachePath) {
    $sizeBefore = Get-FolderSize -Path $wuCachePath
    Add-LogEntry "Taille du cache Windows Update avant nettoyage : $sizeBefore MB"
    
    # Suppression des fichiers de téléchargement incomplets
    $wuFiles = Get-ChildItem -Path $wuCachePath -File -ErrorAction SilentlyContinue | 
               Where-Object { $_.Length -eq 0 -or $_.LastWriteTime -lt (Get-Date).AddDays(-7) }
    
    if ($wuFiles) {
        $totalWuFiles = $wuFiles.Count
        $processedWuFiles = 0
        foreach ($wuFile in $wuFiles) {
            Remove-Item -Path $wuFile.FullName -Force -ErrorAction SilentlyContinue
            $processedWuFiles++
            if ($processedWuFiles % 5 -eq 0 -or $processedWuFiles -eq $totalWuFiles) {
                Show-FileProgress -CurrentFile $processedWuFiles -TotalFiles $totalWuFiles -FileName $wuFile.Name -Action "Nettoyage WU"
            }
        }
    }
    
    $sizeAfter = Get-FolderSize -Path $wuCachePath
    $freed = $sizeBefore - $sizeAfter
    Add-LogEntry "Cache Windows Update nettoyé. Espace libéré : $freed MB" "SUCCESS"
}

# Finalisation
Show-MultiStepProgress -Steps $allSteps -CurrentStepIndex 4
Show-SpinnerProgress -Message "Finalisation du nettoyage..." -Duration 2
Add-LogEntry "=== NETTOYAGE FICHIERS TEMPORAIRES TERMINÉ ===" "SUCCESS"
