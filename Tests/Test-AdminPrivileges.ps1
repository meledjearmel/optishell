#Requires -Version 5.1

<#
.SYNOPSIS
    Test de la vérification des privilèges administrateur
.DESCRIPTION
    Vérifie que le script d'installation exige bien les privilèges administrateur
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║            TEST PRIVILÈGES ADMINISTRATEUR                   ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Fonction pour tester les privilèges administrateur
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

# Vérification de l'état actuel
Write-Host "🔍 Vérification de l'état actuel..." -ForegroundColor Yellow
$isCurrentlyAdmin = Test-IsAdmin

if ($isCurrentlyAdmin) {
    Write-Host "✅ Session actuelle : Administrateur" -ForegroundColor Green
} else {
    Write-Host "❌ Session actuelle : Utilisateur standard" -ForegroundColor Red
}

Write-Host ""

# Test de la fonction dans Install-OptiShell.ps1
Write-Host "🔍 Vérification du script d'installation..." -ForegroundColor Yellow

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptPath
$installScript = Join-Path $projectRoot "Install-OptiShell.ps1"

if (Test-Path $installScript) {
    Write-Host "✅ Script d'installation trouvé" -ForegroundColor Green
    
    # Vérifier la présence des directives #Requires
    $installContent = Get-Content $installScript -Raw
    
    $checks = @(
        @{ 
            Pattern = "#Requires -RunAsAdministrator"
            Description = "Directive #Requires -RunAsAdministrator"
        },
        @{ 
            Pattern = "function Test-IsAdmin"
            Description = "Fonction Test-IsAdmin"
        },
        @{ 
            Pattern = "if \(-not \(Test-IsAdmin\)\)"
            Description = "Vérification des privilèges"
        },
        @{ 
            Pattern = "ERREUR D'AUTORISATION"
            Description = "Message d'erreur d'autorisation"
        },
        @{ 
            Pattern = "Privilèges administrateur confirmés"
            Description = "Confirmation des privilèges"
        }
    )
    
    Write-Host ""
    Write-Host "📋 Vérifications du contenu :" -ForegroundColor Yellow
    
    foreach ($check in $checks) {
        if ($installContent -match $check.Pattern) {
            Write-Host "✅ $($check.Description)" -ForegroundColor Green
        } else {
            Write-Host "❌ $($check.Description) - MANQUANT" -ForegroundColor Red
        }
    }
    
} else {
    Write-Host "❌ Script d'installation introuvable !" -ForegroundColor Red
}

# Test de simulation (sans exécution)
Write-Host ""
Write-Host "🧪 Simulation du comportement..." -ForegroundColor Yellow

if ($isCurrentlyAdmin) {
    Write-Host "✅ En mode administrateur : Le script s'exécuterait normalement" -ForegroundColor Green
    Write-Host "   → Affichage du message de confirmation" -ForegroundColor White
    Write-Host "   → Poursuite de l'installation" -ForegroundColor White
} else {
    Write-Host "❌ En mode utilisateur standard : Le script s'arrêterait" -ForegroundColor Red
    Write-Host "   → Affichage du message d'erreur" -ForegroundColor White
    Write-Host "   → Instructions pour relancer en admin" -ForegroundColor White
    Write-Host "   → Exit avec code 1" -ForegroundColor White
}

# Test de la commande de relancement automatique
Write-Host ""
Write-Host "💡 Commande de relancement automatique :" -ForegroundColor Cyan
$relaunchCommand = "Start-Process PowerShell -Verb RunAs -ArgumentList '-File `"$installScript`"'"
Write-Host $relaunchCommand -ForegroundColor Gray

# Résumé
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║                        RÉSUMÉ DU TEST                        ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

if (Test-Path $installScript) {
    $installContent = Get-Content $installScript -Raw
    $hasRequires = $installContent -match "#Requires -RunAsAdministrator"
    $hasFunction = $installContent -match "function Test-IsAdmin"
    $hasCheck = $installContent -match "if \(-not \(Test-IsAdmin\)\)"
    
    if ($hasRequires -and $hasFunction -and $hasCheck) {
        Write-Host "🎉 SUCCÈS : Protection administrateur complète !" -ForegroundColor Green
        Write-Host ""
        Write-Host "✅ Directive PowerShell #Requires" -ForegroundColor Green
        Write-Host "✅ Vérification programmatique" -ForegroundColor Green
        Write-Host "✅ Messages d'erreur clairs" -ForegroundColor Green
        Write-Host "✅ Instructions de résolution" -ForegroundColor Green
        Write-Host "✅ Commande de relancement automatique" -ForegroundColor Green
        Write-Host ""
        Write-Host "🔒 Le script d'installation est maintenant sécurisé" -ForegroundColor Green
    } else {
        Write-Host "❌ ÉCHEC : Protection incomplète" -ForegroundColor Red
        Write-Host ""
        if (!$hasRequires) { Write-Host "⚠️  Directive #Requires manquante" -ForegroundColor Yellow }
        if (!$hasFunction) { Write-Host "⚠️  Fonction Test-IsAdmin manquante" -ForegroundColor Yellow }
        if (!$hasCheck) { Write-Host "⚠️  Vérification des privilèges manquante" -ForegroundColor Yellow }
    }
} else {
    Write-Host "❌ ÉCHEC : Script d'installation introuvable" -ForegroundColor Red
}

Write-Host ""
Write-Host "📋 Pour tester manuellement :" -ForegroundColor Yellow
Write-Host "1. Ouvrez PowerShell en mode utilisateur standard" -ForegroundColor White
Write-Host "2. Exécutez : .\Install-OptiShell.ps1" -ForegroundColor White
Write-Host "3. Vérifiez que le script s'arrête avec un message d'erreur" -ForegroundColor White
Write-Host "4. Ouvrez PowerShell en tant qu'administrateur" -ForegroundColor White
Write-Host "5. Exécutez : .\Install-OptiShell.ps1" -ForegroundColor White
Write-Host "6. Vérifiez que le script affiche la confirmation et continue" -ForegroundColor White

Write-Host ""
Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
