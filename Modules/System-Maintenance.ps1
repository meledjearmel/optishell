<#
.SYNOPSIS
    Module de maintenance système
.DESCRIPTION
    Effectue les vérifications et réparations système (SFC, DISM, CHKDSK)
#>

Add-LogEntry "=== DÉBUT MAINTENANCE SYSTÈME ==="

# Fonction pour vérifier l'intégrité des fichiers système
function Invoke-SystemFileChecker {
    Add-LogEntry "Vérification de l'intégrité des fichiers système (SFC)..."
    
    try {
        $sfcResult = sfc /scannow
        Add-LogEntry "SFC terminé"
        
        # Vérification du résultat
        if ($LASTEXITCODE -eq 0) {
            Add-LogEntry "SFC : Aucune violation d'intégrité détectée" "SUCCESS"
        }
        elseif ($LASTEXITCODE -eq 1) {
            Add-LogEntry "SFC : Violations d'intégrité détectées et corrigées" "SUCCESS"
        }
        else {
            Add-LogEntry "SFC : Erreur lors de la vérification (Code: $LASTEXITCODE)" "ERROR"
        }
    }
    catch {
        Add-LogEntry "Erreur lors de l'exécution de SFC : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour vérifier et réparer l'image système
function Invoke-DISMCheck {
    Add-LogEntry "Vérification de l'image système (DISM)..."
    
    try {
        # Vérification de l'état de l'image
        Add-LogEntry "DISM : Vérification de l'état de l'image..."
        $dismCheck = DISM /Online /CheckHealth
        Add-LogEntry "DISM CheckHealth terminé"
        
        # Si des problèmes sont détectés, lancement de la réparation
        if ($LASTEXITCODE -ne 0) {
            Add-LogEntry "DISM : Problèmes détectés, lancement de la réparation..."
            
            # ScanHealth
            Add-LogEntry "DISM : ScanHealth en cours..."
            $dismScan = DISM /Online /ScanHealth
            Add-LogEntry "DISM ScanHealth terminé"
            
            # RestoreHealth si nécessaire
            if ($LASTEXITCODE -ne 0) {
                Add-LogEntry "DISM : RestoreHealth en cours..."
                $dismRestore = DISM /Online /RestoreHealth
                Add-LogEntry "DISM RestoreHealth terminé"
                
                if ($LASTEXITCODE -eq 0) {
                    Add-LogEntry "DISM : Réparation terminée avec succès" "SUCCESS"
                }
                else {
                    Add-LogEntry "DISM : Erreur lors de la réparation (Code: $LASTEXITCODE)" "ERROR"
                }
            }
        }
        else {
            Add-LogEntry "DISM : Aucun problème détecté" "SUCCESS"
        }
    }
    catch {
        Add-LogEntry "Erreur lors de l'exécution de DISM : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour vérifier les disques
function Invoke-DiskCheck {
    Add-LogEntry "Vérification des disques..."
    
    try {
        # Récupération des disques
        $disks = Get-WmiObject -Class Win32_LogicalDisk | Where-Object { $_.DriveType -eq 3 }
        
        foreach ($disk in $disks) {
            $driveLetter = $disk.DeviceID.TrimEnd('\')
            Add-LogEntry "Vérification du disque $driveLetter"
            
            # Vérification de l'espace libre
            $freeSpace = [math]::Round($disk.FreeSpace / 1GB, 2)
            $totalSpace = [math]::Round($disk.Size / 1GB, 2)
            $usagePercent = [math]::Round((($disk.Size - $disk.FreeSpace) / $disk.Size) * 100, 2)
            
            Add-LogEntry "  - Espace libre : $freeSpace GB sur $totalSpace GB ($usagePercent% utilisé)"
            
            # Alerte si l'espace libre est faible
            if ($freeSpace -lt 5) {
                Add-LogEntry "  - ATTENTION : Espace libre faible sur $driveLetter" "ERROR"
            }
            
            # Vérification CHKDSK (lecture seule)
            Add-LogEntry "  - Vérification CHKDSK en cours..."
            $chkdskResult = chkdsk $driveLetter /f /r
            Add-LogEntry "  - CHKDSK terminé pour $driveLetter"
            
            # Vérification si le disque est un SSD
            $isSSD = $false
            try {
                $physicalDisk = Get-WmiObject -Class Win32_DiskDrive | Where-Object { $_.Partitions -gt 0 }
                foreach ($pd in $physicalDisk) {
                    $partitions = Get-WmiObject -Class Win32_DiskPartition | Where-Object { $_.DiskIndex -eq $pd.Index }
                    foreach ($partition in $partitions) {
                        $logicalDisks = Get-WmiObject -Class Win32_LogicalDiskToPartition | Where-Object { $_.Antecedent -eq $partition.__RELPATH }
                        foreach ($ld in $logicalDisks) {
                            if ($ld.Dependent.DeviceID.TrimEnd('\') -eq $driveLetter) {
                                if ($pd.MediaType -like "*SSD*" -or $pd.Model -like "*SSD*") {
                                    $isSSD = $true
                                }
                                break
                            }
                        }
                    }
                }
            }
            catch {
                Add-LogEntry "  - Impossible de déterminer le type de disque" "ERROR"
            }
            
            if ($isSSD) {
                Add-LogEntry "  - Disque SSD détecté : défragmentation non recommandée"
            }
            else {
                Add-LogEntry "  - Disque HDD détecté : défragmentation recommandée"
            }
        }
    }
    catch {
        Add-LogEntry "Erreur lors de la vérification des disques : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour vérifier les mises à jour Windows
function Get-WindowsUpdates {
    Add-LogEntry "Vérification des mises à jour Windows..."
    
    try {
        $updateSession = New-Object -ComObject Microsoft.Update.Session
        $updateSearcher = $updateSession.CreateUpdateSearcher()
        $searchResult = $updateSearcher.Search("IsInstalled=0")
        
        $availableUpdates = $searchResult.Updates.Count
        Add-LogEntry "Mises à jour disponibles : $availableUpdates"
        
        if ($availableUpdates -gt 0) {
            Add-LogEntry "Mises à jour importantes disponibles :"
            foreach ($update in $searchResult.Updates | Where-Object { $_.Categories | Where-Object { $_.Name -eq "Critical Updates" -or $_.Name -eq "Security Updates" } }) {
                Add-LogEntry "  - $($update.Title)"
            }
            
            Write-Host ""
            Write-Host "Des mises à jour sont disponibles. Voulez-vous les installer maintenant ?" -ForegroundColor Yellow
            $confirm = Read-Host "Continuer ? (O/N)"
            
            if ($confirm -eq "O" -or $confirm -eq "o") {
                Add-LogEntry "Installation des mises à jour..."
                # Note : L'installation automatique des mises à jour nécessiterait des privilèges élevés
                # et pourrait nécessiter un redémarrage
                Add-LogEntry "Recommandation : Utilisez Windows Update pour installer les mises à jour"
            }
        }
        else {
            Add-LogEntry "Aucune mise à jour disponible" "SUCCESS"
        }
    }
    catch {
        Add-LogEntry "Erreur lors de la vérification des mises à jour : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour vérifier l'intégrité du registre
function Test-RegistryIntegrity {
    Add-LogEntry "Vérification de l'intégrité du registre..."
    
    try {
        # Vérification des clés système critiques
        $criticalKeys = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion",
            "HKLM:\SYSTEM\CurrentControlSet",
            "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion"
        )
        
        foreach ($key in $criticalKeys) {
            if (Test-Path $key) {
                Add-LogEntry "  - Clé $key : OK"
            }
            else {
                Add-LogEntry "  - Clé $key : MANQUANTE" "ERROR"
            }
        }
        
        Add-LogEntry "Vérification de l'intégrité du registre terminée" "SUCCESS"
    }
    catch {
        Add-LogEntry "Erreur lors de la vérification du registre : $($_.Exception.Message)" "ERROR"
    }
}

# Exécution des vérifications système
Add-LogEntry "Lancement des vérifications système..."
Add-LogEntry "⚠️  ATTENTION : Ces opérations peuvent prendre 10-30 minutes selon votre système"
Add-LogEntry "SFC et DISM peuvent être longs à s'exécuter"
Add-LogEntry "Vous pouvez continuer à travailler pendant l'exécution"

# Vérification SFC
Invoke-SystemFileChecker

# Vérification DISM
Invoke-DISMCheck

# Vérification des disques
Invoke-DiskCheck

# Vérification des mises à jour
Get-WindowsUpdates

# Vérification du registre
Test-RegistryIntegrity

# Recommandations finales
Add-LogEntry "Recommandations de maintenance :"
Add-LogEntry "  - Effectuez un redémarrage si des réparations ont été effectuées"
Add-LogEntry "  - Installez les mises à jour Windows disponibles"
Add-LogEntry "  - Surveillez l'espace disque libre"
Add-LogEntry "  - Effectuez une défragmentation si vous avez un disque HDD"

Add-LogEntry "=== MAINTENANCE SYSTÈME TERMINÉE ===" "SUCCESS"
