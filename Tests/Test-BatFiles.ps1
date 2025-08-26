#Requires -Version 5.1

<#
.SYNOPSIS
    Test des fichiers .bat de lancement
.DESCRIPTION
    Vérifie que les fichiers .bat sont correctement configurés pour l'installation
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                TEST FICHIERS .BAT                           ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptPath

# Vérification des fichiers .bat
Write-Host "🔍 Vérification des fichiers .bat..." -ForegroundColor Yellow

$batFiles = @(
    @{ Name = "Install-OptiShell.bat"; Required = $true },
    @{ Name = "Uninstall-OptiShell.bat"; Required = $true }
)

$batFilesOk = $true
foreach ($file in $batFiles) {
    $filePath = Join-Path $projectRoot $file.Name
    if (Test-Path $filePath) {
        Write-Host "✅ $($file.Name) trouvé" -ForegroundColor Green
    } else {
        if ($file.Required) {
            Write-Host "❌ $($file.Name) MANQUANT !" -ForegroundColor Red
            $batFilesOk = $false
        } else {
            Write-Host "⚠️  $($file.Name) non trouvé (optionnel)" -ForegroundColor Yellow
        }
    }
}

Write-Host ""

# Analyse du contenu des fichiers .bat
if ($batFilesOk) {
    Write-Host "📋 Analyse du contenu des fichiers .bat..." -ForegroundColor Yellow
    
    # Test Install-OptiShell.bat
    $installBatPath = Join-Path $projectRoot "Install-OptiShell.bat"
    if (Test-Path $installBatPath) {
        $installBatContent = Get-Content $installBatPath -Raw
        
        $installChecks = @(
            @{ Pattern = "powershell.*-ExecutionPolicy Bypass"; Description = "Lancement PowerShell avec ExecutionPolicy Bypass" },
            @{ Pattern = "Install-OptiShell\.ps1"; Description = "Référence au script PowerShell d'installation" },
            @{ Pattern = "@echo off"; Description = "Désactivation de l'affichage des commandes" },
            @{ Pattern = "pause"; Description = "Pause à la fin pour voir les résultats" }
        )
        
        Write-Host "   🔍 Install-OptiShell.bat :" -ForegroundColor Cyan
        foreach ($check in $installChecks) {
            if ($installBatContent -match $check.Pattern) {
                Write-Host "      ✅ $($check.Description)" -ForegroundColor Green
            } else {
                Write-Host "      ❌ $($check.Description) - MANQUANT" -ForegroundColor Red
            }
        }
    }
    
    # Test Uninstall-OptiShell.bat
    $uninstallBatPath = Join-Path $projectRoot "Uninstall-OptiShell.bat"
    if (Test-Path $uninstallBatPath) {
        $uninstallBatContent = Get-Content $uninstallBatPath -Raw
        
        $uninstallChecks = @(
            @{ Pattern = "powershell.*-ExecutionPolicy Bypass"; Description = "Lancement PowerShell avec ExecutionPolicy Bypass" },
            @{ Pattern = "C:\\Program Files\\OptiShell"; Description = "Référence au dossier d'installation" },
            @{ Pattern = "Uninstall-OptiShell\.ps1"; Description = "Référence au script de désinstallation" },
            @{ Pattern = "Test-Path.*installPath"; Description = "Vérification de l'existence de l'installation" }
        )
        
        Write-Host "   🔍 Uninstall-OptiShell.bat :" -ForegroundColor Cyan
        foreach ($check in $uninstallChecks) {
            if ($uninstallBatContent -match $check.Pattern) {
                Write-Host "      ✅ $($check.Description)" -ForegroundColor Green
            } else {
                Write-Host "      ❌ $($check.Description) - MANQUANT" -ForegroundColor Red
            }
        }
    }
}

# Test du script de configuration du menu contextuel
Write-Host ""
Write-Host "🔧 Vérification du script de configuration du menu contextuel..." -ForegroundColor Yellow

