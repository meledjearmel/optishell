#Requires -Version 5.1

<#
.SYNOPSIS
    Gestionnaire de versions pour OptiShell
.DESCRIPTION
    Gère les versions, détecte les mises à jour et effectue les migrations
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

# Version actuelle d'OptiShell
$Global:OptiShellVersion = "2.0.0"
$Global:OptiShellBuildDate = "2025-08-25"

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

<#
.SYNOPSIS
    Obtient la version installée d'OptiShell
#>
function Get-InstalledVersion {
    $installPath = "C:\Program Files\OptiShell"
    $versionFile = Join-Path $installPath "VERSION.txt"
    
    if (Test-Path $versionFile) {
        try {
            $versionInfo = Get-Content $versionFile | ConvertFrom-Json
            return $versionInfo
        }
        catch {
            Add-LogEntry "Erreur lors de la lecture du fichier version : $($_.Exception.Message)" "ERROR"
            return $null
        }
    }
    
    return $null
}

<#
.SYNOPSIS
    Sauvegarde les informations de version
#>
function Save-VersionInfo {
    param(
        [string]$InstallPath
    )
    
    $versionInfo = @{
        Version = $Global:OptiShellVersion
        BuildDate = $Global:OptiShellBuildDate
        InstallDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        InstallPath = $InstallPath
    }
    
    $versionFile = Join-Path $InstallPath "VERSION.txt"
    
    try {
        $versionInfo | ConvertTo-Json -Depth 2 | Out-File -FilePath $versionFile -Encoding UTF8
        Add-LogEntry "Informations de version sauvegardées : v$($Global:OptiShellVersion)" "SUCCESS"
        return $true
    }
    catch {
        Add-LogEntry "Erreur lors de la sauvegarde des informations de version : $($_.Exception.Message)" "ERROR"
        return $false
    }
}

<#
.SYNOPSIS
    Vérifie si une installation existe et si c'est une mise à jour
#>
function Test-IsUpdate {
    $installPath = "C:\Program Files\OptiShell"
    
    if (!(Test-Path $installPath)) {
        Add-LogEntry "Aucune installation existante détectée"
        return @{
            IsUpdate = $false
            ExistingVersion = $null
            InstallPath = $installPath
        }
    }
    
    $existingVersion = Get-InstalledVersion
    
    if ($existingVersion) {
        Add-LogEntry "Installation existante détectée : v$($existingVersion.Version) (installée le $($existingVersion.InstallDate))"
        
        # Comparer les versions
        $isNewer = Compare-Versions -CurrentVersion $existingVersion.Version -NewVersion $Global:OptiShellVersion
        
        return @{
            IsUpdate = $true
            IsNewer = $isNewer
            ExistingVersion = $existingVersion
            InstallPath = $installPath
        }
    }
    else {
        Add-LogEntry "Installation existante détectée mais sans informations de version"
        return @{
            IsUpdate = $true
            IsNewer = $true
            ExistingVersion = $null
            InstallPath = $installPath
        }
    }
}

<#
.SYNOPSIS
    Compare deux versions
#>
function Compare-Versions {
    param(
        [string]$CurrentVersion,
        [string]$NewVersion
    )
    
    try {
        $current = [Version]$CurrentVersion
        $new = [Version]$NewVersion
        
        return $new -gt $current
    }
    catch {
        Add-LogEntry "Erreur lors de la comparaison des versions : $($_.Exception.Message)" "ERROR"
        return $true  # En cas d'erreur, considérer comme une mise à jour
    }
}

<#
.SYNOPSIS
    Sauvegarde l'installation existante
