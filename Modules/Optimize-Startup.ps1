<#
.SYNOPSIS
    Module d'optimisation des programmes de démarrage
.DESCRIPTION
    Analyse les programmes au démarrage et propose de désactiver ceux qui sont inutiles
#>

Add-LogEntry "=== DÉBUT OPTIMISATION PROGRAMMES DÉMARRAGE ==="

# Fonction pour obtenir les programmes de démarrage
function Get-StartupPrograms {
    $startupItems = @()
    
    # Registre HKCU
    $hkcuPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    if (Test-Path $hkcuPath) {
        Get-ItemProperty -Path $hkcuPath | ForEach-Object {
            $_.PSObject.Properties | Where-Object { $_.Name -notin @('PSPath', 'PSParentPath', 'PSChildName', 'PSProvider', 'PSDrive') } | ForEach-Object {
                $startupItems += [PSCustomObject]@{
                    Name = $_.Name
                    Command = $_.Value
                    Location = "HKCU\Run"
                    Status = "Enabled"
                }
            }
        }
    }
    
    # Registre HKLM
    $hklmPath = "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run"
    if (Test-Path $hklmPath) {
        Get-ItemProperty -Path $hklmPath | ForEach-Object {
            $_.PSObject.Properties | Where-Object { $_.Name -notin @('PSPath', 'PSParentPath', 'PSChildName', 'PSProvider', 'PSDrive') } | ForEach-Object {
                $startupItems += [PSCustomObject]@{
                    Name = $_.Name
                    Command = $_.Value
                    Location = "HKLM\Run"
                    Status = "Enabled"
                }
            }
        }
    }
    
    # Dossier de démarrage utilisateur
    $startupFolder = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"
    if (Test-Path $startupFolder) {
        Get-ChildItem -Path $startupFolder -File | ForEach-Object {
            $startupItems += [PSCustomObject]@{
                Name = $_.BaseName
                Command = $_.FullName
                Location = "Startup Folder"
                Status = "Enabled"
            }
        }
    }
    
    # Dossier de démarrage système
    $systemStartupFolder = "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Startup"
    if (Test-Path $systemStartupFolder) {
        Get-ChildItem -Path $systemStartupFolder -File | ForEach-Object {
            $startupItems += [PSCustomObject]@{
                Name = $_.BaseName
                Command = $_.FullName
                Location = "System Startup Folder"
                Status = "Enabled"
            }
        }
    }
    
    return $startupItems
}

# Fonction pour identifier les programmes potentiellement inutiles
function Get-PotentiallyUnnecessaryPrograms {
    param([array]$StartupItems)
    
    $unnecessaryPatterns = @(
        "update", "updater", "helper", "launcher", "tray", "quicktime", 
        "adobe", "java", "flash", "shockwave", "realplayer", "quicktime",
        "itunes", "bonjour", "apple", "google", "chrome", "firefox",
        "skype", "teams", "discord", "steam", "origin", "battle.net",
        "nvidia", "amd", "intel", "dell", "hp", "lenovo", "acer",
        "ccleaner", "malwarebytes", "avast", "avg", "norton", "mcafee"
    )
    
    $unnecessaryItems = @()
    
    foreach ($item in $StartupItems) {
        foreach ($pattern in $unnecessaryPatterns) {
            if ($item.Name -like "*$pattern*" -or $item.Command -like "*$pattern*") {
                $unnecessaryItems += $item
                break
            }
        }
    }
    
    return $unnecessaryItems
}

# Analyse des programmes de démarrage
Add-LogEntry "Analyse des programmes de démarrage..."
$startupPrograms = Get-StartupPrograms
Add-LogEntry "Nombre total de programmes au démarrage : $($startupPrograms.Count)"

# Affichage des programmes trouvés
if ($startupPrograms.Count -gt 0) {
    Add-LogEntry "Programmes au démarrage :"
    foreach ($program in $startupPrograms) {
        Add-LogEntry "  - $($program.Name) ($($program.Location))"
    }
}

# Identification des programmes potentiellement inutiles
$unnecessaryPrograms = Get-PotentiallyUnnecessaryPrograms -StartupItems $startupPrograms
Add-LogEntry "Programmes potentiellement inutiles identifiés : $($unnecessaryPrograms.Count)"

if ($unnecessaryPrograms.Count -gt 0) {
    Add-LogEntry "Programmes recommandés pour désactivation :"
    foreach ($program in $unnecessaryPrograms) {
        Add-LogEntry "  - $($program.Name) ($($program.Location))"
    }
    
    # Demande de confirmation pour la désactivation
    Write-Host ""
    Write-Host "Voulez-vous désactiver les programmes identifiés comme inutiles ?" -ForegroundColor Yellow
    Write-Host "Cela peut améliorer le temps de démarrage." -ForegroundColor Yellow
    $confirm = Read-Host "Continuer ? (O/N)"
    
    if ($confirm -eq "O" -or $confirm -eq "o") {
        Add-LogEntry "Désactivation des programmes inutiles..."
        
        foreach ($program in $unnecessaryPrograms) {
            try {
                switch ($program.Location) {
                    "HKCU\Run" {
                        Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name $program.Name -ErrorAction SilentlyContinue
                        Add-LogEntry "Désactivé : $($program.Name) (HKCU)"
                    }
                    "HKLM\Run" {
                        Remove-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run" -Name $program.Name -ErrorAction SilentlyContinue
                        Add-LogEntry "Désactivé : $($program.Name) (HKLM)"
                    }
                    "Startup Folder" {
                        $startupPath = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\$($program.Name).lnk"
                        if (Test-Path $startupPath) {
                            Remove-Item -Path $startupPath -Force -ErrorAction SilentlyContinue
                            Add-LogEntry "Désactivé : $($program.Name) (Startup Folder)"
                        }
                    }
                    "System Startup Folder" {
                        $systemStartupPath = "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Startup\$($program.Name).lnk"
                        if (Test-Path $systemStartupPath) {
                            Remove-Item -Path $systemStartupPath -Force -ErrorAction SilentlyContinue
                            Add-LogEntry "Désactivé : $($program.Name) (System Startup Folder)"
                        }
                    }
                }
            }
            catch {
                Add-LogEntry "Erreur lors de la désactivation de $($program.Name) : $($_.Exception.Message)" "ERROR"
            }
        }
        
        Add-LogEntry "Désactivation terminée. $($unnecessaryPrograms.Count) programmes désactivés" "SUCCESS"
    }
    else {
        Add-LogEntry "Désactivation annulée par l'utilisateur"
    }
}

# Optimisation des services de démarrage
Add-LogEntry "Analyse des services de démarrage..."
$startupServices = Get-Service | Where-Object { $_.StartType -eq "Automatic" -and $_.Status -eq "Running" }

$unnecessaryServices = @(
    "Fax", "WSearch", "Themes", "TabletInputService", "WbioSrvc",
    "WMPNetworkSvc", "WSearch", "XboxGipSvc", "XboxNetApiSvc"
)

foreach ($service in $startupServices) {
    if ($service.Name -in $unnecessaryServices) {
        Add-LogEntry "Service potentiellement inutile trouvé : $($service.DisplayName) ($($service.Name))"
    }
}

Add-LogEntry "=== OPTIMISATION PROGRAMMES DÉMARRAGE TERMINÉE ===" "SUCCESS"
