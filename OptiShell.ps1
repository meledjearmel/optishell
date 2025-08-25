#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Wrapper pour OptiShell
.DESCRIPTION
    Lance le script principal d'optimisation Windows
#>

# Chemin vers le script principal
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$mainScript = Join-Path $scriptPath "Run-Optimize.ps1"

# Vérification de l'existence du script principal
if (!(Test-Path $mainScript)) {
    Write-Host "❌ ERREUR : Script principal introuvable" -ForegroundColor Red
    Write-Host "Veuillez réinstaller OptiShell" -ForegroundColor Yellow
    exit 1
}

# Lancement du script principal
try {
    & $mainScript
}
catch {
    Write-Host "❌ ERREUR lors de l'exécution : $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
