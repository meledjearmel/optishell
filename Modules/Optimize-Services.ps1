<#
.SYNOPSIS
    Module d'optimisation des services Windows
.DESCRIPTION
    Identifie et propose de désactiver les services inutiles pour améliorer les performances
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

Add-LogEntry "=== DÉBUT OPTIMISATION SERVICES ==="

# Fonction pour obtenir les informations détaillées d'un service
function Get-ServiceDetails {
    param([string]$ServiceName)
    
    try {
        $service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
        if ($service) {
            $wmiService = Get-WmiObject -Class Win32_Service -Filter "Name='$ServiceName'"
            return [PSCustomObject]@{
                Name = $service.Name
                DisplayName = $service.DisplayName
                Status = $service.Status
                StartType = $service.StartType
                Description = $wmiService.Description
                ProcessId = $service.ProcessId
                MemoryUsage = if ($service.ProcessId) { 
                    (Get-Process -Id $service.ProcessId -ErrorAction SilentlyContinue).WorkingSet64 / 1MB 
                } else { 0 }
            }
        }
    }
    catch {
        return $null
    }
}

# Liste des services potentiellement inutiles avec leurs descriptions
$unnecessaryServices = @(
    @{ Name = "Fax"; Description = "Service de télécopie Windows" },
    @{ Name = "WSearch"; Description = "Service de recherche Windows" },
    @{ Name = "Themes"; Description = "Service de thèmes Windows" },
    @{ Name = "TabletInputService"; Description = "Service de saisie tablette PC" },
    @{ Name = "WbioSrvc"; Description = "Service biométrique Windows" },
    @{ Name = "WMPNetworkSvc"; Description = "Service de partage réseau Windows Media Player" },
    @{ Name = "XboxGipSvc"; Description = "Service Xbox Accessory Management" },
    @{ Name = "XboxNetApiSvc"; Description = "Service Xbox Live Networking" },
    @{ Name = "PcaSvc"; Description = "Program Compatibility Assistant" },
    @{ Name = "WpnService"; Description = "Service de notifications Windows Push" },
    @{ Name = "MapsBroker"; Description = "Service de téléchargement de cartes" },
    @{ Name = "lfsvc"; Description = "Service de géolocalisation" },
    @{ Name = "DoSvc"; Description = "Service de livraison d'optimisation" },
    @{ Name = "RetailDemo"; Description = "Service de démonstration Windows" },
    @{ Name = "wisvc"; Description = "Service Windows Insider" },
    @{ Name = "DiagTrack"; Description = "Service de télémétrie connectée" },
    @{ Name = "dmwappushservice"; Description = "Service de gestion des appareils WAP Push" },
    @{ Name = "HomeGroupListener"; Description = "Service d'écoute HomeGroup" },
    @{ Name = "HomeGroupProvider"; Description = "Service de fournisseur HomeGroup" },
    @{ Name = "PcaSvc"; Description = "Assistant Compatibilité des programmes" },
    @{ Name = "WerSvc"; Description = "Service Rapports d'erreurs Windows" },
    @{ Name = "WSearch"; Description = "Service de recherche Windows" },
    @{ Name = "WbioSrvc"; Description = "Service biométrique Windows" },
    @{ Name = "WMPNetworkSvc"; Description = "Service de partage réseau Windows Media Player" },
    @{ Name = "XboxGipSvc"; Description = "Service Xbox Accessory Management" },
    @{ Name = "XboxNetApiSvc"; Description = "Service Xbox Live Networking" }
)

# Analyse des services en cours d'exécution
Add-LogEntry "Analyse des services en cours d'exécution..."
$runningServices = @()
try {
    $runningServices = Get-Service -ErrorAction SilentlyContinue | Where-Object { 
        $_.Status -eq "Running" 
    } | Where-Object {
        # Filtrer les services qui causent des erreurs de permission
        $serviceName = $_.Name
        try {
            $null = Get-Service -Name $serviceName -ErrorAction Stop
            return $true
        } catch {
            return $false
        }
    }
} catch {
    Add-LogEntry "Erreur lors de l'analyse des services : $($_.Exception.Message)" "ERROR"
}
Add-LogEntry "Nombre total de services en cours d'exécution : $($runningServices.Count)"

# Identification des services inutiles en cours d'exécution
$unnecessaryRunningServices = @()
foreach ($service in $runningServices) {
    $unnecessaryService = $unnecessaryServices | Where-Object { $_.Name -eq $service.Name }
    if ($unnecessaryService) {
        $serviceDetails = Get-ServiceDetails -ServiceName $service.Name
        if ($serviceDetails) {
            $unnecessaryRunningServices += $serviceDetails
        }
    }
}

Add-LogEntry "Services inutiles identifiés en cours d'exécution : $($unnecessaryRunningServices.Count)"

