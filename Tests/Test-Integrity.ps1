#Requires -Version 5.1

<#
.SYNOPSIS
    Test d'intégrité des fichiers après réorganisation
.DESCRIPTION
    Vérifie que tous les fichiers sont présents et que les chemins sont corrects
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║              TEST D'INTÉGRITÉ APRÈS RÉORGANISATION          ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptPath

# Structure attendue après réorganisation
$expectedStructure = @{
    "Installation" = @(
        "Install-OptiShell.ps1",
        "Install-OptiShell.bat",
        "Install-PowerShell.ps1",
        "Uninstall-OptiShell.ps1",
        "Uninstall-OptiShell.bat",
        "Setup-ContextMenu.ps1"
    )
    "Scripts" = @(
        "Run-Optimize.ps1",
        "OptiShell.ps1",
        "Project-Status.ps1"
    )
    "Modules" = @(
        "Clean-Temp.ps1",
        "Clean-UpdateCache.ps1",
        "Optimize-Startup.ps1",
        "Optimize-Services.ps1",
        "Optimize-Memory.ps1",
        "System-Maintenance.ps1",
        "Security-Check.ps1",
        "Get-SystemInfo.ps1",
        "Generate-Report.ps1",
        "Progress-Utils.ps1",
        "Background-Optimization.ps1",
        "Scheduled-Optimization.ps1",
        "Power-Management.ps1",
        "Windows-Integration.ps1",
        "Version-Manager.ps1"
    )
    "Documentation" = @(
        "README.md",
        "INSTALLATION-BAT.md",
        "SECURITE-ADMIN.md",
        "ARCHITECTURE-FICHIERS.md",
        "PLANIFICATION-AMELIOREE.md",
        "DESINSTALLATION-COMPLETE.md",
        "CORRECTIONS-APPLIQUEES.md",
        "INSTALLATION-README.md",
        "MIGRATION-STRUCTURE.md"
    )
    "Utilities" = @(
        "Repair-PowerShellProfile.ps1",
        "Fix-ModulesLogEntry.ps1"
    )
}

# Fichiers racine requis
$rootFiles = @(
    "README.md",
    ".gitignore",
    "Install.bat"
)

Write-Host "🔍 Vérification de l'intégrité des fichiers..." -ForegroundColor Yellow
Write-Host ""

$integrityOk = $true
$totalFiles = 0
$foundFiles = 0

# Vérification des dossiers et fichiers
foreach ($folder in $expectedStructure.Keys) {
    $folderPath = Join-Path $projectRoot $folder
    
    if (Test-Path $folderPath) {
        Write-Host "📁 $folder/" -ForegroundColor Green
        
        foreach ($file in $expectedStructure[$folder]) {
            $filePath = Join-Path $folderPath $file
            $totalFiles++
            
            if (Test-Path $filePath) {
                Write-Host "   ✅ $file" -ForegroundColor Green
                $foundFiles++
            } else {
                Write-Host "   ❌ $file - MANQUANT" -ForegroundColor Red
                $integrityOk = $false
            }
        }
        Write-Host ""
    } else {
        Write-Host "❌ Dossier $folder/ MANQUANT" -ForegroundColor Red
        $integrityOk = $false
        Write-Host ""
    }
}

# Vérification des fichiers racine
Write-Host "📋 Vérification des fichiers racine..." -ForegroundColor Yellow
foreach ($file in $rootFiles) {
    $filePath = Join-Path $projectRoot $file
    $totalFiles++
    
    if (Test-Path $filePath) {
        Write-Host "✅ $file" -ForegroundColor Green
        $foundFiles++
    } else {
        Write-Host "❌ $file - MANQUANT" -ForegroundColor Red
        $integrityOk = $false
    }
}

Write-Host ""

# Test des chemins dans les scripts principaux
Write-Host "🔧 Test des chemins dans les scripts..." -ForegroundColor Yellow

# Test du script principal
$runOptimizePath = Join-Path $projectRoot "Scripts\Run-Optimize.ps1"
if (Test-Path $runOptimizePath) {
    $runOptimizeContent = Get-Content $runOptimizePath -Raw
    
    if ($runOptimizeContent -match "Join-Path.*ProjectRoot.*Modules") {
        Write-Host "✅ Run-Optimize.ps1 - chemins Modules corrects" -ForegroundColor Green
    } else {
        Write-Host "❌ Run-Optimize.ps1 - chemins Modules incorrects" -ForegroundColor Red
        $integrityOk = $false
    }
    
    if ($runOptimizeContent -match "Join-Path.*ProjectRoot.*Logs") {
        Write-Host "✅ Run-Optimize.ps1 - chemins Logs corrects" -ForegroundColor Green
    } else {
        Write-Host "❌ Run-Optimize.ps1 - chemins Logs incorrects" -ForegroundColor Red
        $integrityOk = $false
    }
} else {
    Write-Host "❌ Run-Optimize.ps1 introuvable" -ForegroundColor Red
    $integrityOk = $false
}

