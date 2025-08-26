<#
.SYNOPSIS
    Module de nettoyage du cache Windows Update
.DESCRIPTION
    Nettoie complètement le cache Windows Update et redémarre les services associés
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

Add-LogEntry "=== DÉBUT NETTOYAGE CACHE WINDOWS UPDATE ==="

# Fonction pour obtenir la taille d'un dossier
function Get-FolderSize {
    param([string]$Path)
    if (Test-Path $Path) {
        $size = (Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        return [math]::Round($size / 1MB, 2)
    }
    return 0
}

# Arrêt des services Windows Update
Add-LogEntry "Arrêt des services Windows Update..."
$services = @("wuauserv", "bits", "cryptsvc")
foreach ($service in $services) {
    try {
        Stop-Service -Name $service -Force -ErrorAction SilentlyContinue
        Add-LogEntry "Service $service arrêté"
    }
    catch {
        Add-LogEntry "Impossible d'arrêter le service $service : $($_.Exception.Message)" "ERROR"
    }
}

# Nettoyage du dossier SoftwareDistribution
$wuPath = "C:\Windows\SoftwareDistribution"
if (Test-Path $wuPath) {
    $sizeBefore = Get-FolderSize -Path $wuPath
    Add-LogEntry "Taille du cache Windows Update avant nettoyage : $sizeBefore MB"
    
    try {
        # Suppression du contenu du dossier
        Get-ChildItem -Path $wuPath -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
        Add-LogEntry "Contenu du dossier SoftwareDistribution supprimé"
        
        # Recréation des dossiers nécessaires
        $requiredFolders = @("Download", "ReportingEvents.log")
        foreach ($folder in $requiredFolders) {
            $fullPath = Join-Path $wuPath $folder
            if (!(Test-Path $fullPath)) {
                New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
            }
        }
        
        $sizeAfter = Get-FolderSize -Path $wuPath
        $freed = $sizeBefore - $sizeAfter
        Add-LogEntry "Cache Windows Update nettoyé. Espace libéré : $freed MB" "SUCCESS"
    }
    catch {
        Add-LogEntry "Erreur lors du nettoyage du cache Windows Update : $($_.Exception.Message)" "ERROR"
    }
}

# Nettoyage du cache CatRoot
$catRootPath = "C:\Windows\System32\CatRoot2"
if (Test-Path $catRootPath) {
    $sizeBefore = Get-FolderSize -Path $catRootPath
    Add-LogEntry "Nettoyage du cache CatRoot (Taille avant : $sizeBefore MB)"
    
    try {
        Get-ChildItem -Path $catRootPath -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
        $sizeAfter = Get-FolderSize -Path $catRootPath
        $freed = $sizeBefore - $sizeAfter
        Add-LogEntry "Cache CatRoot nettoyé. Espace libéré : $freed MB" "SUCCESS"
    }
    catch {
        Add-LogEntry "Erreur lors du nettoyage du cache CatRoot : $($_.Exception.Message)" "ERROR"
    }
}

# Redémarrage des services Windows Update
Add-LogEntry "Redémarrage des services Windows Update..."
foreach ($service in $services) {
    try {
        Start-Service -Name $service -ErrorAction SilentlyContinue
        Add-LogEntry "Service $service redémarré"
    }
    catch {
        Add-LogEntry "Impossible de redémarrer le service $service : $($_.Exception.Message)" "ERROR"
    }
}

# Réinitialisation des composants Windows Update
Add-LogEntry "Réinitialisation des composants Windows Update..."
try {
    # Vérifier si le module Appx est disponible
    if (Get-Module -ListAvailable -Name Appx -ErrorAction SilentlyContinue) {
        try {
            Import-Module Appx -Force -ErrorAction Stop
            Add-LogEntry "Module Appx importé avec succès"
            
            # Réinitialisation du store Windows
            Get-AppXPackage -AllUsers -ErrorAction SilentlyContinue | ForEach-Object {
                try {
                    if ($_.InstallLocation -and (Test-Path "$($_.InstallLocation)\AppXManifest.xml")) {
                        Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml" -ErrorAction SilentlyContinue
                    }
                } catch {
                    # Ignorer les erreurs individuelles de packages
                }
            }
            Add-LogEntry "Store Windows réinitialisé"
        }
        catch {
            Add-LogEntry "Impossible d'importer le module Appx. Réinitialisation du store ignorée." "ERROR"
        }
    } else {
        Add-LogEntry "Module Appx non disponible. Réinitialisation du store ignorée." "INFO"
    }
}
catch {
    Add-LogEntry "Erreur lors de la réinitialisation du store : $($_.Exception.Message)" "ERROR"
}

# Vérification de l'état des services
Add-LogEntry "Vérification de l'état des services..."
foreach ($service in $services) {
    $serviceStatus = Get-Service -Name $service -ErrorAction SilentlyContinue
    if ($serviceStatus) {
        Add-LogEntry "Service $service : $($serviceStatus.Status)"
    }
}

Add-LogEntry "=== NETTOYAGE CACHE WINDOWS UPDATE TERMINÉ ===" "SUCCESS"
