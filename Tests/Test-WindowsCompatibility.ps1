#Requires -Version 2.0

<#
.SYNOPSIS
    Test de compatibilité Windows pour OptiShell
.DESCRIPTION
    Vérifie la compatibilité avec Windows 7/8/8.1/10/11
    Teste les fonctionnalités PowerShell et les prérequis système
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║              TEST DE COMPATIBILITÉ WINDOWS                  ║" -ForegroundColor Cyan
Write-Host "║                    OptiShell v2.0                          ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Fonction pour vérifier la version de Windows
function Get-WindowsVersion {
    try {
        $os = Get-WmiObject -Class Win32_OperatingSystem
        return @{
            Name = $os.Caption
            Version = $os.Version
            Build = $os.BuildNumber
            Architecture = $os.OSArchitecture
        }
    }
    catch {
        return @{
            Name = "Inconnu"
            Version = "0.0.0"
            Build = "0"
            Architecture = "Inconnue"
        }
    }
}

# Fonction pour vérifier la version de PowerShell
function Get-PowerShellVersion {
    try {
        $version = $PSVersionTable.PSVersion
        return @{
            Major = $version.Major
            Minor = $version.Minor
            Full = $version.ToString()
            Compatible = $version.Major -ge 2
        }
    }
    catch {
        return @{
            Major = 0
            Minor = 0
            Full = "Inconnue"
            Compatible = $false
        }
    }
}

# Test 1 : Version Windows
Write-Host "🔍 Test 1 : Version Windows..." -ForegroundColor Yellow
$windowsInfo = Get-WindowsVersion
$windowsVersion = [System.Version]$windowsInfo.Version

Write-Host "   Système : $($windowsInfo.Name)" -ForegroundColor White
Write-Host "   Version : $($windowsInfo.Version)" -ForegroundColor White
Write-Host "   Build : $($windowsInfo.Build)" -ForegroundColor White
Write-Host "   Architecture : $($windowsInfo.Architecture)" -ForegroundColor White

# Vérifier la compatibilité Windows
$windowsCompatible = $false
$windowsStatus = ""

if ($windowsVersion.Major -eq 6 -and $windowsVersion.Minor -eq 1) {
    $windowsCompatible = $true
    $windowsStatus = "✅ Windows 7 - Compatible"
} elseif ($windowsVersion.Major -eq 6 -and $windowsVersion.Minor -eq 2) {
    $windowsCompatible = $true
    $windowsStatus = "✅ Windows 8 - Compatible"
} elseif ($windowsVersion.Major -eq 6 -and $windowsVersion.Minor -eq 3) {
    $windowsCompatible = $true
    $windowsStatus = "✅ Windows 8.1 - Compatible"
} elseif ($windowsVersion.Major -eq 10) {
    $windowsCompatible = $true
    $windowsStatus = "✅ Windows 10 - Compatible"
} elseif ($windowsVersion.Major -eq 11) {
    $windowsCompatible = $true
    $windowsStatus = "✅ Windows 11 - Compatible"
} else {
    $windowsCompatible = $false
    $windowsStatus = "❌ Version Windows non supportée"
}

Write-Host "   Statut : $windowsStatus" -ForegroundColor $(if ($windowsCompatible) { "Green" } else { "Red" })
Write-Host ""

# Test 2 : Version PowerShell
Write-Host "🔍 Test 2 : Version PowerShell..." -ForegroundColor Yellow
$psInfo = Get-PowerShellVersion

Write-Host "   Version : $($psInfo.Full)" -ForegroundColor White
Write-Host "   Major : $($psInfo.Major)" -ForegroundColor White
Write-Host "   Minor : $($psInfo.Minor)" -ForegroundColor White

$psStatus = if ($psInfo.Compatible) { "✅ PowerShell $($psInfo.Full) - Compatible" } else { "❌ Version PowerShell insuffisante" }
Write-Host "   Statut : $psStatus" -ForegroundColor $(if ($psInfo.Compatible) { "Green" } else { "Red" })
Write-Host ""

# Test 3 : Privilèges administrateur
Write-Host "🔍 Test 3 : Privilèges administrateur..." -ForegroundColor Yellow

function Test-IsAdmin {
    try {
        $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    }
    catch {
        return $false
    }
}

$isAdmin = Test-IsAdmin
$adminStatus = if ($isAdmin) { "✅ Privilèges administrateur - OK" } else { "❌ Privilèges administrateur requis" }
Write-Host "   Statut : $adminStatus" -ForegroundColor $(if ($isAdmin) { "Green" } else { "Red" })
Write-Host ""

# Test 4 : Fonctionnalités PowerShell
Write-Host "🔍 Test 4 : Fonctionnalités PowerShell..." -ForegroundColor Yellow

$features = @{
    "Get-WmiObject" = $false
    "Invoke-WebRequest" = $false
    "Start-Process" = $false
    "Join-Path" = $false
    "Test-Path" = $false
    "New-Item" = $false
    "Get-ChildItem" = $false
}