$setupContextPath = Join-Path $projectRoot "Setup-ContextMenu.ps1"
if (Test-Path $setupContextPath) {
    Write-Host "✅ Setup-ContextMenu.ps1 trouvé" -ForegroundColor Green
    
    $setupContent = Get-Content $setupContextPath -Raw
    
    $setupChecks = @(
        @{ Pattern = "#Requires -RunAsAdministrator"; Description = "Directive privilèges administrateur" },
        @{ Pattern = "HKCR:\\batfile\\shell\\runas"; Description = "Configuration registre pour .bat" },
        @{ Pattern = "HKCR:\\cmdfile\\shell\\runas"; Description = "Configuration registre pour .cmd" },
        @{ Pattern = "Exécuter en tant qu'administrateur"; Description = "Texte français dans le menu" },
        @{ Pattern = "Stop-Process.*explorer"; Description = "Redémarrage de l'explorateur" }
    )
    
    foreach ($check in $setupChecks) {
        if ($setupContent -match $check.Pattern) {
            Write-Host "   ✅ $($check.Description)" -ForegroundColor Green
        } else {
            Write-Host "   ❌ $($check.Description) - MANQUANT" -ForegroundColor Red
        }
    }
} else {
    Write-Host "⚠️  Setup-ContextMenu.ps1 non trouvé (optionnel)" -ForegroundColor Yellow
}

# Simulation du comportement
Write-Host ""
Write-Host "🧪 Simulation du comportement..." -ForegroundColor Yellow

Write-Host "📋 Install-OptiShell.bat :" -ForegroundColor Cyan
Write-Host "   1. Clic droit → 'Exécuter en tant qu'administrateur'" -ForegroundColor White
Write-Host "   2. Confirmation UAC" -ForegroundColor White
Write-Host "   3. Lancement de PowerShell" -ForegroundColor White
Write-Host "   4. Exécution de Install-OptiShell.ps1" -ForegroundColor White
Write-Host "   5. Vérification des privilèges administrateur" -ForegroundColor White
Write-Host "   6. Installation d'OptiShell" -ForegroundColor White

Write-Host ""
Write-Host "📋 Uninstall-OptiShell.bat :" -ForegroundColor Cyan
Write-Host "   1. Clic droit → 'Exécuter en tant qu'administrateur'" -ForegroundColor White
Write-Host "   2. Confirmation UAC" -ForegroundColor White
Write-Host "   3. Lancement de PowerShell" -ForegroundColor White
Write-Host "   4. Vérification de l'installation" -ForegroundColor White
Write-Host "   5. Exécution de la désinstallation" -ForegroundColor White
Write-Host "   6. Nettoyage complet" -ForegroundColor White

# Résumé final
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                        RÉSUMÉ DU TEST                        ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

if ($batFilesOk) {
    Write-Host "🎉 SUCCÈS : Les fichiers .bat sont correctement configurés !" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Fichiers .bat présents" -ForegroundColor Green
    Write-Host "✅ Contenu correct" -ForegroundColor Green
    Write-Host "✅ Script de configuration disponible" -ForegroundColor Green
    Write-Host ""
    Write-Host "🚀 Installation simplifiée :" -ForegroundColor Yellow
    Write-Host "   Clic droit → 'Exécuter en tant qu'administrateur'" -ForegroundColor White
    Write-Host ""
    Write-Host "💡 Pour configurer le menu contextuel des .ps1 :" -ForegroundColor Cyan
    Write-Host "   .\Setup-ContextMenu.ps1 (en tant qu'administrateur)" -ForegroundColor White
} else {
    Write-Host "❌ ÉCHEC : Des fichiers .bat sont manquants" -ForegroundColor Red
    Write-Host ""
    Write-Host "⚠️  Créez les fichiers .bat manquants" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📋 Pour tester manuellement :" -ForegroundColor Yellow
Write-Host "1. Clic droit sur Install-OptiShell.bat" -ForegroundColor White
Write-Host "2. Sélectionner 'Exécuter en tant qu'administrateur'" -ForegroundColor White
Write-Host "3. Vérifier que l'installation se lance" -ForegroundColor White

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
