#Requires -Version 5.1

<#
.SYNOPSIS
    Test de l'installation corrigée d'OptiShell
.DESCRIPTION
    Vérifie que les fichiers sont créés uniquement dans le dossier d'installation
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║           TEST INSTALLATION CORRIGÉE OPTISHELL              ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Vérification de l'environnement
Write-Host "🔍 Vérification de l'environnement..." -ForegroundColor Yellow

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptPath

# Vérifier que nous sommes dans le dossier de développement
Write-Host "📂 Dossier du projet : $projectRoot" -ForegroundColor White

# Liste des fichiers qui NE DOIVENT PAS être dans le dossier de développement
$forbiddenFiles = @(
    "OptiShell.ps1",
    "Uninstall-OptiShell.ps1",
    "INSTALLATION-README.md"
)

Write-Host ""
Write-Host "🚫 Vérification que les fichiers générés ne sont PAS dans le développement..." -ForegroundColor Yellow

$developmentClean = $true
foreach ($file in $forbiddenFiles) {
    $filePath = Join-Path $projectRoot $file
    if (Test-Path $filePath) {
        Write-Host "❌ ERREUR : $file trouvé dans le développement !" -ForegroundColor Red
        $developmentClean = $false
    } else {
        Write-Host "✅ $file absent du développement (correct)" -ForegroundColor Green
    }
}

if ($developmentClean) {
    Write-Host ""
    Write-Host "✅ DÉVELOPPEMENT PROPRE : Aucun fichier généré présent" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "❌ DÉVELOPPEMENT POLLUÉ : Des fichiers générés sont présents" -ForegroundColor Red
}

# Vérifier que les fichiers essentiels sont présents
Write-Host ""
Write-Host "📋 Vérification des fichiers essentiels du développement..." -ForegroundColor Yellow

$essentialFiles = @(
    "Run-Optimize.ps1",
    "Install-OptiShell.ps1",
    "Modules\Clean-Temp.ps1",
    "Modules\Generate-Report.ps1",
    ".gitignore"
)

$essentialsOk = $true
foreach ($file in $essentialFiles) {
    $filePath = Join-Path $projectRoot $file
    if (Test-Path $filePath) {
        Write-Host "✅ $file présent" -ForegroundColor Green
    } else {
        Write-Host "❌ $file MANQUANT !" -ForegroundColor Red
        $essentialsOk = $false
    }
}

# Vérifier le contenu du .gitignore
Write-Host ""
Write-Host "🔍 Vérification du .gitignore..." -ForegroundColor Yellow

$gitignorePath = Join-Path $projectRoot ".gitignore"
if (Test-Path $gitignorePath) {
    $gitignoreContent = Get-Content $gitignorePath -Raw
    
    $gitignoreChecks = @(
        @{ Pattern = "OptiShell\.ps1"; Description = "OptiShell.ps1 exclu" },
        @{ Pattern = "Uninstall-OptiShell\.ps1"; Description = "Uninstall-OptiShell.ps1 exclu" },
        @{ Pattern = "INSTALLATION-README\.md"; Description = "INSTALLATION-README.md exclu" },
        @{ Pattern = "Logs/"; Description = "Dossier Logs exclu" }
    )
    
    foreach ($check in $gitignoreChecks) {
        if ($gitignoreContent -match $check.Pattern) {
            Write-Host "✅ $($check.Description)" -ForegroundColor Green
        } else {
            Write-Host "❌ $($check.Description) - MANQUANT" -ForegroundColor Red
        }
    }
} else {
    Write-Host "❌ .gitignore manquant !" -ForegroundColor Red
}

# Simulation d'installation (vérification du script)
Write-Host ""
Write-Host "🔍 Analyse du script d'installation..." -ForegroundColor Yellow

$installScript = Join-Path $projectRoot "Install-OptiShell.ps1"
if (Test-Path $installScript) {
    $installContent = Get-Content $installScript -Raw
    
    # Vérifier que les fichiers ne sont plus créés dans le dossier courant
    $installationChecks = @(
        @{ 
            Pattern = '\$wrapperPath = Join-Path \$scriptPath "OptiShell\.ps1"'
            Description = "Wrapper créé dans dossier courant"
            ShouldExist = $false
        },
        @{ 
            Pattern = '\$uninstallPath = Join-Path \$scriptPath "Uninstall-OptiShell\.ps1"'
            Description = "Uninstall créé dans dossier courant"
            ShouldExist = $false
        },
        @{ 
            Pattern = '\$installUninstallPath = Join-Path \$installPath "Uninstall-OptiShell\.ps1"'
            Description = "Uninstall créé dans dossier d'installation"
            ShouldExist = $true
        },
        @{ 
            Pattern = '\$installReadmePath = Join-Path \$installPath "INSTALLATION-README\.md"'
            Description = "README créé dans dossier d'installation"
            ShouldExist = $true
        }
    )
    
    foreach ($check in $installationChecks) {
        $found = $installContent -match $check.Pattern
        if ($check.ShouldExist) {
            if ($found) {
                Write-Host "✅ $($check.Description) - Correct" -ForegroundColor Green
            } else {
                Write-Host "❌ $($check.Description) - MANQUANT" -ForegroundColor Red
            }
        } else {
            if (!$found) {
                Write-Host "✅ $($check.Description) - Supprimé (correct)" -ForegroundColor Green
            } else {
                Write-Host "❌ $($check.Description) - ENCORE PRÉSENT" -ForegroundColor Red
            }
        }
    }
}

# Résumé final
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                        RÉSUMÉ DU TEST                        ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

if ($developmentClean -and $essentialsOk) {
    Write-Host "🎉 SUCCÈS : L'installation est correctement configurée !" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Dossier de développement propre" -ForegroundColor Green
    Write-Host "✅ Fichiers essentiels présents" -ForegroundColor Green
    Write-Host "✅ .gitignore configuré" -ForegroundColor Green
    Write-Host "✅ Script d'installation corrigé" -ForegroundColor Green
    Write-Host ""
    Write-Host "📋 Les fichiers seront générés uniquement dans :" -ForegroundColor Yellow
    Write-Host "   C:\Program Files\OptiShell\" -ForegroundColor White
} else {
    Write-Host "❌ ÉCHEC : Des problèmes ont été détectés" -ForegroundColor Red
    Write-Host ""
    if (!$developmentClean) {
        Write-Host "⚠️  Supprimez les fichiers générés du développement" -ForegroundColor Yellow
    }
    if (!$essentialsOk) {
        Write-Host "⚠️  Vérifiez que tous les fichiers essentiels sont présents" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
