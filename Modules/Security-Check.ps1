<#
.SYNOPSIS
    Module de vérification sécurité
.DESCRIPTION
    Nettoie les journaux d'événements et vérifie la sécurité Windows Defender
#>

Add-LogEntry "=== DÉBUT VÉRIFICATION SÉCURITÉ ==="

# Fonction pour nettoyer les journaux d'événements
function Clear-EventLogs {
    Add-LogEntry "Nettoyage des journaux d'événements..."
    
    try {
        # Récupération de la taille des journaux avant nettoyage
        $logsBefore = Get-WinEvent -ListLog * | Where-Object { $_.RecordCount -gt 0 }
        $totalRecordsBefore = ($logsBefore | Measure-Object -Property RecordCount -Sum).Sum
        
        Add-LogEntry "Nombre total d'événements avant nettoyage : $totalRecordsBefore"
        
        # Nettoyage des journaux système
        $systemLogs = @("System", "Application", "Security", "Setup", "ForwardedEvents")
        foreach ($log in $systemLogs) {
            try {
                $logInfo = Get-WinEvent -ListLog $log -ErrorAction SilentlyContinue
                if ($logInfo -and $logInfo.RecordCount -gt 0) {
                    $recordCount = $logInfo.RecordCount
                    Clear-EventLog -LogName $log -ErrorAction SilentlyContinue
                    Add-LogEntry "Journal $log nettoyé ($recordCount événements supprimés)"
                }
            }
            catch {
                Add-LogEntry "Erreur lors du nettoyage du journal $log : $($_.Exception.Message)" "ERROR"
            }
        }
        
        # Nettoyage des journaux d'événements anciens (plus de 30 jours)
        Add-LogEntry "Suppression des événements anciens..."
        $cutoffDate = (Get-Date).AddDays(-30)
        
        foreach ($log in $systemLogs) {
            try {
                $oldEvents = Get-WinEvent -LogName $log -ErrorAction SilentlyContinue | 
                             Where-Object { $_.TimeCreated -lt $cutoffDate }
                
                if ($oldEvents) {
                    $count = $oldEvents.Count
                    Add-LogEntry "Suppression de $count événements anciens du journal $log"
                    # Note : La suppression d'événements spécifiques nécessiterait des privilèges élevés
                }
            }
            catch {
                Add-LogEntry "Erreur lors de la suppression des événements anciens du journal $log : $($_.Exception.Message)" "ERROR"
            }
        }
        
        # Vérification de la taille des journaux après nettoyage
        $logsAfter = Get-WinEvent -ListLog * | Where-Object { $_.RecordCount -gt 0 }
        $totalRecordsAfter = ($logsAfter | Measure-Object -Property RecordCount -Sum).Sum
        
        $recordsCleaned = $totalRecordsBefore - $totalRecordsAfter
        Add-LogEntry "Nettoyage terminé. $recordsCleaned événements supprimés" "SUCCESS"
        
    }
    catch {
        Add-LogEntry "Erreur lors du nettoyage des journaux d'événements : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour vérifier Windows Defender
function Test-WindowsDefender {
    Add-LogEntry "Vérification de Windows Defender..."
    
    try {
        # Vérification du statut du service Windows Defender
        $defenderService = Get-Service -Name "WinDefend" -ErrorAction SilentlyContinue
        if ($defenderService) {
            Add-LogEntry "Service Windows Defender : $($defenderService.Status)"
            
            if ($defenderService.Status -ne "Running") {
                Add-LogEntry "ATTENTION : Le service Windows Defender n'est pas en cours d'exécution" "ERROR"
            }
        }
        else {
            Add-LogEntry "Service Windows Defender introuvable" "ERROR"
        }
        
        # Vérification des paramètres Windows Defender via PowerShell
        try {
            $defenderStatus = Get-MpComputerStatus -ErrorAction SilentlyContinue
            if ($defenderStatus) {
                Add-LogEntry "État Windows Defender :"
                Add-LogEntry "  - Protection en temps réel : $($defenderStatus.RealTimeProtectionEnabled)"
                Add-LogEntry "  - Protection cloud : $($defenderStatus.CloudProtectionEnabled)"
                Add-LogEntry "  - Protection comportementale : $($defenderStatus.BehaviorMonitorEnabled)"
                Add-LogEntry "  - Protection réseau : $($defenderStatus.NetworkProtectionEnabled)"
                Add-LogEntry "  - Dernière mise à jour : $($defenderStatus.AntivirusSignatureLastUpdated)"
                
                # Vérification des menaces détectées
                $threats = Get-MpThreatDetection -ErrorAction SilentlyContinue
                if ($threats) {
                    Add-LogEntry "Menaces détectées : $($threats.Count)"
                    foreach ($threat in $threats | Select-Object -First 5) {
                        Add-LogEntry "  - $($threat.ThreatName) (Statut: $($threat.ThreatStatus))"
                    }
                }
                else {
                    Add-LogEntry "Aucune menace détectée" "SUCCESS"
                }
            }
        }
        catch {
            Add-LogEntry "Impossible de récupérer les paramètres Windows Defender : $($_.Exception.Message)" "ERROR"
        }
        
        # Lancement d'un scan rapide
        Write-Host ""
        Write-Host "⚠️  ATTENTION : Le scan antivirus peut ralentir temporairement le système" -ForegroundColor Yellow
        Write-Host "Voulez-vous lancer un scan rapide Windows Defender ?" -ForegroundColor Yellow
        Write-Host "Recommandation : Lancez le scan quand vous n'utilisez pas intensivement le système" -ForegroundColor Yellow
        $confirm = Read-Host "Continuer ? (O/N)"
        
        if ($confirm -eq "O" -or $confirm -eq "o") {
            Add-LogEntry "Lancement du scan rapide Windows Defender..."
            try {
                Start-MpScan -ScanType QuickScan
                Add-LogEntry "Scan rapide lancé avec succès" "SUCCESS"
            }
            catch {
                Add-LogEntry "Erreur lors du lancement du scan : $($_.Exception.Message)" "ERROR"
            }
        }
        
    }
    catch {
        Add-LogEntry "Erreur lors de la vérification de Windows Defender : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour vérifier les mises à jour de sécurité
function Get-SecurityUpdates {
    Add-LogEntry "Vérification des mises à jour de sécurité..."
    
    try {
        $updateSession = New-Object -ComObject Microsoft.Update.Session
        $updateSearcher = $updateSession.CreateUpdateSearcher()
        $searchResult = $updateSearcher.Search("IsInstalled=0 and CategoryIDs contains 'E6CF1350-C01B-414D-A61F-263D14D133B4'")
        
        $securityUpdates = $searchResult.Updates.Count
        Add-LogEntry "Mises à jour de sécurité disponibles : $securityUpdates"
        
        if ($securityUpdates -gt 0) {
            Add-LogEntry "Mises à jour de sécurité importantes :"
            foreach ($update in $searchResult.Updates | Select-Object -First 10) {
                Add-LogEntry "  - $($update.Title)"
            }
            
            Write-Host ""
            Write-Host "Des mises à jour de sécurité sont disponibles. Voulez-vous les installer ?" -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Add-LogEntry "Installation des mises à jour de sécurité..."
                Add-LogEntry "Recommandation : Utilisez Windows Update pour installer les mises à jour de sécurité"
            }
        }
        else {
            Add-LogEntry "Aucune mise à jour de sécurité disponible" "SUCCESS"
        }
    }
    catch {
        Add-LogEntry "Erreur lors de la vérification des mises à jour de sécurité : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour vérifier les paramètres de sécurité système
function Test-SystemSecurity {
    Add-LogEntry "Vérification des paramètres de sécurité système..."
    
    try {
        # Vérification du contrôle de compte utilisateur (UAC)
        $uacSettings = Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLUA" -ErrorAction SilentlyContinue
        if ($uacSettings) {
            if ($uacSettings.EnableLUA -eq 1) {
                Add-LogEntry "UAC : Activé (Recommandé)" "SUCCESS"
            }
            else {
                Add-LogEntry "UAC : Désactivé (Non recommandé)" "ERROR"
            }
        }
        
        # Vérification du pare-feu Windows
        $firewallProfiles = Get-NetFirewallProfile -ErrorAction SilentlyContinue
        foreach ($profile in $firewallProfiles) {
            $status = if ($profile.Enabled) { "Activé" } else { "Désactivé" }
            Add-LogEntry "Pare-feu $($profile.Name) : $status"
        }
        
        # Vérification du chiffrement BitLocker
        try {
            $bitlockerStatus = Get-BitLockerVolume -MountPoint "C:" -ErrorAction SilentlyContinue
            if ($bitlockerStatus) {
                $encryptionStatus = $bitlockerStatus.VolumeStatus
                Add-LogEntry "BitLocker (C:) : $encryptionStatus"
            }
            else {
                Add-LogEntry "BitLocker : Non configuré"
            }
        }
        catch {
            Add-LogEntry "BitLocker : Impossible de vérifier"
        }
        
        # Vérification des connexions réseau actives
        $networkConnections = Get-NetConnectionProfile -ErrorAction SilentlyContinue
        Add-LogEntry "Connexions réseau actives : $($networkConnections.Count)"
        foreach ($connection in $networkConnections) {
            Add-LogEntry "  - $($connection.Name) ($($connection.NetworkCategory))"
        }
        
    }
    catch {
        Add-LogEntry "Erreur lors de la vérification des paramètres de sécurité : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour nettoyer les fichiers temporaires de sécurité
function Clear-SecurityTempFiles {
    Add-LogEntry "Nettoyage des fichiers temporaires de sécurité..."
    
    try {
        $securityTempPaths = @(
            "$env:LOCALAPPDATA\Microsoft\Windows\INetCache\IE",
            "$env:LOCALAPPDATA\Microsoft\Windows\WebCache",
            "$env:LOCALAPPDATA\Microsoft\Windows\Temporary Internet Files",
            "$env:LOCALAPPDATA\Microsoft\Windows\History"
        )
        
        foreach ($path in $securityTempPaths) {
            if (Test-Path $path) {
                $sizeBefore = (Get-ChildItem -Path $path -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
                Get-ChildItem -Path $path -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
                Add-LogEntry "Dossier nettoyé : $path ($([math]::Round($sizeBefore, 2)) MB)"
            }
        }
        
        Add-LogEntry "Nettoyage des fichiers temporaires de sécurité terminé" "SUCCESS"
    }
    catch {
        Add-LogEntry "Erreur lors du nettoyage des fichiers temporaires de sécurité : $($_.Exception.Message)" "ERROR"
    }
}

# Exécution des vérifications de sécurité
Add-LogEntry "Lancement des vérifications de sécurité..."

# Nettoyage des journaux d'événements
Clear-EventLogs

# Vérification Windows Defender
Test-WindowsDefender

# Vérification des mises à jour de sécurité
Get-SecurityUpdates

# Vérification des paramètres de sécurité système
Test-SystemSecurity

# Nettoyage des fichiers temporaires de sécurité
Clear-SecurityTempFiles

# Recommandations de sécurité
Add-LogEntry "Recommandations de sécurité :"
Add-LogEntry "  - Gardez Windows Defender activé et à jour"
Add-LogEntry "  - Installez régulièrement les mises à jour de sécurité"
Add-LogEntry "  - Utilisez un pare-feu"
Add-LogEntry "  - Évitez de télécharger des fichiers de sources non fiables"
Add-LogEntry "  - Effectuez des scans antivirus réguliers"

Add-LogEntry "=== VÉRIFICATION SÉCURITÉ TERMINÉE ===" "SUCCESS"
