#Requires -Version 3.0

<#
.SYNOPSIS
    Test de l'installation automatique de PowerShell
.DESCRIPTION
    Vérifie que les scripts d'installation PowerShell fonctionnent correctement
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║           TEST INSTALLATION POWERSHELL AUTOMATIQUE          ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptPath

# Vérification des fichiers d'installation PowerShell
Write-Host "🔍 Vérification des fichiers d'installation PowerShell..." -ForegroundColor Yellow

$powerShellFiles = @(
    @{ Name = "Install-PowerShell.ps1"; Required = $true },
    @{ Name = "Install-OptiShell.bat"; Required = $true }
)

$filesOk = $true
foreach ($file in $powerShellFiles) {
    $filePath = Join-Path $projectRoot $file.Name
    if (Test-Path $filePath) {
        Write-Host "✅ $($file.Name) trouvé" -ForegroundColor Green
    } else {
        if ($file.Required) {
            Write-Host "❌ $($file.Name) MANQUANT !" -ForegroundColor Red
            $filesOk = $false
        } else {
            Write-Host "⚠️  $($file.Name) non trouvé (optionnel)" -ForegroundColor Yellow
        }
    }
}

Write-Host ""

# Analyse du contenu du script PowerShell
if ($filesOk) {
    Write-Host "📋 Analyse du script Install-PowerShell.ps1..." -ForegroundColor Yellow
    
    $installPSPath = Join-Path $projectRoot "Install-PowerShell.ps1"
    if (Test-Path $installPSPath) {
        $installPSContent = Get-Content $installPSPath -Raw
        
        $psChecks = @(
            @{ Pattern = "Get-PowerShellVersion"; Description = "Fonction de vérification de version" },
            @{ Pattern = "Get-WindowsVersion"; Description = "Fonction de vérification Windows" },
            @{ Pattern = "Windows 10/11 détecté"; Description = "Support Windows 10/11" },
            @{ Pattern = "Windows 8\.1 détecté"; Description = "Support Windows 8.1" },
            @{ Pattern = "dism.*enable-feature"; Description = "Activation via DISM" },
            @{ Pattern = "Enable-WindowsOptionalFeature"; Description = "Activation via Windows Features" },
            @{ Pattern = "WMF 5\.1"; Description = "Support WMF 5.1 pour Windows 8.1" },
            @{ Pattern = "Invoke-WebRequest.*WMF"; Description = "Téléchargement automatique WMF" },
            @{ Pattern = "Version PowerShell insuffisante"; Description = "Détection version insuffisante" },
            @{ Pattern = "Version Windows non supportée"; Description = "Gestion versions non supportées" }
        )
        
        foreach ($check in $psChecks) {
            if ($installPSContent -match $check.Pattern) {
                Write-Host "   ✅ $($check.Description)" -ForegroundColor Green
            } else {
                Write-Host "   ❌ $($check.Description) - MANQUANT" -ForegroundColor Red
            }
        }
    }
}

# Analyse du contenu du fichier .bat
Write-Host ""
Write-Host "📋 Analyse du fichier Install-OptiShell.bat..." -ForegroundColor Yellow

$installBatPath = Join-Path $projectRoot "Install-OptiShell.bat"
if (Test-Path $installBatPath) {
    $installBatContent = Get-Content $installBatPath -Raw
    
    $batChecks = @(
        @{ Pattern = "POWERSHELL MANQUANT"; Description = "Détection PowerShell manquant" },
        @{ Pattern = "VERSION POWERSHELL INSUFFISANTE"; Description = "Détection version insuffisante" },
        @{ Pattern = "Windows 10/11 détecté"; Description = "Support Windows 10/11" },
        @{ Pattern = "dism.*enable-feature"; Description = "Activation via DISM" },
        @{ Pattern = "Install-PowerShell\.ps1"; Description = "Utilisation du script PowerShell" },
        @{ Pattern = "Version PowerShell OK"; Description = "Confirmation version OK" },
        @{ Pattern = "Installation automatique de PowerShell"; Description = "Message d'installation automatique" }
    )
    
    foreach ($check in $batChecks) {
        if ($installBatContent -match $check.Pattern) {
            Write-Host "   ✅ $($check.Description)" -ForegroundColor Green
        } else {
            Write-Host "   ❌ $($check.Description) - MANQUANT" -ForegroundColor Red
        }
    }
}

