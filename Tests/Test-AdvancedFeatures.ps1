#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Script de test pour les fonctionnalités avancées d'OptiShell
.DESCRIPTION
    Teste les fonctionnalités de planification automatique et de gestion d'alimentation
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║              TEST DES FONCTIONNALITÉS AVANCÉES              ║" -ForegroundColor Cyan
Write-Host "║                      OptiShell v2.0                         ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Vérification des privilèges administrateur
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    Write-Host "❌ ERREUR : Ce script nécessite des privilèges administrateur" -ForegroundColor Red
    Write-Host "   Relancez PowerShell en tant qu'administrateur" -ForegroundColor Yellow
    exit 1
}

# Chemin vers les modules
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$modulesPath = Join-Path $scriptPath "Modules"

# Vérification des modules requis
$requiredModules = @(
    "Scheduled-Optimization.ps1",
    "Power-Management.ps1",
    "Progress-Utils.ps1"
)

$missingModules = @()
foreach ($module in $requiredModules) {
    $modulePath = Join-Path $modulesPath $module
    if (-not (Test-Path $modulePath)) {
        $missingModules += $module
    }
}

if ($missingModules.Count -gt 0) {
    Write-Host "❌ ERREUR : Modules manquants :" -ForegroundColor Red
    foreach ($module in $missingModules) {
        Write-Host "   - $module" -ForegroundColor Yellow
    }
    exit 1
}

Write-Host "✅ Tous les modules requis sont présents" -ForegroundColor Green
Write-Host ""

