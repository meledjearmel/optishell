#Requires -Version 5.1

<#
.SYNOPSIS
    Script de test pour vérifier l'installation d'OptiShell
.DESCRIPTION
    Vérifie que OptiShell est correctement installé et accessible
#>

Write-Host "=== TEST D'INSTALLATION OPTISHELL ===" -ForegroundColor Cyan
Write-Host ""

# Test 1 : Vérification du dossier d'installation
Write-Host "Test 1 : Vérification du dossier d'installation..." -ForegroundColor Yellow
$installPath = "C:\Program Files\OptiShell"
if (Test-Path $installPath) {
    Write-Host "✅ Dossier d'installation trouvé : $installPath" -ForegroundColor Green
} else {
    Write-Host "❌ Dossier d'installation manquant : $installPath" -ForegroundColor Red
    Write-Host "   OptiShell n'est pas installé ou l'installation a échoué" -ForegroundColor Yellow
}

# Test 2 : Vérification des fichiers installés
Write-Host ""
Write-Host "Test 2 : Vérification des fichiers installés..." -ForegroundColor Yellow

$requiredFiles = @(
    "Run-Optimize.ps1",
    "OptiShell.ps1",
    "Modules\Clean-Temp.ps1",
    "Modules\Clean-UpdateCache.ps1",
    "Modules\Optimize-Startup.ps1",
    "Modules\Optimize-Services.ps1",
    "Modules\Optimize-Memory.ps1",
    "Modules\System-Maintenance.ps1",
    "Modules\Security-Check.ps1",
    "Modules\Get-SystemInfo.ps1",
    "Modules\Background-Optimization.ps1",
    "Modules\Generate-Report.ps1"
)

$missingFiles = @()
foreach ($file in $requiredFiles) {
    $filePath = Join-Path $installPath $file
    if (Test-Path $filePath) {
        Write-Host "  ✅ $file" -ForegroundColor Green
    } else {
        Write-Host "  ❌ $file" -ForegroundColor Red
        $missingFiles += $file
    }
}

if ($missingFiles.Count -gt 0) {
    Write-Host ""
    Write-Host "❌ FICHIERS MANQUANTS : $($missingFiles.Count)" -ForegroundColor Red
    Write-Host "   Réinstallez OptiShell pour corriger le problème" -ForegroundColor Yellow
} else {
    Write-Host ""
    Write-Host "✅ TOUS LES FICHIERS SONT PRÉSENTS" -ForegroundColor Green
}

# Test 3 : Vérification du PATH
Write-Host ""
Write-Host "Test 3 : Vérification du PATH système..." -ForegroundColor Yellow
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
if ($currentPath -like "*$installPath*") {
    Write-Host "✅ Dossier présent dans le PATH système" -ForegroundColor Green
} else {
    Write-Host "❌ Dossier absent du PATH système" -ForegroundColor Red
    Write-Host "   Réinstallez OptiShell pour corriger le problème" -ForegroundColor Yellow
}

# Test 4 : Vérification de l'alias PowerShell
Write-Host ""
Write-Host "Test 4 : Vérification de l'alias PowerShell..." -ForegroundColor Yellow

# Test de l'alias global
$alias = Get-Alias -Name "OptiShell" -ErrorAction SilentlyContinue
if ($alias) {
    Write-Host "✅ Alias OptiShell trouvé : $($alias.Definition)" -ForegroundColor Green
} else {
    Write-Host "❌ Alias OptiShell non trouvé" -ForegroundColor Red
    Write-Host "   Redémarrez PowerShell ou réinstallez OptiShell" -ForegroundColor Yellow
}

# Test 5 : Vérification du profil PowerShell
Write-Host ""
Write-Host "Test 5 : Vérification du profil PowerShell..." -ForegroundColor Yellow
$profilePath = $PROFILE.CurrentUserAllHosts
if (Test-Path $profilePath) {
    $profileContent = Get-Content $profilePath -Raw
    if ($profileContent -like "*OptiShell*") {
        Write-Host "✅ Alias configuré dans le profil PowerShell" -ForegroundColor Green
    } else {
        Write-Host "❌ Alias non configuré dans le profil PowerShell" -ForegroundColor Red
        Write-Host "   Réinstallez OptiShell pour corriger le problème" -ForegroundColor Yellow
    }
} else {
    Write-Host "❌ Profil PowerShell non trouvé" -ForegroundColor Red
    Write-Host "   Réinstallez OptiShell pour corriger le problème" -ForegroundColor Yellow
}

# Test 6 : Test d'exécution (simulation)
Write-Host ""
Write-Host "Test 6 : Test d'exécution..." -ForegroundColor Yellow
$wrapperPath = Join-Path $installPath "OptiShell.ps1"
if (Test-Path $wrapperPath) {
    Write-Host "✅ Script wrapper accessible" -ForegroundColor Green
    Write-Host "   Vous pouvez maintenant utiliser la commande : OptiShell" -ForegroundColor White
} else {
    Write-Host "❌ Script wrapper introuvable" -ForegroundColor Red
}

# Résumé
Write-Host ""
Write-Host "=== RÉSUMÉ DU TEST ===" -ForegroundColor Cyan

$errors = 0
if (!(Test-Path $installPath)) { $errors++ }
if ($missingFiles.Count -gt 0) { $errors++ }
if ($currentPath -notlike "*$installPath*") { $errors++ }
if (!$alias) { $errors++ }

if ($errors -eq 0) {
    Write-Host "🎉 OPTISHELL EST CORRECTEMENT INSTALLÉ !" -ForegroundColor Green
    Write-Host ""
    Write-Host "🚀 Pour utiliser OptiShell :" -ForegroundColor Yellow
    Write-Host "1. Ouvrez PowerShell en tant qu'administrateur" -ForegroundColor White
    Write-Host "2. Tapez : OptiShell" -ForegroundColor White
    Write-Host ""
    Write-Host "📁 Dossier d'installation : $installPath" -ForegroundColor White
    Write-Host "🔗 Alias disponible : OptiShell" -ForegroundColor White
} else {
    Write-Host "❌ OPTISHELL N'EST PAS CORRECTEMENT INSTALLÉ" -ForegroundColor Red
    Write-Host ""
    Write-Host "🔧 Solutions :" -ForegroundColor Yellow
    Write-Host "1. Réinstallez OptiShell avec : .\Install-OptiShell.ps1" -ForegroundColor White
    Write-Host "2. Redémarrez PowerShell après l'installation" -ForegroundColor White
    Write-Host "3. Exécutez en tant qu'administrateur" -ForegroundColor White
}

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