# Affichage des services inutiles
if ($unnecessaryRunningServices.Count -gt 0) {
    Add-LogEntry "Services recommandés pour désactivation :"
    foreach ($service in $unnecessaryRunningServices) {
        $memoryUsage = [math]::Round($service.MemoryUsage, 2)
        Add-LogEntry "  - $($service.DisplayName) ($($service.Name)) - Mémoire : $memoryUsage MB"
        Add-LogEntry "    Description : $($service.Description)"
    }
    
    # Calcul de la mémoire totale utilisée par ces services
    $totalMemory = ($unnecessaryRunningServices | Measure-Object -Property MemoryUsage -Sum).Sum
    Add-LogEntry "Mémoire totale utilisée par les services inutiles : $([math]::Round($totalMemory, 2)) MB"
    
    # Demande de confirmation pour la désactivation
    Write-Host ""
    Write-Host "⚠️  ATTENTION : Désactiver des services peut affecter le système !" -ForegroundColor Red
    Write-Host "Cela peut libérer de la mémoire et améliorer les performances." -ForegroundColor Yellow
    Write-Host "ATTENTION : Certains services peuvent être nécessaires pour certaines fonctionnalités." -ForegroundColor Red
    Write-Host "Recommandation : Testez le système après désactivation." -ForegroundColor Yellow
    $confirm = Read-Host "Continuer ? (O/N)"
    
    if ($confirm -eq "O" -or $confirm -eq "o") {
        Add-LogEntry "Désactivation des services inutiles..."
        
        foreach ($service in $unnecessaryRunningServices) {
            try {
                # Arrêt du service
                Stop-Service -Name $service.Name -Force -ErrorAction SilentlyContinue
                Add-LogEntry "Service arrêté : $($service.DisplayName)"
                
                # Changement du type de démarrage en "Manuel"
                Set-Service -Name $service.Name -StartupType Manual -ErrorAction SilentlyContinue
                Add-LogEntry "Type de démarrage changé en Manuel : $($service.DisplayName)"
            }
            catch {
                Add-LogEntry "Erreur lors de la désactivation de $($service.DisplayName) : $($_.Exception.Message)" "ERROR"
            }
        }
        
        Add-LogEntry "Désactivation terminée. $($unnecessaryRunningServices.Count) services désactivés" "SUCCESS"
    }
    else {
        Add-LogEntry "Désactivation annulée par l'utilisateur"
    }
}

# Optimisation des services de démarrage automatique
Add-LogEntry "Analyse des services de démarrage automatique..."
$autoServices = @()
try {
    $autoServices = Get-Service -ErrorAction SilentlyContinue | Where-Object { 
        $_.StartType -eq "Automatic" 
    } | Where-Object {
        # Filtrer les services qui causent des erreurs de permission
        $serviceName = $_.Name
        try {
            $null = Get-Service -Name $serviceName -ErrorAction Stop
            return $true
        } catch {
            return $false
        }
    }
} catch {
    Add-LogEntry "Erreur lors de l'analyse des services automatiques : $($_.Exception.Message)" "ERROR"
}
Add-LogEntry "Nombre de services en démarrage automatique : $($autoServices.Count)"

# Identification des services automatiques potentiellement inutiles
$unnecessaryAutoServices = @()
foreach ($service in $autoServices) {
    $unnecessaryService = $unnecessaryServices | Where-Object { $_.Name -eq $service.Name }
    if ($unnecessaryService) {
        $unnecessaryAutoServices += $service
    }
}

if ($unnecessaryAutoServices.Count -gt 0) {
    Add-LogEntry "Services en démarrage automatique recommandés pour changement en Manuel :"
    foreach ($service in $unnecessaryAutoServices) {
        Add-LogEntry "  - $($service.DisplayName) ($($service.Name))"
    }
    
    Write-Host ""
    Write-Host "Voulez-vous changer le type de démarrage de ces services en Manuel ?" -ForegroundColor Yellow
    $confirm = Read-Host "Continuer ? (O/N)"
    
    if ($confirm -eq "O" -or $confirm -eq "o") {
        foreach ($service in $unnecessaryAutoServices) {
            try {
                Set-Service -Name $service.Name -StartupType Manual -ErrorAction SilentlyContinue
                Add-LogEntry "Type de démarrage changé en Manuel : $($service.DisplayName)"
            }
            catch {
                Add-LogEntry "Erreur lors du changement de type de démarrage de $($service.DisplayName) : $($_.Exception.Message)" "ERROR"
            }
        }
    }
}

# Optimisation des services critiques (vérification)
Add-LogEntry "Vérification des services critiques..."
$criticalServices = @("winlogon", "lsass", "services", "spooler", "rpcss", "dcomlaunch")
foreach ($service in $criticalServices) {
    $serviceStatus = Get-Service -Name $service -ErrorAction SilentlyContinue
    if ($serviceStatus) {
        Add-LogEntry "Service critique $service : $($serviceStatus.Status)"
    }
}

Add-LogEntry "=== OPTIMISATION SERVICES TERMINÉE ===" "SUCCESS"