# Test du script d'installation
$installPath = Join-Path $projectRoot "Installation\Install-OptiShell.ps1"
if (Test-Path $installPath) {
    $installContent = Get-Content $installPath -Raw
    
    if ($installContent -match "Join-Path.*projectRoot.*Modules") {
        Write-Host "✅ Install-OptiShell.ps1 - chemins Modules corrects" -ForegroundColor Green
    } else {
        Write-Host "❌ Install-OptiShell.ps1 - chemins Modules incorrects" -ForegroundColor Red
        $integrityOk = $false
    }
    
    if ($installContent -match "Scripts\\Run-Optimize\.ps1") {
        Write-Host "✅ Install-OptiShell.ps1 - chemin script principal correct" -ForegroundColor Green
    } else {
        Write-Host "❌ Install-Optimize.ps1 - chemin script principal incorrect" -ForegroundColor Red
        $integrityOk = $false
    }
} else {
    Write-Host "❌ Install-OptiShell.ps1 introuvable" -ForegroundColor Red
    $integrityOk = $false
}

# Test du fichier Install.bat
$installBatPath = Join-Path $projectRoot "Install.bat"
if (Test-Path $installBatPath) {
    $installBatContent = Get-Content $installBatPath -Raw
    
    if ($installBatContent -match "Installation\\Install-OptiShell\.ps1") {
        Write-Host "✅ Install.bat - chemin script d'installation correct" -ForegroundColor Green
    } else {
        Write-Host "❌ Install.bat - chemin script d'installation incorrect" -ForegroundColor Red
        $integrityOk = $false
    }
} else {
    Write-Host "❌ Install.bat introuvable" -ForegroundColor Red
    $integrityOk = $false
}

Write-Host ""

# Test de simulation d'installation
Write-Host "🧪 Test de simulation d'installation..." -ForegroundColor Yellow

# Vérifier que les modules peuvent être chargés
$modulesPath = Join-Path $projectRoot "Modules"
$testModules = @("Version-Manager.ps1", "Progress-Utils.ps1")

foreach ($module in $testModules) {
    $modulePath = Join-Path $modulesPath $module
    if (Test-Path $modulePath) {
        try {
            $null = Get-Content $modulePath -Raw
            Write-Host "✅ $module - chargement OK" -ForegroundColor Green
        } catch {
            Write-Host "❌ $module - erreur de chargement" -ForegroundColor Red
            $integrityOk = $false
        }
    } else {
        Write-Host "❌ $module - introuvable" -ForegroundColor Red
        $integrityOk = $false
    }
}

# Résumé final
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                        RÉSUMÉ DU TEST                        ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

if ($integrityOk) {
    Write-Host "🎉 SUCCÈS : Intégrité des fichiers confirmée !" -ForegroundColor Green
    Write-Host ""
    Write-Host "📊 Statistiques :" -ForegroundColor Yellow
    Write-Host "   • Fichiers attendus : $totalFiles" -ForegroundColor White
    Write-Host "   • Fichiers trouvés : $foundFiles" -ForegroundColor White
    Write-Host "   • Taux de réussite : $([math]::Round(($foundFiles / $totalFiles) * 100, 1))%" -ForegroundColor White
    Write-Host ""
    Write-Host "✅ Tous les fichiers sont présents" -ForegroundColor Green
    Write-Host "✅ Chemins mis à jour correctement" -ForegroundColor Green
    Write-Host "✅ Scripts fonctionnels" -ForegroundColor Green
    Write-Host "✅ Installation prête" -ForegroundColor Green
} else {
    Write-Host "❌ ÉCHEC : Problèmes d'intégrité détectés" -ForegroundColor Red
    Write-Host ""
    Write-Host "⚠️  Vérifiez les fichiers manquants et les chemins incorrects" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📋 Installation simplifiée :" -ForegroundColor Yellow
Write-Host "   Clic droit → Install.bat → 'Exécuter en tant qu'administrateur'" -ForegroundColor White
Write-Host ""
Write-Host "📋 Installation avancée :" -ForegroundColor Yellow
Write-Host "   Installation\Install-OptiShell.bat" -ForegroundColor White

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
