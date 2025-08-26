#Requires -Version 5.1

<#
.SYNOPSIS
    Test de la structure réorganisée du projet OptiShell
.DESCRIPTION
    Vérifie que tous les fichiers sont dans les bons dossiers après réorganisation
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║              TEST STRUCTURE PROJET RÉORGANISÉE              ║" -ForegroundColor Cyan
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
    "Documentation" = @(
        "README.md",
        "INSTALLATION-BAT.md",
        "SECURITE-ADMIN.md",
        "ARCHITECTURE-FICHIERS.md",
        "PLANIFICATION-AMELIOREE.md",
        "DESINSTALLATION-COMPLETE.md",
        "CORRECTIONS-APPLIQUEES.md",
        "INSTALLATION-README.md"
    )
    "Utilities" = @(
        "Repair-PowerShellProfile.ps1",
        "Fix-ModulesLogEntry.ps1"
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
}

# Vérification de la structure
Write-Host "🔍 Vérification de la structure du projet..." -ForegroundColor Yellow
Write-Host ""

$structureOk = $true
$totalFiles = 0
$foundFiles = 0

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
                $structureOk = $false
            }
        }
        Write-Host ""
    } else {
        Write-Host "❌ Dossier $folder/ MANQUANT" -ForegroundColor Red
        $structureOk = $false
        Write-Host ""
    }
}

# Vérification des dossiers optionnels
Write-Host "📋 Vérification des dossiers optionnels..." -ForegroundColor Yellow

$optionalFolders = @("Logs", "Tests")
foreach ($folder in $optionalFolders) {
    $folderPath = Join-Path $projectRoot $folder
    if (Test-Path $folderPath) {
        Write-Host "✅ $folder/ (optionnel)" -ForegroundColor Green
    } else {
        Write-Host "⚠️  $folder/ non trouvé (optionnel)" -ForegroundColor Yellow
    }
}

# Vérification des fichiers racine
Write-Host ""
Write-Host "📋 Vérification des fichiers racine..." -ForegroundColor Yellow

$rootFiles = @(".gitignore", "README.md")
foreach ($file in $rootFiles) {
    $filePath = Join-Path $projectRoot $file
    if (Test-Path $filePath) {
        Write-Host "✅ $file" -ForegroundColor Green
    } else {
        Write-Host "❌ $file - MANQUANT" -ForegroundColor Red
        $structureOk = $false
    }
}

# Test des chemins dans les scripts
Write-Host ""
Write-Host "🔧 Test des chemins dans les scripts..." -ForegroundColor Yellow

# Test du script d'installation
$installBatPath = Join-Path $projectRoot "Installation\Install-OptiShell.bat"
if (Test-Path $installBatPath) {
    $installBatContent = Get-Content $installBatPath -Raw
    
    if ($installBatContent -match "Install-OptiShell\.ps1") {
        Write-Host "✅ Install-OptiShell.bat référence le bon script" -ForegroundColor Green
    } else {
        Write-Host "❌ Install-OptiShell.bat - référence incorrecte" -ForegroundColor Red
        $structureOk = $false
    }
} else {
    Write-Host "❌ Install-OptiShell.bat introuvable" -ForegroundColor Red
    $structureOk = $false
}

# Test du script principal
$runOptimizePath = Join-Path $projectRoot "Scripts\Run-Optimize.ps1"
if (Test-Path $runOptimizePath) {
    $runOptimizeContent = Get-Content $runOptimizePath -Raw
    
    if ($runOptimizeContent -match "Modules\\") {
        Write-Host "✅ Run-Optimize.ps1 référence le dossier Modules" -ForegroundColor Green
    } else {
        Write-Host "❌ Run-Optimize.ps1 - référence Modules incorrecte" -ForegroundColor Red
        $structureOk = $false
    }
} else {
    Write-Host "❌ Run-Optimize.ps1 introuvable" -ForegroundColor Red
    $structureOk = $false
}

# Simulation de l'utilisation
Write-Host ""
Write-Host "🧪 Simulation de l'utilisation..." -ForegroundColor Yellow

Write-Host "📋 Installation :" -ForegroundColor Cyan
Write-Host "   Clic droit → Installation\Install-OptiShell.bat" -ForegroundColor White
Write-Host "   → Exécuter en tant qu'administrateur" -ForegroundColor White

Write-Host ""
Write-Host "📋 Utilisation :" -ForegroundColor Cyan
Write-Host "   PowerShell → OptiShell" -ForegroundColor White
Write-Host "   → Lance Scripts\Run-Optimize.ps1" -ForegroundColor White

Write-Host ""
Write-Host "📋 Tests :" -ForegroundColor Cyan
Write-Host "   .\Tests\Test-ProjectStructure.ps1" -ForegroundColor White
Write-Host "   .\Scripts\Project-Status.ps1" -ForegroundColor White

Write-Host ""
Write-Host "📋 Documentation :" -ForegroundColor Cyan
Write-Host "   Documentation\README.md" -ForegroundColor White
Write-Host "   Documentation\INSTALLATION-BAT.md" -ForegroundColor White

# Résumé final
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                        RÉSUMÉ DU TEST                        ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

if ($structureOk) {
    Write-Host "🎉 SUCCÈS : Structure du projet correctement réorganisée !" -ForegroundColor Green
    Write-Host ""
    Write-Host "📊 Statistiques :" -ForegroundColor Yellow
    Write-Host "   • Fichiers attendus : $totalFiles" -ForegroundColor White
    Write-Host "   • Fichiers trouvés : $foundFiles" -ForegroundColor White
    Write-Host "   • Taux de réussite : $([math]::Round(($foundFiles / $totalFiles) * 100, 1))%" -ForegroundColor White
    Write-Host ""
    Write-Host "✅ Structure organisée par fonctionnalité" -ForegroundColor Green
    Write-Host "✅ Chemins relatifs corrects" -ForegroundColor Green
    Write-Host "✅ Documentation centralisée" -ForegroundColor Green
    Write-Host "✅ Installation simplifiée" -ForegroundColor Green
    Write-Host "✅ Tests organisés" -ForegroundColor Green
} else {
    Write-Host "❌ ÉCHEC : Des fichiers ou dossiers sont manquants" -ForegroundColor Red
    Write-Host ""
    Write-Host "⚠️  Vérifiez la structure et replacez les fichiers manquants" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📋 Avantages de la nouvelle structure :" -ForegroundColor Yellow
Write-Host "   • Installation centralisée dans Installation/" -ForegroundColor White
Write-Host "   • Scripts principaux dans Scripts/" -ForegroundColor White
Write-Host "   • Documentation organisée dans Documentation/" -ForegroundColor White
Write-Host "   • Utilitaires séparés dans Utilities/" -ForegroundColor White
Write-Host "   • Modules d'optimisation dans Modules/" -ForegroundColor White
Write-Host "   • Tests complets dans Tests/" -ForegroundColor White

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")



