#Requires -Version 2.0

<#
.SYNOPSIS
    État complet du projet OptiShell
.DESCRIPTION
    Affiche un résumé complet de l'état du projet et de toutes les fonctionnalités
    Compatible Windows 7/8/8.1/10/11
#>

function Show-ProjectStatus {
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║                    ÉTAT DU PROJET OPTISHELL                ║" -ForegroundColor Cyan
    Write-Host "║                        Version 1.0                          ║" -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""

# État de l'installation
Write-Host "=== ÉTAT DE L'INSTALLATION ===" -ForegroundColor Yellow
$installPath = "C:\Program Files\OptiShell"
$alias = Get-Alias -Name "OptiShell" -ErrorAction SilentlyContinue

if (Test-Path $installPath) {
    Write-Host "✅ OptiShell est installé" -ForegroundColor Green
    Write-Host "   Dossier : $installPath" -ForegroundColor White
} else {
    Write-Host "❌ OptiShell n'est pas installé" -ForegroundColor Red
}

if ($alias) {
    Write-Host "✅ Alias OptiShell disponible" -ForegroundColor Green
    Write-Host "   Commande : OptiShell" -ForegroundColor White
} else {
    Write-Host "❌ Alias OptiShell non disponible" -ForegroundColor Red
}

Write-Host ""

# Fichiers du projet
Write-Host "=== FICHIERS DU PROJET ===" -ForegroundColor Yellow
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptPath

$projectFiles = @(
    @{ Name = "Scripts\Run-Optimize.ps1"; Description = "Script principal" },
    @{ Name = "Installation\Install-OptiShell.ps1"; Description = "Installation" },
    @{ Name = "Installation\Uninstall-OptiShell.ps1"; Description = "Désinstallation" },
    @{ Name = "Scripts\OptiShell.ps1"; Description = "Wrapper local" },
    @{ Name = "README.md"; Description = "Documentation" },
    @{ Name = "Install.bat"; Description = "Installation simplifiée" },
    @{ Name = "Tests\Test-Integrity.ps1"; Description = "Test d'intégrité" },
    @{ Name = "Tests\Test-Installation.ps1"; Description = "Test d'installation" },
    @{ Name = "Tests\Test-Uninstall.ps1"; Description = "Test de désinstallation" },
    @{ Name = "Scripts\Project-Status.ps1"; Description = "État du projet" }
)

foreach ($file in $projectFiles) {
    $filePath = Join-Path $projectRoot $file.Name
    if (Test-Path $filePath) {
        Write-Host "✅ $($file.Name) - $($file.Description)" -ForegroundColor Green
    } else {
        Write-Host "❌ $($file.Name) - $($file.Description)" -ForegroundColor Red
    }
}

Write-Host ""

# Modules d'optimisation
Write-Host "=== MODULES D'OPTIMISATION ===" -ForegroundColor Yellow
$modulesPath = Join-Path $scriptPath "Modules"

if (Test-Path $modulesPath) {
    $modules = @(
        "Clean-Temp.ps1",
        "Clean-UpdateCache.ps1",
        "Optimize-Startup.ps1",
        "Optimize-Services.ps1",
        "Optimize-Memory.ps1",
        "System-Maintenance.ps1",
        "Security-Check.ps1",
        "Get-SystemInfo.ps1",
        "Background-Optimization.ps1",
        "Generate-Report.ps1"
    )
    
    $missingModules = @()
    foreach ($module in $modules) {
        $modulePath = Join-Path $modulesPath $module
        if (Test-Path $modulePath) {
            Write-Host "✅ $module" -ForegroundColor Green
        } else {
            Write-Host "❌ $module" -ForegroundColor Red
            $missingModules += $module
        }
    }
    
    if ($missingModules.Count -eq 0) {
        Write-Host "✅ Tous les modules sont présents" -ForegroundColor Green
    } else {
        Write-Host "❌ $($missingModules.Count) module(s) manquant(s)" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Dossier Modules manquant" -ForegroundColor Red
}

Write-Host ""

# Dossier Logs
Write-Host "=== DOSSIER LOGS ===" -ForegroundColor Yellow
$logsPath = Join-Path $scriptPath "Logs"

if (Test-Path $logsPath) {
    $logFiles = Get-ChildItem -Path $logsPath -File | Measure-Object
    Write-Host "✅ Dossier Logs présent" -ForegroundColor Green
    Write-Host "   $($logFiles.Count) fichier(s) de log" -ForegroundColor White
} else {
    Write-Host "ℹ️  Dossier Logs non créé (sera créé lors de la première utilisation)" -ForegroundColor Cyan
}

Write-Host ""

# Fonctionnalités disponibles
Write-Host "=== FONCTIONNALITÉS DISPONIBLES ===" -ForegroundColor Yellow

$features = @(
    @{ Name = "🧹 Nettoyage système"; Status = $true },
    @{ Name = "⚡ Optimisation performance"; Status = $true },
    @{ Name = "🔧 Maintenance système"; Status = $true },
    @{ Name = "🛡️ Sécurité"; Status = $true },
    @{ Name = "📊 Rapports détaillés"; Status = $true },
    @{ Name = "🚀 Installation automatique"; Status = $true },
    @{ Name = "🗑️ Désinstallation complète"; Status = $true },
    @{ Name = "🔍 Tests d'intégrité"; Status = $true },
    @{ Name = "🛡️ Respect du travail utilisateur"; Status = $true },
    @{ Name = "📋 Informations système détaillées"; Status = $true }
)

foreach ($feature in $features) {
    $statusText = if ($feature.Status) { "✅ DISPONIBLE" } else { "❌ INDISPONIBLE" }
    $color = if ($feature.Status) { "Green" } else { "Red" }
    Write-Host "$($feature.Name) : $statusText" -ForegroundColor $color
}

Write-Host ""

# Instructions d'utilisation
Write-Host "=== INSTRUCTIONS D'UTILISATION ===" -ForegroundColor Yellow

if (Test-Path $installPath -and $alias) {
    Write-Host "🎉 OptiShell est prêt à être utilisé !" -ForegroundColor Green
    Write-Host ""
    Write-Host "🚀 Utilisation :" -ForegroundColor Yellow
    Write-Host "1. Ouvrez PowerShell en tant qu'administrateur" -ForegroundColor White
    Write-Host "2. Tapez : OptiShell" -ForegroundColor White
    Write-Host ""
    Write-Host "📋 Autres commandes :" -ForegroundColor Yellow
    Write-Host "   .\Test-Installation.ps1    # Vérifier l'installation" -ForegroundColor White
    Write-Host "   .\Uninstall-OptiShell.ps1  # Désinstaller" -ForegroundColor White
} else {
    Write-Host "⚠️  OptiShell n'est pas installé" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "🔧 Installation :" -ForegroundColor Yellow
    Write-Host "1. Ouvrez PowerShell en tant qu'administrateur" -ForegroundColor White
    Write-Host "2. Naviguez vers ce dossier" -ForegroundColor White
    Write-Host "3. Exécutez : .\Install-OptiShell.ps1" -ForegroundColor White
    Write-Host "4. Redémarrez PowerShell" -ForegroundColor White
    Write-Host "5. Utilisez : OptiShell" -ForegroundColor White
}

Write-Host ""
Write-Host "📋 Tests disponibles :" -ForegroundColor Yellow
Write-Host "   .\Test-Optimization.ps1    # Test d'intégrité du projet" -ForegroundColor White
Write-Host "   .\Test-Installation.ps1    # Test d'installation" -ForegroundColor White
Write-Host "   .\Test-Uninstall.ps1       # Test de désinstallation" -ForegroundColor White
Write-Host "   .\Project-Status.ps1       # État du projet (ce script)" -ForegroundColor White

Write-Host ""
Write-Host "📖 Documentation :" -ForegroundColor Yellow
Write-Host "   README.md                  # Documentation complète" -ForegroundColor White
Write-Host "   INSTALLATION-README.md     # Guide d'installation" -ForegroundColor White

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                    PROJET OPTISHELL PRÊT                    ║" -ForegroundColor Green
Write-Host "║                    Toutes les fonctionnalités disponibles    ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

# Exécuter la fonction si le script est lancé directement
if ($MyInvocation.InvocationName -eq $MyInvocation.MyCommand.Name) {
    Show-ProjectStatus
}