# Menu de test
while ($true) {
    Write-Host "🧪 TESTS DES FONCTIONNALITÉS AVANCÉES" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "1. Tester la planification automatique" -ForegroundColor White
    Write-Host "2. Tester la gestion d'alimentation" -ForegroundColor White
    Write-Host "3. Afficher les tâches planifiées existantes" -ForegroundColor White
    Write-Host "4. Créer une planification de test" -ForegroundColor White
    Write-Host "5. Test complet (simulation)" -ForegroundColor Green
    Write-Host "0. Quitter" -ForegroundColor Red
    Write-Host ""
    
    $choice = Read-Host "Votre choix"
    
    switch ($choice) {
        "1" {
            Write-Host ""
            Write-Host "🕒 Test du module de planification automatique..." -ForegroundColor Yellow
            
            try {
                $scheduleModule = Join-Path $modulesPath "Scheduled-Optimization.ps1"
                . $scheduleModule
                
                Write-Host "✅ Module chargé avec succès" -ForegroundColor Green
                Write-Host ""
                Write-Host "📋 Fonctions disponibles :" -ForegroundColor Cyan
                Write-Host "   - New-OptimizationSchedule" -ForegroundColor White
                Write-Host "   - Get-OptimizationSchedules" -ForegroundColor White
                Write-Host "   - Remove-OptimizationSchedule" -ForegroundColor White
                Write-Host "   - Manage-OptimizationSchedules" -ForegroundColor White
                
                # Test d'affichage des planifications existantes
                Write-Host ""
                Get-OptimizationSchedules
            }
            catch {
                Write-Host "❌ Erreur lors du test : $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
        "2" {
            Write-Host ""
            Write-Host "🔌 Test du module de gestion d'alimentation..." -ForegroundColor Yellow
            
            try {
                $powerModule = Join-Path $modulesPath "Power-Management.ps1"
                . $powerModule
                
                Write-Host "✅ Module chargé avec succès" -ForegroundColor Green
                Write-Host ""
                Write-Host "📋 Fonctions disponibles :" -ForegroundColor Cyan
                Write-Host "   - Optimize-AndRestart" -ForegroundColor White
                Write-Host "   - Optimize-AndShutdown" -ForegroundColor White
                Write-Host "   - Cancel-ScheduledPowerAction" -ForegroundColor White
                Write-Host "   - Show-PowerManagementMenu" -ForegroundColor White
                
                Write-Host ""
                Write-Host "ℹ️  Les fonctions d'alimentation sont prêtes à être utilisées" -ForegroundColor Cyan
                Write-Host "   ATTENTION : Ces fonctions redémarrent/arrêtent réellement l'ordinateur !" -ForegroundColor Yellow
            }
            catch {
                Write-Host "❌ Erreur lors du test : $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
        "3" {
            Write-Host ""
            Write-Host "📅 Affichage des tâches planifiées OptiShell..." -ForegroundColor Yellow
            
            try {
                $scheduleModule = Join-Path $modulesPath "Scheduled-Optimization.ps1"
                . $scheduleModule
                Get-OptimizationSchedules
            }
            catch {
                Write-Host "❌ Erreur lors de l'affichage : $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
        "4" {
            Write-Host ""
            Write-Host "🛠️  Création d'une planification de test..." -ForegroundColor Yellow
            Write-Host ""
            Write-Host "⚠️  ATTENTION : Ceci va créer une vraie tâche planifiée !" -ForegroundColor Red
            Write-Host "   La tâche sera programmée pour dans 5 minutes (test)" -ForegroundColor Yellow
            Write-Host ""
            $confirm = Read-Host "Continuer ? (OUI pour confirmer)"
            
            if ($confirm -eq "OUI") {
                try {
                    $scheduleModule = Join-Path $modulesPath "Scheduled-Optimization.ps1"
                    . $scheduleModule
                    
                    # Calculer l'heure dans 5 minutes
                    $testTime = (Get-Date).AddMinutes(5).ToString("HH:mm")
                    
                    Write-Host "Création d'une tâche de test pour $testTime..." -ForegroundColor Cyan
                    $success = New-OptimizationSchedule -Frequency "Daily" -Time $testTime -Profile "Background"
                    
                    if ($success) {
                        Write-Host "✅ Tâche de test créée avec succès !" -ForegroundColor Green
                        Write-Host "   Elle s'exécutera à $testTime" -ForegroundColor Cyan
                        Write-Host "   N'oubliez pas de la supprimer après le test" -ForegroundColor Yellow
                    }
                }
                catch {
                    Write-Host "❌ Erreur lors de la création : $($_.Exception.Message)" -ForegroundColor Red
                }
            }
        }
        
        "5" {
            Write-Host ""
            Write-Host "🎯 Test complet (simulation)..." -ForegroundColor Green
            Write-Host ""
            
            # Test 1 : Chargement des modules
            Write-Host "Test 1 : Chargement des modules..." -ForegroundColor Cyan
            try {
                . (Join-Path $modulesPath "Scheduled-Optimization.ps1")
                . (Join-Path $modulesPath "Power-Management.ps1")
                . (Join-Path $modulesPath "Progress-Utils.ps1")
                Write-Host "✅ Tous les modules chargés" -ForegroundColor Green
            }
            catch {
                Write-Host "❌ Erreur de chargement : $($_.Exception.Message)" -ForegroundColor Red
                continue
            }
            
            # Test 2 : Vérification des fonctions
            Write-Host "Test 2 : Vérification des fonctions..." -ForegroundColor Cyan
            $functions = @(
                "New-OptimizationSchedule",
                "Get-OptimizationSchedules", 
                "Show-ProgressBar",
                "Show-PowerManagementMenu"
            )
            
            $functionsOK = $true
            foreach ($func in $functions) {
                if (Get-Command $func -ErrorAction SilentlyContinue) {
                    Write-Host "  ✅ $func" -ForegroundColor Green
                } else {
                    Write-Host "  ❌ $func" -ForegroundColor Red
                    $functionsOK = $false
                }
            }
            
            if ($functionsOK) {
                Write-Host "✅ Toutes les fonctions sont disponibles" -ForegroundColor Green
            }
            
            # Test 3 : Test des barres de progression
            Write-Host "Test 3 : Test des barres de progression..." -ForegroundColor Cyan
            for ($i = 1; $i -le 5; $i++) {
                Show-ProgressBar -CurrentStep $i -TotalSteps 5 -TaskName "Test simulation" -Status "Étape $i"
                Start-Sleep -Milliseconds 500
            }
            
            # Test 4 : Affichage des tâches existantes
            Write-Host "Test 4 : Affichage des tâches existantes..." -ForegroundColor Cyan
            Get-OptimizationSchedules
            
            Write-Host ""
            Write-Host "🎉 Test complet terminé !" -ForegroundColor Green
        }
        
        "0" {
            Write-Host ""
            Write-Host "👋 Au revoir !" -ForegroundColor Green
            break
        }
        
        default {
            Write-Host "❌ Choix invalide" -ForegroundColor Red
        }
    }
    
    Write-Host ""
    Write-Host "Appuyez sur Entrée pour continuer..." -ForegroundColor Gray
    Read-Host
    Clear-Host
}

Write-Host ""
Write-Host "Test terminé." -ForegroundColor Cyan
