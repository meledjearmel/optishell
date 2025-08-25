<#
.SYNOPSIS
    Module de génération de rapport
.DESCRIPTION
    Génère un rapport complet des optimisations effectuées
#>

Add-LogEntry "=== DÉBUT GÉNÉRATION RAPPORT ==="

# Fonction pour obtenir les informations système
function Get-SystemInfo {
    try {
        $computerSystem = Get-WmiObject -Class Win32_ComputerSystem
        $operatingSystem = Get-WmiObject -Class Win32_OperatingSystem
        $processor = Get-WmiObject -Class Win32_Processor
        $memory = Get-WmiObject -Class Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum
        
        return [PSCustomObject]@{
            ComputerName = $computerSystem.Name
            Manufacturer = $computerSystem.Manufacturer
            Model = $computerSystem.Model
            OSName = $operatingSystem.Caption
            OSVersion = $operatingSystem.Version
            Processor = $processor.Name
            TotalMemory = [math]::Round($memory.Sum / 1GB, 2)
            LastBootTime = $operatingSystem.LastBootUpTime
        }
    }
    catch {
        return $null
    }
}

# Fonction pour obtenir les statistiques d'optimisation
function Get-OptimizationStats {
    $stats = [PSCustomObject]@{
        StartTime = $Global:StartTime
        EndTime = Get-Date
        Duration = (Get-Date) - $Global:StartTime
        TotalLogEntries = $Global:OptimizationLog.Count
        SuccessCount = ($Global:OptimizationLog | Where-Object { $_ -like "*SUCCESS*" }).Count
        ErrorCount = ($Global:OptimizationLog | Where-Object { $_ -like "*ERROR*" }).Count
        InfoCount = ($Global:OptimizationLog | Where-Object { $_ -like "*INFO*" }).Count
    }
    
    return $stats
}