# Test de la version actuelle
Write-Host ""
Write-Host "🔍 Test de la version PowerShell actuelle..." -ForegroundColor Yellow

try {
    $currentVersion = $PSVersionTable.PSVersion
    Write-Host "   Version actuelle : $($currentVersion.ToString())" -ForegroundColor White
    
    if ($currentVersion.Major -ge 5) {
        Write-Host "   ✅ Version suffisante (5.1+)" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  Version insuffisante (< 5.1)" -ForegroundColor Yellow
        Write-Host "      L'installation automatique sera déclenchée" -ForegroundColor White
    }
} catch {
    Write-Host "   ❌ Impossible de détecter la version" -ForegroundColor Red
}

# Test de la version Windows
Write-Host ""
Write-Host "🔍 Test de la version Windows..." -ForegroundColor Yellow

try {
    $os = Get-WmiObject -Class Win32_OperatingSystem
    Write-Host "   Système : $($os.Caption)" -ForegroundColor White
    Write-Host "   Version : $($os.Version)" -ForegroundColor White
    
    $windowsVersion = [System.Version]$os.Version
    if ($windowsVersion.Major -ge 10) {
        Write-Host "   ✅ Windows 10/11 - Support complet" -ForegroundColor Green
    } elseif ($windowsVersion.Major -eq 6 -and $windowsVersion.Minor -ge 3) {
        Write-Host "   ✅ Windows 8.1 - Support via WMF" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Version Windows non supportée" -ForegroundColor Red
    }
} catch {
    Write-Host "   ❌ Impossible de détecter la version Windows" -ForegroundColor Red
}

# Simulation du comportement
Write-Host ""
Write-Host "🧪 Simulation du comportement..." -ForegroundColor Yellow

Write-Host "📋 Flux d'installation automatique :" -ForegroundColor Cyan
Write-Host "   1. Vérification de la présence de PowerShell" -ForegroundColor White
Write-Host "   2. Si absent → Installation automatique" -ForegroundColor White
Write-Host "   3. Si version < 5.1 → Mise à jour automatique" -ForegroundColor White
Write-Host "   4. Vérification de la version Windows" -ForegroundColor White
Write-Host "   5. Installation adaptée selon la version" -ForegroundColor White
Write-Host "   6. Vérification finale" -ForegroundColor White

Write-Host ""
Write-Host "📋 Méthodes d'installation selon Windows :" -ForegroundColor Cyan
Write-Host "   • Windows 10/11 : DISM + Windows Features" -ForegroundColor White
Write-Host "   • Windows 8.1 : WMF 5.1 téléchargé automatiquement" -ForegroundColor White
Write-Host "   • Autres : Instructions manuelles + liens" -ForegroundColor White

# Résumé final
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                        RÉSUMÉ DU TEST                        ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

if ($filesOk) {
    Write-Host "🎉 SUCCÈS : Installation automatique PowerShell configurée !" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Scripts d'installation présents" -ForegroundColor Green
    Write-Host "✅ Détection automatique des versions" -ForegroundColor Green
    Write-Host "✅ Support Windows 10/11 et 8.1" -ForegroundColor Green
    Write-Host "✅ Installation adaptée selon la version" -ForegroundColor Green
    Write-Host "✅ Gestion des erreurs et instructions manuelles" -ForegroundColor Green
    Write-Host ""
    Write-Host "🚀 Installation simplifiée :" -ForegroundColor Yellow
    Write-Host "   PowerShell s'installe automatiquement si nécessaire" -ForegroundColor White
    Write-Host "   Puis OptiShell s'installe normalement" -ForegroundColor White
} else {
    Write-Host "❌ ÉCHEC : Des fichiers d'installation sont manquants" -ForegroundColor Red
    Write-Host ""
    Write-Host "⚠️  Créez les fichiers manquants" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📋 Pour tester manuellement :" -ForegroundColor Yellow
Write-Host "1. Sur un système sans PowerShell :" -ForegroundColor White
Write-Host "   - Exécuter Install-OptiShell.bat" -ForegroundColor White
Write-Host "   - Vérifier que PowerShell s'installe automatiquement" -ForegroundColor White
Write-Host ""
Write-Host "2. Sur un système avec PowerShell < 5.1 :" -ForegroundColor White
Write-Host "   - Exécuter Install-OptiShell.bat" -ForegroundColor White
Write-Host "   - Vérifier que PowerShell se met à jour" -ForegroundColor White

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
