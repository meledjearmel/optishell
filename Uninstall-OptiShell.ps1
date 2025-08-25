#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script de désinstallation d'OptiShell
.DESCRIPTION
    Supprime OptiShell du système et retire l'alias
#>

Write-Host "Désinstallation d'OptiShell..." -ForegroundColor Yellow

# Suppression du dossier d'installation
$installPath = "C:\Program Files\OptiShell"
if (Test-Path $installPath) {
    Remove-Item -Path $installPath -Recurse -Force
    Write-Host "✅ Dossier d'installation supprimé" -ForegroundColor Green
}

# Retrait du PATH
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
$newPath = ($currentPath -split ';' | Where-Object { $_ -ne $installPath }) -join ';'
[Environment]::SetEnvironmentVariable("PATH", $newPath, "Machine")
Write-Host "✅ Retiré du PATH système" -ForegroundColor Green

# Suppression de l'alias du profil
$profilePath = $PROFILE.CurrentUserAllHosts
if (Test-Path $profilePath) {
    $content = Get-Content $profilePath
    $newContent = $content | Where-Object { $_ -notlike "*OptiShell*" }
    $newContent | Out-File -FilePath $profilePath -Encoding UTF8
    Write-Host "✅ Alias retiré du profil PowerShell" -ForegroundColor Green
}

Write-Host "✅ Désinstallation terminée" -ForegroundColor Green
Write-Host "Redémarrez PowerShell pour que les changements prennent effet" -ForegroundColor Yellow