try { Get-WmiObject -Class Win32_OperatingSystem | Out-Null; $features["Get-WmiObject"] = $true } catch {}
try { Join-Path "C:\" "test" | Out-Null; $features["Join-Path"] = $true } catch {}
try { Test-Path "C:\" | Out-Null; $features["Test-Path"] = $true } catch {}
try { New-Item -ItemType Directory -Path "$env:TEMP\test" -Force | Out-Null; Remove-Item "$env:TEMP\test" -Force; $features["New-Item"] = $true } catch {}
try { Get-ChildItem "C:\" | Out-Null; $features["Get-ChildItem"] = $true } catch {}

# Test Invoke-WebRequest seulement si PowerShell 3.0+
if ($psInfo.Major -ge 3) {
    try { Invoke-WebRequest -Uri "https://www.microsoft.com" -UseBasicParsing -TimeoutSec 5 | Out-Null; $features["Invoke-WebRequest"] = $true } catch {}
}

# Test Start-Process seulement si PowerShell 2.0+
if ($psInfo.Major -ge 2) {
    try { Start-Process -FilePath "cmd.exe" -ArgumentList "/c exit" -WindowStyle Hidden -Wait | Out-Null; $features["Start-Process"] = $true } catch {}
}

foreach ($feature in $features.GetEnumerator()) {
    $status = if ($feature.Value) { "✅ $($feature.Key) - Disponible" } else { "❌ $($feature.Key) - Non disponible" }
    $color = if ($feature.Value) { "Green" } else { "Red" }
    Write-Host "   $status" -ForegroundColor $color
}
Write-Host ""

# Test 5 : Espace disque
Write-Host "🔍 Test 5 : Espace disque..." -ForegroundColor Yellow
try {
    $drive = Get-WmiObject -Class Win32_LogicalDisk -Filter "DeviceID='C:'"
    $freeSpaceGB = [math]::Round($drive.FreeSpace / 1GB, 2)
    $totalSpaceGB = [math]::Round($drive.Size / 1GB, 2)
    
    Write-Host "   Espace libre : $freeSpaceGB GB" -ForegroundColor White
    Write-Host "   Espace total : $totalSpaceGB GB" -ForegroundColor White
    
    $diskStatus = if ($freeSpaceGB -ge 1) { "✅ Espace disque suffisant" } else { "❌ Espace disque insuffisant (< 1 GB)" }
    Write-Host "   Statut : $diskStatus" -ForegroundColor $(if ($freeSpaceGB -ge 1) { "Green" } else { "Red" })
} catch {
    Write-Host "   Statut : ⚠️ Impossible de vérifier l'espace disque" -ForegroundColor Yellow
}
Write-Host ""

# Test 6 : Mémoire RAM
Write-Host "🔍 Test 6 : Mémoire RAM..." -ForegroundColor Yellow
try {
    $memory = Get-WmiObject -Class Win32_ComputerSystem
    $ramGB = [math]::Round($memory.TotalPhysicalMemory / 1GB, 2)
    
    Write-Host "   RAM totale : $ramGB GB" -ForegroundColor White
    
    $ramStatus = if ($ramGB -ge 2) { "✅ RAM suffisante (≥ 2 GB)" } else { "⚠️ RAM faible (< 2 GB)" }
    Write-Host "   Statut : $ramStatus" -ForegroundColor $(if ($ramGB -ge 2) { "Green" } else { "Yellow" })
} catch {
    Write-Host "   Statut : ⚠️ Impossible de vérifier la RAM" -ForegroundColor Yellow
}
Write-Host ""

# Résumé final
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                    RÉSUMÉ DE COMPATIBILITÉ                  ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

$allTests = @($windowsCompatible, $psInfo.Compatible, $isAdmin)
$passedTests = ($allTests | Where-Object { $_ -eq $true }).Count
$totalTests = $allTests.Count

Write-Host "📊 Résultats des tests critiques :" -ForegroundColor Yellow
Write-Host "   Tests réussis : $passedTests/$totalTests" -ForegroundColor White

if ($passedTests -eq $totalTests) {
    Write-Host "✅ OptiShell est compatible avec votre système !" -ForegroundColor Green
    Write-Host ""
    Write-Host "🚀 Vous pouvez procéder à l'installation :" -ForegroundColor Cyan
    Write-Host "   • Exécuter Install.bat en tant qu'administrateur" -ForegroundColor White
    Write-Host "   • Ou utiliser : .\Installation\Install-OptiShell.ps1" -ForegroundColor White
} else {
    Write-Host "❌ OptiShell n'est pas compatible avec votre système" -ForegroundColor Red
    Write-Host ""
    Write-Host "🔧 Problèmes détectés :" -ForegroundColor Yellow
    if (-not $windowsCompatible) {
        Write-Host "   • Version Windows non supportée" -ForegroundColor White
    }
    if (-not $psInfo.Compatible) {
        Write-Host "   • Version PowerShell insuffisante (requis : 2.0+)" -ForegroundColor White
    }
    if (-not $isAdmin) {
        Write-Host "   • Privilèges administrateur requis" -ForegroundColor White
    }
    Write-Host ""
    Write-Host "💡 Solutions :" -ForegroundColor Cyan
    Write-Host "   • Mettre à jour vers Windows 7+ si nécessaire" -ForegroundColor White
    Write-Host "   • Installer PowerShell 2.0+ si nécessaire" -ForegroundColor White
    Write-Host "   • Exécuter en tant qu'administrateur" -ForegroundColor White
}

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