# Fonction pour générer le rapport HTML
function Generate-HTMLReport {
    param(
        [object]$SystemInfo,
        [object]$OptimizationStats,
        [array]$LogEntries
    )
    
    $htmlReport = @"
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rapport d'Optimisation Windows</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 20px;
            background-color: #f5f5f5;
            color: #333;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background-color: white;
            border-radius: 10px;
            box-shadow: 0 0 20px rgba(0,0,0,0.1);
            overflow: hidden;
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }
        .header h1 {
            margin: 0;
            font-size: 2.5em;
            font-weight: 300;
        }
        .header p {
            margin: 10px 0 0 0;
            opacity: 0.9;
        }
        .content {
            padding: 30px;
        }
        .section {
            margin-bottom: 30px;
            padding: 20px;
            border-radius: 8px;
            background-color: #f8f9fa;
            border-left: 4px solid #667eea;
        }
        .section h2 {
            margin-top: 0;
            color: #667eea;
            border-bottom: 2px solid #e9ecef;
            padding-bottom: 10px;
        }
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 20px;
        }
        .info-card {
            background: white;
            padding: 15px;
            border-radius: 6px;
            border: 1px solid #e9ecef;
        }
        .info-card h3 {
            margin-top: 0;
            color: #495057;
            font-size: 1.1em;
        }
        .log-entries {
            max-height: 400px;
            overflow-y: auto;
            background: white;
            border: 1px solid #e9ecef;
            border-radius: 6px;
            padding: 15px;
        }
        .log-entry {
            padding: 5px 0;
            border-bottom: 1px solid #f1f3f4;
            font-family: 'Consolas', 'Monaco', monospace;
            font-size: 0.9em;
        }
        .log-entry:last-child {
            border-bottom: none;
        }
        .success { color: #28a745; }
        .error { color: #dc3545; }
        .info { color: #007bff; }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 6px;
            text-align: center;
            border: 1px solid #e9ecef;
        }
        .stat-number {
            font-size: 2em;
            font-weight: bold;
            color: #667eea;
        }
        .stat-label {
            color: #6c757d;
            margin-top: 5px;
        }
        .recommendations {
            background: #e7f3ff;
            border-left-color: #007bff;
        }
        .recommendations ul {
            margin: 10px 0;
            padding-left: 20px;
        }
        .recommendations li {
            margin: 5px 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🔧 Rapport d'Optimisation Windows</h1>
            <p>Généré le $(Get-Date -Format 'dd/MM/yyyy à HH:mm:ss')</p>
        </div>
        
        <div class="content">
            <div class="section">
                <h2>📊 Informations Système</h2>
                <div class="info-grid">
                    <div class="info-card">
                        <h3>Ordinateur</h3>
                        <p><strong>Nom :</strong> $($SystemInfo.ComputerName)</p>
                        <p><strong>Fabricant :</strong> $($SystemInfo.Manufacturer)</p>
                        <p><strong>Modèle :</strong> $($SystemInfo.Model)</p>
                    </div>
                    <div class="info-card">
                        <h3>Système d'Exploitation</h3>
                        <p><strong>OS :</strong> $($SystemInfo.OSName)</p>
                        <p><strong>Version :</strong> $($SystemInfo.OSVersion)</p>
                        <p><strong>Dernier démarrage :</strong> $($SystemInfo.LastBootTime)</p>
                    </div>
                    <div class="info-card">
                        <h3>Matériel</h3>
                        <p><strong>Processeur :</strong> $($SystemInfo.Processor)</p>
                        <p><strong>Mémoire :</strong> $($SystemInfo.TotalMemory) GB</p>
                    </div>
                </div>
            </div>
            
            <div class="section">
                <h2>📈 Statistiques d'Optimisation</h2>
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-number">$($OptimizationStats.Duration.ToString('mm\:ss'))</div>
                        <div class="stat-label">Durée totale</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-number">$($OptimizationStats.TotalLogEntries)</div>
                        <div class="stat-label">Actions effectuées</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-number">$($OptimizationStats.SuccessCount)</div>
                        <div class="stat-label">Succès</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-number">$($OptimizationStats.ErrorCount)</div>
                        <div class="stat-label">Erreurs</div>
                    </div>
                </div>
            </div>
            
            <div class="section">
                <h2>📝 Journal des Actions</h2>
                <div class="log-entries">
"@

    foreach ($entry in $LogEntries) {
        $cssClass = ""
        if ($entry -like "*SUCCESS*") { $cssClass = "success" }
        elseif ($entry -like "*ERROR*") { $cssClass = "error" }
        elseif ($entry -like "*INFO*") { $cssClass = "info" }
        
        $htmlReport += "<div class='log-entry $cssClass'>$entry</div>`n"
    }

    $htmlReport += @"
                </div>
            </div>
            
            <div class="section recommendations">
                <h2>💡 Recommandations</h2>
                <ul>
                    <li>Effectuez un redémarrage si des réparations système ont été effectuées</li>
                    <li>Installez les mises à jour Windows disponibles</li>
                    <li>Surveillez régulièrement l'espace disque libre</li>
                    <li>Effectuez des scans antivirus réguliers</li>
                    <li>Maintenez Windows Defender à jour</li>
                    <li>Effectuez cette optimisation régulièrement (mensuellement recommandé)</li>
                </ul>
            </div>
        </div>
    </div>
</body>
</html>
"@

    return $htmlReport
}

# Génération du rapport
Add-LogEntry "Génération du rapport d'optimisation..."

# Récupération des informations système
$systemInfo = Get-SystemInfo
if ($systemInfo) {
    Add-LogEntry "Informations système récupérées"
}

# Récupération des statistiques d'optimisation
$optimizationStats = Get-OptimizationStats
Add-LogEntry "Statistiques d'optimisation calculées"

# Sauvegarde du log dans un fichier texte
try {
    $Global:OptimizationLog | Out-File -FilePath $Global:LogFile -Encoding UTF8
    Add-LogEntry "Log sauvegardé dans : $Global:LogFile"
}
catch {
    Add-LogEntry "Erreur lors de la sauvegarde du log : $($_.Exception.Message)" "ERROR"
}

# Génération du rapport HTML
try {
    $htmlReport = Generate-HTMLReport -SystemInfo $systemInfo -OptimizationStats $optimizationStats -LogEntries $Global:OptimizationLog
    $htmlReportPath = Join-Path $LogsPath "optimize-report-$(Get-Date -Format 'yyyyMMdd-HHmmss').html"
    $htmlReport | Out-File -FilePath $htmlReportPath -Encoding UTF8
    Add-LogEntry "Rapport HTML généré : $htmlReportPath" "SUCCESS"
}
catch {
    Add-LogEntry "Erreur lors de la génération du rapport HTML : $($_.Exception.Message)" "ERROR"
}

# Affichage du résumé final
Add-LogEntry "=== RÉSUMÉ DE L'OPTIMISATION ==="
Add-LogEntry "Durée totale : $($optimizationStats.Duration.ToString('mm\:ss'))"
Add-LogEntry "Actions effectuées : $($optimizationStats.TotalLogEntries)"
Add-LogEntry "Succès : $($optimizationStats.SuccessCount)"
Add-LogEntry "Erreurs : $($optimizationStats.ErrorCount)"

# Recommandations finales
Add-LogEntry "=== RECOMMANDATIONS FINALES ==="
Add-LogEntry "1. Effectuez un redémarrage si des réparations système ont été effectuées"
Add-LogEntry "2. Installez les mises à jour Windows disponibles"
Add-LogEntry "3. Surveillez régulièrement l'espace disque libre"
Add-LogEntry "4. Effectuez des scans antivirus réguliers"
Add-LogEntry "5. Maintenez Windows Defender à jour"
Add-LogEntry "6. Effectuez cette optimisation régulièrement (mensuellement recommandé)"

# Ouverture automatique du rapport HTML
try {
    if (Test-Path $htmlReportPath) {
        Start-Process $htmlReportPath
        Add-LogEntry "Rapport HTML ouvert automatiquement" "SUCCESS"
    }
}
catch {
    Add-LogEntry "Impossible d'ouvrir automatiquement le rapport HTML" "ERROR"
}

Add-LogEntry "=== GÉNÉRATION RAPPORT TERMINÉE ===" "SUCCESS"
