<#
.SYNOPSIS
    Module de récupération d'informations système détaillées
.DESCRIPTION
    Récupère toutes les informations détaillées sur la machine : matériel, OS, logiciels, etc.
#>

Add-LogEntry "=== DÉBUT RÉCUPÉRATION INFORMATIONS SYSTÈME ==="

# Fonction pour obtenir les informations de base du système
function Get-BasicSystemInfo {
    try {
        $computerSystem = Get-WmiObject -Class Win32_ComputerSystem
        $operatingSystem = Get-WmiObject -Class Win32_OperatingSystem
        
        $basicInfo = [PSCustomObject]@{
            ComputerName = $computerSystem.Name
            Manufacturer = $computerSystem.Manufacturer
            Model = $computerSystem.Model
            SerialNumber = $computerSystem.SerialNumber
            SystemType = $computerSystem.SystemType
            TotalPhysicalMemory = [math]::Round($computerSystem.TotalPhysicalMemory / 1GB, 2)
            OSName = $operatingSystem.Caption
            OSVersion = $operatingSystem.Version
            OSBuild = $operatingSystem.BuildNumber
            LastBootTime = $operatingSystem.LastBootUpTime
            CurrentUser = $env:USERNAME
            UserDomain = $env:USERDOMAIN
        }
        
        return $basicInfo
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des informations de base : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Fonction pour obtenir les informations détaillées du processeur
function Get-CPUInfo {
    try {
        $processors = Get-WmiObject -Class Win32_Processor
        $cpuInfo = @()
        
        foreach ($cpu in $processors) {
            $cpuDetails = [PSCustomObject]@{
                Name = $cpu.Name.Trim()
                Manufacturer = $cpu.Manufacturer
                Architecture = $cpu.Architecture
                NumberOfCores = $cpu.NumberOfCores
                NumberOfLogicalProcessors = $cpu.NumberOfLogicalProcessors
                MaxClockSpeed = "$($cpu.MaxClockSpeed) MHz"
                CurrentClockSpeed = "$($cpu.CurrentClockSpeed) MHz"
                L2CacheSize = if ($cpu.L2CacheSize) { "$($cpu.L2CacheSize) KB" } else { "N/A" }
                L3CacheSize = if ($cpu.L3CacheSize) { "$($cpu.L3CacheSize) KB" } else { "N/A" }
                SocketDesignation = $cpu.SocketDesignation
                ProcessorId = $cpu.ProcessorId
            }
            $cpuInfo += $cpuDetails
        }
        
        return $cpuInfo
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des informations CPU : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Fonction pour obtenir les informations détaillées de la RAM
function Get-MemoryInfo {
    try {
        $physicalMemory = Get-WmiObject -Class Win32_PhysicalMemory
        $memoryInfo = @()
        
        foreach ($memory in $physicalMemory) {
            $memoryDetails = [PSCustomObject]@{
                Capacity = [math]::Round($memory.Capacity / 1GB, 2)
                CapacityGB = [math]::Round($memory.Capacity / 1GB, 2)
                Speed = if ($memory.Speed) { "$($memory.Speed) MHz" } else { "N/A" }
                MemoryType = $memory.MemoryType
                FormFactor = $memory.FormFactor
                DeviceLocator = $memory.DeviceLocator
                BankLabel = $memory.BankLabel
                Manufacturer = $memory.Manufacturer
                PartNumber = $memory.PartNumber
                SerialNumber = $memory.SerialNumber
            }
            $memoryInfo += $memoryDetails
        }
        
        return $memoryInfo
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des informations mémoire : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Fonction pour obtenir les informations des disques
function Get-DiskInfo {
    try {
        $disks = Get-WmiObject -Class Win32_DiskDrive
        $diskInfo = @()
        
        foreach ($disk in $disks) {
            $diskDetails = [PSCustomObject]@{
                Model = $disk.Model
                Manufacturer = $disk.Manufacturer
                Size = [math]::Round($disk.Size / 1GB, 2)
                SizeGB = [math]::Round($disk.Size / 1GB, 2)
                InterfaceType = $disk.InterfaceType
                MediaType = $disk.MediaType
                SerialNumber = $disk.SerialNumber
                Partitions = $disk.Partitions
                Status = $disk.Status
            }
            $diskInfo += $diskDetails
        }
        
        return $diskInfo
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des informations disque : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Fonction pour obtenir les informations de la carte graphique
function Get-GraphicsInfo {
    try {
        $graphics = Get-WmiObject -Class Win32_VideoController
        $graphicsInfo = @()
        
        foreach ($gpu in $graphics) {
            $gpuDetails = [PSCustomObject]@{
                Name = $gpu.Name
                AdapterRAM = if ($gpu.AdapterRAM) { [math]::Round($gpu.AdapterRAM / 1MB, 2) } else { "N/A" }
                DriverVersion = $gpu.DriverVersion
                VideoProcessor = $gpu.VideoProcessor
                VideoModeDescription = $gpu.VideoModeDescription
            }
            $graphicsInfo += $gpuDetails
        }
        
        return $graphicsInfo
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des informations graphiques : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Fonction pour obtenir les informations réseau
function Get-NetworkInfo {
    try {
        $networkAdapters = Get-WmiObject -Class Win32_NetworkAdapter | Where-Object { $_.PhysicalAdapter -eq $true }
        $networkInfo = @()
        
        foreach ($adapter in $networkAdapters) {
            $adapterDetails = [PSCustomObject]@{
                Name = $adapter.Name
                AdapterType = $adapter.AdapterType
                MACAddress = $adapter.MACAddress
                Speed = if ($adapter.Speed) { "$([math]::Round($adapter.Speed / 1MB, 2)) Mbps" } else { "N/A" }
                Status = $adapter.Status
            }
            $networkInfo += $adapterDetails
        }
        
        return $networkInfo
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des informations réseau : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Fonction pour vérifier la version d'Office
function Get-OfficeInfo {
    try {
        $officeInfo = @()
        
        # Vérification des versions Office installées
        $officePaths = @(
            "HKLM:\SOFTWARE\Microsoft\Office",
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Office"
        )
        
        foreach ($path in $officePaths) {
            if (Test-Path $path) {
                $officeVersions = Get-ChildItem -Path $path -ErrorAction SilentlyContinue
                foreach ($version in $officeVersions) {
                    $versionName = $version.PSChildName
                    $versionPath = Join-Path $path $versionName
                    
                    # Vérification des applications Office
                    $applications = @("Word", "Excel", "PowerPoint", "Outlook", "Access")
                    foreach ($app in $applications) {
                        $appPath = Join-Path $versionPath $app
                        if (Test-Path $appPath) {
                            $appInfo = Get-ItemProperty -Path $appPath -ErrorAction SilentlyContinue
                            if ($appInfo) {
                                $officeDetails = [PSCustomObject]@{
                                    Application = $app
                                    Version = $versionName
                                    Path = $appPath
                                }
                                $officeInfo += $officeDetails
                            }
                        }
                    }
                }
            }
        }
        
        return $officeInfo
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des informations Office : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Fonction pour obtenir les informations BIOS
function Get-BIOSInfo {
    try {
        $bios = Get-WmiObject -Class Win32_BIOS
        $biosInfo = [PSCustomObject]@{
            Manufacturer = $bios.Manufacturer
            Version = $bios.Version
            ReleaseDate = $bios.ReleaseDate
            SerialNumber = $bios.SerialNumber
            SMBIOSBIOSVersion = $bios.SMBIOSBIOSVersion
        }
        
        return $biosInfo
    }
    catch {
        Add-LogEntry "Erreur lors de la récupération des informations BIOS : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Récupération et affichage des informations
Add-LogEntry "Récupération des informations système..."
Add-LogEntry "Note : Cette opération est non-intrusive et n'interrompt pas votre travail"

# Informations de base
$basicInfo = Get-BasicSystemInfo
if ($basicInfo) {
    Add-LogEntry "=== INFORMATIONS DE BASE ==="
    Add-LogEntry "Nom de l'ordinateur : $($basicInfo.ComputerName)"
    Add-LogEntry "Fabricant : $($basicInfo.Manufacturer)"
    Add-LogEntry "Modèle : $($basicInfo.Model)"
    Add-LogEntry "Numéro de série : $($basicInfo.SerialNumber)"
    Add-LogEntry "Type de système : $($basicInfo.SystemType)"
    Add-LogEntry "Mémoire totale : $($basicInfo.TotalPhysicalMemory) GB"
    Add-LogEntry "Système d'exploitation : $($basicInfo.OSName)"
    Add-LogEntry "Version OS : $($basicInfo.OSVersion)"
    Add-LogEntry "Build OS : $($basicInfo.OSBuild)"
    Add-LogEntry "Utilisateur actuel : $($basicInfo.CurrentUser)"
    Add-LogEntry "Domaine utilisateur : $($basicInfo.UserDomain)"
    Add-LogEntry "Dernier démarrage : $($basicInfo.LastBootTime)"
}

# Informations CPU
$cpuInfo = Get-CPUInfo
if ($cpuInfo) {
    Add-LogEntry ""
    Add-LogEntry "=== INFORMATIONS PROCESSEUR ==="
    foreach ($cpu in $cpuInfo) {
        Add-LogEntry "Nom : $($cpu.Name)"
        Add-LogEntry "Fabricant : $($cpu.Manufacturer)"
        Add-LogEntry "Architecture : $($cpu.Architecture)"
        Add-LogEntry "Cœurs physiques : $($cpu.NumberOfCores)"
        Add-LogEntry "Processeurs logiques : $($cpu.NumberOfLogicalProcessors)"
        Add-LogEntry "Fréquence max : $($cpu.MaxClockSpeed)"
        Add-LogEntry "Fréquence actuelle : $($cpu.CurrentClockSpeed)"
        Add-LogEntry "Cache L2 : $($cpu.L2CacheSize)"
        Add-LogEntry "Cache L3 : $($cpu.L3CacheSize)"
        Add-LogEntry "Socket : $($cpu.SocketDesignation)"
        Add-LogEntry "ID Processeur : $($cpu.ProcessorId)"
    }
}

# Informations mémoire
$memoryInfo = Get-MemoryInfo
if ($memoryInfo) {
    Add-LogEntry ""
    Add-LogEntry "=== INFORMATIONS MÉMOIRE ==="
    $totalMemory = 0
    foreach ($memory in $memoryInfo) {
        Add-LogEntry "Module : $($memory.DeviceLocator)"
        Add-LogEntry "  Capacité : $($memory.CapacityGB) GB"
        Add-LogEntry "  Vitesse : $($memory.Speed)"
        Add-LogEntry "  Type : $($memory.MemoryType)"
        Add-LogEntry "  Format : $($memory.FormFactor)"
        Add-LogEntry "  Fabricant : $($memory.Manufacturer)"
        Add-LogEntry "  Numéro de série : $($memory.SerialNumber)"
        $totalMemory += $memory.CapacityGB
    }
    Add-LogEntry "Mémoire totale installée : $totalMemory GB"
}

# Informations disques
$diskInfo = Get-DiskInfo
if ($diskInfo) {
    Add-LogEntry ""
    Add-LogEntry "=== INFORMATIONS DISQUES ==="
    foreach ($disk in $diskInfo) {
        Add-LogEntry "Modèle : $($disk.Model)"
        Add-LogEntry "  Fabricant : $($disk.Manufacturer)"
        Add-LogEntry "  Capacité : $($disk.SizeGB) GB"
        Add-LogEntry "  Interface : $($disk.InterfaceType)"
        Add-LogEntry "  Type de média : $($disk.MediaType)"
        Add-LogEntry "  Numéro de série : $($disk.SerialNumber)"
        Add-LogEntry "  Partitions : $($disk.Partitions)"
        Add-LogEntry "  Statut : $($disk.Status)"
    }
}

# Informations graphiques
$graphicsInfo = Get-GraphicsInfo
if ($graphicsInfo) {
    Add-LogEntry ""
    Add-LogEntry "=== INFORMATIONS CARTES GRAPHIQUES ==="
    foreach ($gpu in $graphicsInfo) {
        Add-LogEntry "Nom : $($gpu.Name)"
        Add-LogEntry "  Mémoire : $($gpu.AdapterRAM) MB"
        Add-LogEntry "  Version pilote : $($gpu.DriverVersion)"
        Add-LogEntry "  Processeur vidéo : $($gpu.VideoProcessor)"
        Add-LogEntry "  Mode vidéo : $($gpu.VideoModeDescription)"
    }
}

# Informations réseau
$networkInfo = Get-NetworkInfo
if ($networkInfo) {
    Add-LogEntry ""
    Add-LogEntry "=== INFORMATIONS RÉSEAU ==="
    foreach ($adapter in $networkInfo) {
        Add-LogEntry "Nom : $($adapter.Name)"
        Add-LogEntry "  Type : $($adapter.AdapterType)"
        Add-LogEntry "  Adresse MAC : $($adapter.MACAddress)"
        Add-LogEntry "  Vitesse : $($adapter.Speed)"
        Add-LogEntry "  Statut : $($adapter.Status)"
    }
}

# Informations Office
$officeInfo = Get-OfficeInfo
if ($officeInfo) {
    Add-LogEntry ""
    Add-LogEntry "=== INFORMATIONS OFFICE ==="
    foreach ($office in $officeInfo) {
        Add-LogEntry "Application : $($office.Application)"
        Add-LogEntry "  Version : $($office.Version)"
    }
} else {
    Add-LogEntry "Aucune version d'Office détectée"
}

# Informations BIOS
$biosInfo = Get-BIOSInfo
if ($biosInfo) {
    Add-LogEntry ""
    Add-LogEntry "=== INFORMATIONS BIOS ==="
    Add-LogEntry "Fabricant : $($biosInfo.Manufacturer)"
    Add-LogEntry "Version : $($biosInfo.Version)"
    Add-LogEntry "Date de sortie : $($biosInfo.ReleaseDate)"
    Add-LogEntry "Numéro de série : $($biosInfo.SerialNumber)"
    Add-LogEntry "Version SMBIOS : $($biosInfo.SMBIOSBIOSVersion)"
}

# Génération d'un rapport détaillé
Add-LogEntry ""
Add-LogEntry "=== GÉNÉRATION DU RAPPORT DÉTAILLÉ ==="

$reportData = [PSCustomObject]@{
    BasicInfo = $basicInfo
    CPUInfo = $cpuInfo
    MemoryInfo = $memoryInfo
    DiskInfo = $diskInfo
    GraphicsInfo = $graphicsInfo
    NetworkInfo = $networkInfo
    OfficeInfo = $officeInfo
    BIOSInfo = $biosInfo
    ReportDate = Get-Date
}

# Sauvegarde du rapport dans un fichier JSON
try {
    $reportPath = Join-Path $LogsPath "system-info-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $reportData | ConvertTo-Json -Depth 10 | Out-File -FilePath $reportPath -Encoding UTF8
    Add-LogEntry "Rapport détaillé sauvegardé : $reportPath" "SUCCESS"
} catch {
    Add-LogEntry "Erreur lors de la sauvegarde du rapport : $($_.Exception.Message)" "ERROR"
}

Add-LogEntry "=== RÉCUPÉRATION INFORMATIONS SYSTÈME TERMINÉE ===" "SUCCESS"