#>
function Backup-ExistingInstallation {
    param(
        [string]$InstallPath
    )
    
    Add-LogEntry "=== SAUVEGARDE DE L'INSTALLATION EXISTANTE ==="
    
    $backupPath = "${InstallPath}_Backup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    
    try {
        if (Test-Path $InstallPath) {
            Add-LogEntry "Création de la sauvegarde : $backupPath"
            
            # Copier tout le dossier
            Copy-Item -Path $InstallPath -Destination $backupPath -Recurse -Force
            
            Add-LogEntry "Sauvegarde créée avec succès" "SUCCESS"
            return $backupPath
        }
        else {
            Add-LogEntry "Aucune installation à sauvegarder"
            return $null
        }
    }
    catch {
        Add-LogEntry "Erreur lors de la sauvegarde : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

<#
.SYNOPSIS
    Supprime l'installation existante
#>
function Remove-ExistingInstallation {
    param(
        [string]$InstallPath
    )
    
    Add-LogEntry "=== SUPPRESSION DE L'INSTALLATION EXISTANTE ==="
    
    try {
        if (Test-Path $InstallPath) {
            Add-LogEntry "Suppression de l'installation existante : $InstallPath"
            
            # Arrêter tous les processus OptiShell en cours
            Get-Process | Where-Object { $_.ProcessName -like "*OptiShell*" -or $_.MainWindowTitle -like "*OptiShell*" } | ForEach-Object {
                Add-LogEntry "Arrêt du processus OptiShell : $($_.ProcessName) (PID: $($_.Id))"
                try {
                    $_.Kill()
                }
                catch {
                    Add-LogEntry "Impossible d'arrêter le processus $($_.ProcessName) : $($_.Exception.Message)" "ERROR"
                }
            }
            
            Start-Sleep -Seconds 2
            
            # Supprimer les fichiers (en gardant les logs utilisateur)
            $itemsToKeep = @("Logs")
            $logsBackup = $null
            
            # Sauvegarder les logs utilisateur
            $logsPath = Join-Path $InstallPath "Logs"
            if (Test-Path $logsPath) {
                $logsBackup = "${logsPath}_UserBackup"
                Copy-Item -Path $logsPath -Destination $logsBackup -Recurse -Force
                Add-LogEntry "Logs utilisateur sauvegardés temporairement"
            }
            
            # Supprimer l'installation
            Remove-Item -Path $InstallPath -Recurse -Force
            
            # Restaurer les logs utilisateur
            if ($logsBackup -and (Test-Path $logsBackup)) {
                New-Item -ItemType Directory -Path $InstallPath -Force | Out-Null
                New-Item -ItemType Directory -Path $logsPath -Force | Out-Null
                Copy-Item -Path "$logsBackup\*" -Destination $logsPath -Recurse -Force
                Remove-Item -Path $logsBackup -Recurse -Force
                Add-LogEntry "Logs utilisateur restaurés"
            }
            
            Add-LogEntry "Installation existante supprimée avec succès" "SUCCESS"
            return $true
        }
        else {
            Add-LogEntry "Aucune installation existante à supprimer"
            return $true
        }
    }
    catch {
        Add-LogEntry "Erreur lors de la suppression : $($_.Exception.Message)" "ERROR"
        return $false
    }
}

<#
.SYNOPSIS
    Affiche les informations de mise à jour
#>
function Show-UpdateInfo {
    param(
        [hashtable]$UpdateInfo
    )
    
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Yellow
    Write-Host "║                    MISE À JOUR DÉTECTÉE                     ║" -ForegroundColor Yellow
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Yellow
    Write-Host ""
    
    if ($UpdateInfo.ExistingVersion) {
        Write-Host "📦 Version actuelle : " -NoNewline -ForegroundColor Cyan
        Write-Host "v$($UpdateInfo.ExistingVersion.Version)" -ForegroundColor White
        Write-Host "📅 Installée le : " -NoNewline -ForegroundColor Cyan
        Write-Host $UpdateInfo.ExistingVersion.InstallDate -ForegroundColor White
    } else {
        Write-Host "📦 Installation existante sans informations de version" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "🆕 Nouvelle version : " -NoNewline -ForegroundColor Green
    Write-Host "v$Global:OptiShellVersion" -ForegroundColor White
    Write-Host "🗓️  Date de build : " -NoNewline -ForegroundColor Green
    Write-Host $Global:OptiShellBuildDate -ForegroundColor White
    
    Write-Host ""
    Write-Host "🔄 Actions qui seront effectuées :" -ForegroundColor Yellow
    Write-Host "   • Sauvegarde de l'installation actuelle" -ForegroundColor White
    Write-Host "   • Suppression des anciens fichiers" -ForegroundColor White
    Write-Host "   • Installation de la nouvelle version" -ForegroundColor White
    Write-Host "   • Préservation des logs utilisateur" -ForegroundColor White
    Write-Host "   • Mise à jour des informations de version" -ForegroundColor White
    Write-Host ""
}

<#
.SYNOPSIS
    Gère le processus de mise à jour
#>
function Start-UpdateProcess {
    param(
        [string]$SourcePath,
        [string]$InstallPath
    )
    
    Add-LogEntry "=== DÉBUT DU PROCESSUS DE MISE À JOUR ==="
    
    $updateInfo = Test-IsUpdate
    
    if ($updateInfo.IsUpdate) {
        Show-UpdateInfo -UpdateInfo $updateInfo
        
        $confirm = Read-Host "Continuer avec la mise à jour ? (OUI pour confirmer)"
        
        if ($confirm -ne "OUI") {
            Add-LogEntry "Mise à jour annulée par l'utilisateur"
            return $false
        }
        
        # Étape 1 : Sauvegarde
        $backupPath = Backup-ExistingInstallation -InstallPath $InstallPath
        
        if ($backupPath) {
            Add-LogEntry "Sauvegarde créée : $backupPath"
        }
        
        # Étape 2 : Suppression
        $removeSuccess = Remove-ExistingInstallation -InstallPath $InstallPath
        
        if (-not $removeSuccess) {
            Add-LogEntry "Échec de la suppression de l'installation existante" "ERROR"
            return $false
        }
        
        Add-LogEntry "Mise à jour préparée avec succès" "SUCCESS"
        return $true
    }
    else {
        Add-LogEntry "Nouvelle installation détectée"
        return $true
    }
}

<#
.SYNOPSIS
    Affiche les informations de version
#>
function Show-VersionInfo {
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║                    INFORMATIONS VERSION                     ║" -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "🔧 OptiShell Version : " -NoNewline -ForegroundColor Yellow
    Write-Host "v$Global:OptiShellVersion" -ForegroundColor Green
    Write-Host "📅 Date de build : " -NoNewline -ForegroundColor Yellow
    Write-Host $Global:OptiShellBuildDate -ForegroundColor Green
    Write-Host ""
    
    # Vérifier la version installée
    $installed = Get-InstalledVersion
    if ($installed) {
        Write-Host "📦 Version installée : " -NoNewline -ForegroundColor Cyan
        Write-Host "v$($installed.Version)" -ForegroundColor White
        Write-Host "📍 Chemin d'installation : " -NoNewline -ForegroundColor Cyan
        Write-Host $installed.InstallPath -ForegroundColor White
        Write-Host "📅 Date d'installation : " -NoNewline -ForegroundColor Cyan
        Write-Host $installed.InstallDate -ForegroundColor White
    } else {
        Write-Host "📦 OptiShell n'est pas installé" -ForegroundColor Yellow
    }
    
    Write-Host ""
}

# Les fonctions sont automatiquement disponibles via dot-sourcing
# Export-ModuleMember n'est pas nécessaire quand le module est chargé avec "."

Add-LogEntry "=== MODULE GESTIONNAIRE DE VERSIONS CHARGÉ ===" "SUCCESS"

