<#
.SYNOPSIS
    Module d'optimisation mémoire et processus
.DESCRIPTION
    Libère la mémoire RAM et ferme les processus inutiles pour améliorer les performances
#>

Add-LogEntry "=== DÉBUT OPTIMISATION MÉMOIRE ET PROCESSUS ==="

# Fonction pour obtenir les informations mémoire
function Get-MemoryInfo {
    $memory = Get-WmiObject -Class Win32_OperatingSystem
    $totalMemory = [math]::Round($memory.TotalVisibleMemorySize / 1MB, 2)
    $freeMemory = [math]::Round($memory.FreePhysicalMemory / 1MB, 2)
    $usedMemory = $totalMemory - $freeMemory
    $memoryUsage = [math]::Round(($usedMemory / $totalMemory) * 100, 2)
    
    return [PSCustomObject]@{
        Total = $totalMemory
        Free = $freeMemory
        Used = $usedMemory
        UsagePercent = $memoryUsage
    }
}

# Fonction pour vider le cache mémoire
function Clear-MemoryCache {
    Add-LogEntry "Vidage du cache mémoire..."
    
    try {
        # Libération de la mémoire système
        [System.GC]::Collect()
        [System.GC]::WaitForPendingFinalizers()
        [System.GC]::Collect()
        
        # Libération de la mémoire du processus PowerShell
        [System.GC]::Collect()
        
        Add-LogEntry "Cache mémoire vidé avec succès" "SUCCESS"
    }
    catch {
        Add-LogEntry "Erreur lors du vidage du cache mémoire : $($_.Exception.Message)" "ERROR"
    }
}

# Fonction pour identifier les processus gourmands
function Get-HighMemoryProcesses {
    param([int]$ThresholdMB = 100)
    
    $processes = Get-Process | Where-Object { $_.WorkingSet64 -gt ($ThresholdMB * 1MB) } | 
                 Sort-Object WorkingSet64 -Descending | 
                 Select-Object Name, Id, @{Name="MemoryMB";Expression={[math]::Round($_.WorkingSet64 / 1MB, 2)}}
    
    return $processes
}

# Fonction pour identifier les processus inutiles
function Get-UnnecessaryProcesses {
    $unnecessaryPatterns = @(
        "update", "updater", "helper", "launcher", "tray", "quicktime", 
        "adobe", "java", "flash", "shockwave", "realplayer", "quicktime",
        "itunes", "bonjour", "apple", "google", "chrome", "firefox",
        "skype", "teams", "discord", "steam", "origin", "battle.net",
        "nvidia", "amd", "intel", "dell", "hp", "lenovo", "acer",
        "ccleaner", "malwarebytes", "avast", "avg", "norton", "mcafee",
        "onedrive", "dropbox", "google drive", "icloud"
    )
    
    $unnecessaryProcesses = @()
    $allProcesses = Get-Process
    
    foreach ($process in $allProcesses) {
        foreach ($pattern in $unnecessaryPatterns) {
            if ($process.ProcessName -like "*$pattern*") {
                $unnecessaryProcesses += [PSCustomObject]@{
                    Name = $process.ProcessName
                    Id = $process.Id
                    MemoryMB = [math]::Round($process.WorkingSet64 / 1MB, 2)
                    Description = $pattern
                }
                break
            }
        }
    }
    
    return $unnecessaryProcesses
}

# Affichage des informations mémoire actuelles
$memoryInfo = Get-MemoryInfo
Add-LogEntry "État mémoire actuel :"
Add-LogEntry "  - Mémoire totale : $($memoryInfo.Total) MB"
Add-LogEntry "  - Mémoire utilisée : $($memoryInfo.Used) MB"
Add-LogEntry "  - Mémoire libre : $($memoryInfo.Free) MB"
Add-LogEntry "  - Utilisation : $($memoryInfo.UsagePercent)%"

# Identification des processus gourmands
Add-LogEntry "Analyse des processus gourmands en mémoire..."
$highMemoryProcesses = Get-HighMemoryProcesses -ThresholdMB 50

if ($highMemoryProcesses.Count -gt 0) {
    Add-LogEntry "Processus utilisant plus de 50 MB de mémoire :"
    foreach ($process in $highMemoryProcesses | Select-Object -First 10) {
        Add-LogEntry "  - $($process.Name) (PID: $($process.Id)) : $($process.MemoryMB) MB"
    }
}

# Identification des processus inutiles
Add-LogEntry "Analyse des processus potentiellement inutiles..."
$unnecessaryProcesses = Get-UnnecessaryProcesses

