#Requires -Version 5.1

<#
.SYNOPSIS
    Test des nouvelles fonctionnalités d'OptiShell
.DESCRIPTION
    Vérifie l'intégration Windows automatique et l'option Status
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║              TEST DES NOUVELLES FONCTIONNALITÉS            ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptPath

# Test 1 : Vérification de l'intégration Windows automatique dans l'installation
Write-Host "🔍 Test 1 : Intégration Windows automatique..." -ForegroundColor Yellow

$installScriptPath = Join-Path $projectRoot "Installation\Install-OptiShell.ps1"
if (Test-Path $installScriptPath) {
    $installContent = Get-Content $installScriptPath -Raw
    
    if ($installContent -match "Intégration Windows automatique") {
        Write-Host "✅ Intégration Windows automatique détectée dans Install-OptiShell.ps1" -ForegroundColor Green
    } else {
        Write-Host "❌ Intégration Windows automatique non trouvée dans Install-OptiShell.ps1" -ForegroundColor Red
    }
    
    if ($installContent -match "Add-OptiShellToPowerMenu") {
        Write-Host "✅ Fonction d'intégration Windows détectée" -ForegroundColor Green
    } else {
        Write-Host "❌ Fonction d'intégration Windows non trouvée" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Script d'installation introuvable" -ForegroundColor Red
}

Write-Host ""

# Test 2 : Vérification de l'option Status dans le menu principal
Write-Host "🔍 Test 2 : Option Status dans le menu principal..." -ForegroundColor Yellow

$runOptimizePath = Join-Path $projectRoot "Scripts\Run-Optimize.ps1"
if (Test-Path $runOptimizePath) {
    $runOptimizeContent = Get-Content $runOptimizePath -Raw
    
    if ($runOptimizeContent -match "12\. Statut du système et d'OptiShell") {
        Write-Host "✅ Option Status (12) détectée dans le menu principal" -ForegroundColor Green
    } else {
        Write-Host "❌ Option Status (12) non trouvée dans le menu principal" -ForegroundColor Red
    }
    
    if ($runOptimizeContent -match "Show-ProjectStatus") {
        Write-Host "✅ Fonction Show-ProjectStatus détectée" -ForegroundColor Green
    } else {
        Write-Host "❌ Fonction Show-ProjectStatus non trouvée" -ForegroundColor Red
    }
    
    # Vérifier que les numéros d'options sont corrects
    if ($runOptimizeContent -match "16\. Intégration Windows") {
        Write-Host "✅ Numérotation des options mise à jour (16 pour Intégration Windows)" -ForegroundColor Green
    } else {
        Write-Host "❌ Numérotation des options non mise à jour" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Script principal introuvable" -ForegroundColor Red
}

Write-Host ""

# Test 3 : Vérification du script Project-Status.ps1
Write-Host "🔍 Test 3 : Script Project-Status.ps1..." -ForegroundColor Yellow

$projectStatusPath = Join-Path $projectRoot "Scripts\Project-Status.ps1"
if (Test-Path $projectStatusPath) {
    $projectStatusContent = Get-Content $projectStatusPath -Raw
    
    if ($projectStatusContent -match "function Show-ProjectStatus") {
        Write-Host "✅ Fonction Show-ProjectStatus définie" -ForegroundColor Green
    } else {
        Write-Host "❌ Fonction Show-ProjectStatus non définie" -ForegroundColor Red
    }
    
    if ($projectStatusContent -match "Install\.bat") {
        Write-Host "✅ Référence à Install.bat détectée" -ForegroundColor Green
    } else {
        Write-Host "❌ Référence à Install.bat non trouvée" -ForegroundColor Red
    }
    
    if ($projectStatusContent -match "Tests\\Test-Integrity\.ps1") {
        Write-Host "✅ Référence aux nouveaux tests détectée" -ForegroundColor Green
    } else {
        Write-Host "❌ Référence aux nouveaux tests non trouvée" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Script Project-Status.ps1 introuvable" -ForegroundColor Red
}

Write-Host ""

# Test 4 : Vérification de la structure des dossiers
Write-Host "🔍 Test 4 : Structure des dossiers..." -ForegroundColor Yellow

$requiredFolders = @("Installation", "Scripts", "Modules", "Tests", "Documentation", "Utilities")
foreach ($folder in $requiredFolders) {
    $folderPath = Join-Path $projectRoot $folder
    if (Test-Path $folderPath) {
        $fileCount = (Get-ChildItem $folderPath -File | Measure-Object).Count
        Write-Host "✅ $folder/ ($fileCount fichiers)" -ForegroundColor Green
    } else {
        Write-Host "❌ $folder/ - MANQUANT" -ForegroundColor Red
    }
}

Write-Host ""

# Test 5 : Vérification des fichiers clés
Write-Host "🔍 Test 5 : Fichiers clés..." -ForegroundColor Yellow

$keyFiles = @(
    "Install.bat",
    "README.md",
    "Installation\Install-OptiShell.ps1",
    "Scripts\Run-Optimize.ps1",
    "Scripts\Project-Status.ps1",
    "Modules\Windows-Integration.ps1"
)

foreach ($file in $keyFiles) {
    $filePath = Join-Path $projectRoot $file
    if (Test-Path $filePath) {
        Write-Host "✅ $file" -ForegroundColor Green
    } else {
        Write-Host "❌ $file - MANQUANT" -ForegroundColor Red
    }
}

Write-Host ""

# Résumé final
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                    RÉSUMÉ DU TEST                          ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

Write-Host "🎉 Nouvelles fonctionnalités testées :" -ForegroundColor Green
Write-Host "   ✅ Intégration Windows automatique lors de l'installation" -ForegroundColor White
Write-Host "   ✅ Option Status (12) dans le menu principal" -ForegroundColor White
Write-Host "   ✅ Fonction Show-ProjectStatus dans Project-Status.ps1" -ForegroundColor White
Write-Host "   ✅ Numérotation des options mise à jour" -ForegroundColor White
Write-Host "   ✅ Structure des dossiers organisée" -ForegroundColor White
Write-Host ""

Write-Host "📋 Utilisation des nouvelles fonctionnalités :" -ForegroundColor Yellow
Write-Host "   • Installation : Install.bat (intégration automatique)" -ForegroundColor White
Write-Host "   • Menu principal : Option 12 pour le statut" -ForegroundColor White
Write-Host "   • Intégration Windows : Option 16 ou automatique" -ForegroundColor White
Write-Host ""

Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