if ($unnecessaryProcesses.Count -gt 0) {
    Add-LogEntry "Processus potentiellement inutiles identifiés :"
    foreach ($process in $unnecessaryProcesses) {
        Add-LogEntry "  - $($process.Name) (PID: $($process.Id)) : $($process.MemoryMB) MB - $($process.Description)"
    }
    
    $totalMemoryUnnecessary = ($unnecessaryProcesses | Measure-Object -Property MemoryMB -Sum).Sum
    Add-LogEntry "Mémoire totale utilisée par les processus inutiles : $([math]::Round($totalMemoryUnnecessary, 2)) MB"
    
    # Demande de confirmation pour la fermeture
    Write-Host ""
    Write-Host "⚠️  ATTENTION : Fermer des processus peut interrompre votre travail !" -ForegroundColor Red
    Write-Host "Cela peut libérer $([math]::Round($totalMemoryUnnecessary, 2)) MB de mémoire." -ForegroundColor Yellow
    Write-Host "ATTENTION : Certains processus peuvent être nécessaires pour certaines applications." -ForegroundColor Red
    Write-Host "Recommandation : Sauvegardez vos travaux avant de continuer." -ForegroundColor Yellow
    $confirm = Read-Host "Continuer ? (O/N)"
    
    if ($confirm -eq "O" -or $confirm -eq "o") {
        Add-LogEntry "Fermeture des processus inutiles..."
        $closedCount = 0
        $freedMemory = 0
        
        foreach ($process in $unnecessaryProcesses) {
            try {
                $processToKill = Get-Process -Id $process.Id -ErrorAction SilentlyContinue
                if ($processToKill) {
                    $memoryBefore = $processToKill.WorkingSet64 / 1MB
                    Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
                    $closedCount++
                    $freedMemory += $process.MemoryMB
                    Add-LogEntry "Processus fermé : $($process.Name) (PID: $($process.Id))"
                }
            }
            catch {
                Add-LogEntry "Erreur lors de la fermeture de $($process.Name) : $($_.Exception.Message)" "ERROR"
            }
        }
        
        Add-LogEntry "Fermeture terminée. $closedCount processus fermés, $([math]::Round($freedMemory, 2)) MB libérés" "SUCCESS"
    }
    else {
        Add-LogEntry "Fermeture des processus annulée par l'utilisateur"
    }
}

# Vidage du cache mémoire
Clear-MemoryCache

# Optimisation de la mémoire système
Add-LogEntry "Optimisation de la mémoire système..."
try {
    # Libération de la mémoire du système
    $code = @"
    [DllImport("psapi.dll")]
    public static extern int EmptyWorkingSet(IntPtr hwProc);
"@
    $type = Add-Type -MemberDefinition $code -Name "MemoryOptimizer" -PassThru
    $type::EmptyWorkingSet((Get-Process -Id $PID).Handle)
    
    Add-LogEntry "Optimisation mémoire système terminée" "SUCCESS"
}
catch {
    Add-LogEntry "Erreur lors de l'optimisation mémoire système : $($_.Exception.Message)" "ERROR"
}

# Vérification de l'état mémoire après optimisation
Start-Sleep -Seconds 2
$memoryInfoAfter = Get-MemoryInfo
Add-LogEntry "État mémoire après optimisation :"
Add-LogEntry "  - Mémoire libre : $($memoryInfoAfter.Free) MB"
Add-LogEntry "  - Utilisation : $($memoryInfoAfter.UsagePercent)%"

$memoryFreed = $memoryInfoAfter.Free - $memoryInfo.Free
if ($memoryFreed -gt 0) {
    Add-LogEntry "Mémoire libérée : $([math]::Round($memoryFreed, 2)) MB" "SUCCESS"
}

# Optimisation du fichier de pagination
Add-LogEntry "Vérification du fichier de pagination..."
try {
    $pageFile = Get-WmiObject -Class Win32_PageFileUsage
    if ($pageFile) {
        $pageFileSize = [math]::Round($pageFile.AllocatedBaseSize / 1MB, 2)
        Add-LogEntry "Taille du fichier de pagination : $pageFileSize MB"
        
        # Recommandation pour la taille du fichier de pagination
        $recommendedSize = [math]::Round($memoryInfo.Total * 1.5, 0)
        Add-LogEntry "Taille recommandée du fichier de pagination : $recommendedSize MB"
        
        if ($pageFileSize -lt $recommendedSize) {
            Add-LogEntry "Recommandation : Augmenter la taille du fichier de pagination pour de meilleures performances"
        }
    }
}
catch {
    Add-LogEntry "Impossible de récupérer les informations du fichier de pagination : $($_.Exception.Message)" "ERROR"
}

Add-LogEntry "=== OPTIMISATION MÉMOIRE ET PROCESSUS TERMINÉE ===" "SUCCESS"
