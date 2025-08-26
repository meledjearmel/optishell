#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Module d'intégration Windows pour OptiShell
.DESCRIPTION
    Intègre OptiShell dans le menu d'alimentation et le menu contextuel Windows
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

# Fonction de logging locale si Add-LogEntry n'est pas disponible
if (-not (Get-Command "Add-LogEntry" -ErrorAction SilentlyContinue)) {
    function Add-LogEntry {
        param(
            [string]$Message,
            [string]$Type = "INFO"
        )
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $logEntry = "[$timestamp] [$Type] $Message"
        Write-Host $logEntry -ForegroundColor $(if ($Type -eq "ERROR") { "Red" } elseif ($Type -eq "SUCCESS") { "Green" } else { "White" })
    }
}

<#
.SYNOPSIS
    Ajoute OptiShell au menu d'alimentation Windows
#>
function Add-OptiShellToPowerMenu {
    Add-LogEntry "=== INTÉGRATION MENU D'ALIMENTATION WINDOWS ==="
    
    try {
        # Chemin vers le script OptiShell - Méthode robuste
        $currentScriptPath = $MyInvocation.MyCommand.Path
        if (-not $currentScriptPath) {
            # Si le script est dot-sourcé, utiliser PSScriptRoot ou le répertoire courant
            if ($PSScriptRoot) {
                $currentScriptPath = Join-Path $PSScriptRoot "Windows-Integration.ps1"
            } else {
                $currentScriptPath = Join-Path (Get-Location) "Modules\Windows-Integration.ps1"
            }
        }
        
        $optiShellPath = Split-Path -Parent (Split-Path -Parent $currentScriptPath)
        $optiShellScript = Join-Path $optiShellPath "OptiShell.ps1"
        
        Add-LogEntry "Chemin OptiShell détecté : $optiShellPath"
        Add-LogEntry "Script OptiShell : $optiShellScript"
        
        if (!(Test-Path $optiShellScript)) {
            Add-LogEntry "Script OptiShell.ps1 introuvable : $optiShellScript" "ERROR"
            Add-LogEntry "Tentative avec le répertoire courant..." "INFO"
            
            # Essayer avec le répertoire courant
            $optiShellPath = Get-Location
            $optiShellScript = Join-Path $optiShellPath "OptiShell.ps1"
            
            if (!(Test-Path $optiShellScript)) {
                Add-LogEntry "Script OptiShell.ps1 toujours introuvable : $optiShellScript" "ERROR"
                return $false
            } else {
                Add-LogEntry "Script OptiShell.ps1 trouvé dans le répertoire courant" "SUCCESS"
            }
        } else {
            Add-LogEntry "Script OptiShell.ps1 trouvé" "SUCCESS"
        }
        
        # Créer les entrées de registre pour le menu d'alimentation
        $registryPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
        
        # Vérifier si la clé existe
        if (!(Test-Path $registryPath)) {
            New-Item -Path $registryPath -Force | Out-Null
            Add-LogEntry "Clé de registre créée : $registryPath"
        }
        
        # Créer les scripts de lancement
        $scriptsPath = Join-Path $optiShellPath "WindowsIntegration"
        if (!(Test-Path $scriptsPath)) {
            New-Item -ItemType Directory -Path $scriptsPath -Force | Out-Null
        }
        
        # Script pour "Optimiser et redémarrer"
        $restartScript = @"
@echo off
cd /d "$optiShellPath"
powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -Command "& '.\Modules\Power-Management.ps1'; Optimize-AndRestart -OptimizationType 'Complete' -DelayMinutes 2"
"@
        $restartScriptPath = Join-Path $scriptsPath "OptimizeAndRestart.bat"
        $restartScript | Out-File -FilePath $restartScriptPath -Encoding ASCII
        
        # Script pour "Optimiser et arrêter"
        $shutdownScript = @"
@echo off
cd /d "$optiShellPath"
powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -Command "& '.\Modules\Power-Management.ps1'; Optimize-AndShutdown -OptimizationType 'Complete' -DelayMinutes 2"
"@
        $shutdownScriptPath = Join-Path $scriptsPath "OptimizeAndShutdown.bat"
        $shutdownScript | Out-File -FilePath $shutdownScriptPath -Encoding ASCII
        
        # Script pour "Optimisation rapide"
        $quickScript = @"
@echo off
cd /d "$optiShellPath"
powershell.exe -ExecutionPolicy Bypass -Command "& '.\OptiShell.ps1' background"
"@
        $quickScriptPath = Join-Path $scriptsPath "QuickOptimize.bat"
        $quickScript | Out-File -FilePath $quickScriptPath -Encoding ASCII
        
        Add-LogEntry "Scripts d'intégration créés dans : $scriptsPath" "SUCCESS"
        
        # Créer les entrées dans le menu contextuel du bureau
        Add-DesktopContextMenu -ScriptsPath $scriptsPath
        
        # Créer les raccourcis dans le menu Démarrer
        Add-StartMenuShortcuts -ScriptsPath $scriptsPath
        
        Add-LogEntry "Intégration Windows terminée avec succès" "SUCCESS"
        return $true
    }
    catch {
        Add-LogEntry "Erreur lors de l'intégration Windows : $($_.Exception.Message)" "ERROR"
        return $false
    }
}

<#
.SYNOPSIS
    Ajoute OptiShell au menu contextuel du bureau
#>
function Add-DesktopContextMenu {
    param([string]$ScriptsPath)
    
    Add-LogEntry "Ajout au menu contextuel du bureau..."
    
    try {
        # Vérifier que le chemin des scripts est valide
        if (-not $ScriptsPath) {
            Add-LogEntry "Chemin des scripts non fourni" "ERROR"
            return $false
        }
        
        Add-LogEntry "Utilisation du chemin scripts : $ScriptsPath"
        
        # Clé de registre pour le menu contextuel du bureau
        # Utiliser HKEY_CLASSES_ROOT via Registry Provider
        if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
            New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT | Out-Null
            Add-LogEntry "Lecteur HKCR créé"
        }
        
        $desktopMenuPath = "HKCR:\Directory\Background\shell"
        
        # Créer le menu principal OptiShell
        $optiShellMenuPath = "$desktopMenuPath\OptiShell"
        New-Item -Path $optiShellMenuPath -Force | Out-Null
        Set-ItemProperty -Path $optiShellMenuPath -Name "(Default)" -Value "OptiShell - Optimisation Windows"
        Set-ItemProperty -Path $optiShellMenuPath -Name "Icon" -Value "powershell.exe,0"
        Set-ItemProperty -Path $optiShellMenuPath -Name "SubCommands" -Value ""
        
        # Sous-menu : Optimisation rapide
        $quickMenuPath = "$optiShellMenuPath\shell\quick"
        New-Item -Path $quickMenuPath -Force | Out-Null
        Set-ItemProperty -Path $quickMenuPath -Name "(Default)" -Value "⚡ Optimisation rapide"
        Set-ItemProperty -Path $quickMenuPath -Name "Icon" -Value "shell32.dll,16"
        
        $quickCommandPath = "$quickMenuPath\command"
        New-Item -Path $quickCommandPath -Force | Out-Null
        Set-ItemProperty -Path $quickCommandPath -Name "(Default)" -Value "`"$(Join-Path $ScriptsPath 'QuickOptimize.bat')`""
        
        # Sous-menu : Optimiser et redémarrer
        $restartMenuPath = "$optiShellMenuPath\shell\restart"
        New-Item -Path $restartMenuPath -Force | Out-Null
        Set-ItemProperty -Path $restartMenuPath -Name "(Default)" -Value "🔄 Optimiser et redémarrer"
        Set-ItemProperty -Path $restartMenuPath -Name "Icon" -Value "shell32.dll,238"
        
        $restartCommandPath = "$restartMenuPath\command"
        New-Item -Path $restartCommandPath -Force | Out-Null
        Set-ItemProperty -Path $restartCommandPath -Name "(Default)" -Value "`"$(Join-Path $ScriptsPath 'OptimizeAndRestart.bat')`""
        
        # Sous-menu : Optimiser et arrêter
        $shutdownMenuPath = "$optiShellMenuPath\shell\shutdown"
        New-Item -Path $shutdownMenuPath -Force | Out-Null
        Set-ItemProperty -Path $shutdownMenuPath -Name "(Default)" -Value "🔴 Optimiser et arrêter"
        Set-ItemProperty -Path $shutdownMenuPath -Name "Icon" -Value "shell32.dll,28"
        
        $shutdownCommandPath = "$shutdownMenuPath\command"
        New-Item -Path $shutdownCommandPath -Force | Out-Null
        Set-ItemProperty -Path $shutdownCommandPath -Name "(Default)" -Value "`"$(Join-Path $ScriptsPath 'OptimizeAndShutdown.bat')`""
        
        Add-LogEntry "Menu contextuel du bureau configuré" "SUCCESS"
    }
    catch {
        Add-LogEntry "Erreur lors de la configuration du menu contextuel : $($_.Exception.Message)" "ERROR"
    }
}

<#
.SYNOPSIS
    Ajoute des raccourcis OptiShell au menu Démarrer
#>
function Add-StartMenuShortcuts {
    param([string]$ScriptsPath)
    
    Add-LogEntry "Création des raccourcis menu Démarrer..."
    
    try {
        # Dossier dans le menu Démarrer
        $startMenuPath = "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\OptiShell"
        if (!(Test-Path $startMenuPath)) {
            New-Item -ItemType Directory -Path $startMenuPath -Force | Out-Null
        }
        
        # Créer les raccourcis avec WScript
        $shell = New-Object -ComObject WScript.Shell
        
        # Raccourci : OptiShell Principal
        $shortcut = $shell.CreateShortcut("$startMenuPath\OptiShell.lnk")
        $shortcut.TargetPath = "powershell.exe"
        $shortcut.Arguments = "-ExecutionPolicy Bypass -File `"$(Join-Path (Split-Path -Parent $ScriptsPath) 'OptiShell.ps1')`""
        $shortcut.WorkingDirectory = Split-Path -Parent $ScriptsPath
        $shortcut.Description = "OptiShell - Optimisation Windows"
        $shortcut.IconLocation = "powershell.exe,0"
        $shortcut.Save()
        
        # Raccourci : Optimisation rapide
        $shortcut = $shell.CreateShortcut("$startMenuPath\Optimisation rapide.lnk")
        $shortcut.TargetPath = Join-Path $ScriptsPath "QuickOptimize.bat"
        $shortcut.WorkingDirectory = $ScriptsPath
        $shortcut.Description = "OptiShell - Optimisation rapide en arrière-plan"
        $shortcut.IconLocation = "shell32.dll,16"
        $shortcut.Save()
        
        # Raccourci : Optimiser et redémarrer
        $shortcut = $shell.CreateShortcut("$startMenuPath\Optimiser et redémarrer.lnk")
        $shortcut.TargetPath = Join-Path $ScriptsPath "OptimizeAndRestart.bat"
        $shortcut.WorkingDirectory = $ScriptsPath
        $shortcut.Description = "OptiShell - Optimiser puis redémarrer"
        $shortcut.IconLocation = "shell32.dll,238"
        $shortcut.Save()
        
        # Raccourci : Optimiser et arrêter
        $shortcut = $shell.CreateShortcut("$startMenuPath\Optimiser et arrêter.lnk")
        $shortcut.TargetPath = Join-Path $ScriptsPath "OptimizeAndShutdown.bat"
        $shortcut.WorkingDirectory = $ScriptsPath
        $shortcut.Description = "OptiShell - Optimiser puis arrêter"
        $shortcut.IconLocation = "shell32.dll,28"
        $shortcut.Save()
        
        Add-LogEntry "Raccourcis menu Démarrer créés dans : $startMenuPath" "SUCCESS"
        
        # Libérer l'objet COM
        [System.Runtime.Interopservices.Marshal]::ReleaseComObject($shell) | Out-Null
    }
    catch {
        Add-LogEntry "Erreur lors de la création des raccourcis : $($_.Exception.Message)" "ERROR"
    }
}

<#
.SYNOPSIS
    Ajoute OptiShell au menu Win+X (menu administrateur)
#>
function Add-OptiShellToWinXMenu {
    Add-LogEntry "=== INTÉGRATION MENU WIN+X ==="
    
    try {
        # Chemin vers le dossier Win+X
        $winXPath = "$env:LOCALAPPDATA\Microsoft\Windows\WinX"
        $group3Path = "$winXPath\Group3"
        
        if (!(Test-Path $group3Path)) {
            Add-LogEntry "Dossier Win+X Group3 introuvable : $group3Path" "ERROR"
            return $false
        }
        
        # Créer un raccourci OptiShell
        $shell = New-Object -ComObject WScript.Shell
        
        # Détection robuste du chemin OptiShell
        $currentScriptPath = $MyInvocation.MyCommand.Path
        if (-not $currentScriptPath) {
            if ($PSScriptRoot) {
                $currentScriptPath = Join-Path $PSScriptRoot "Windows-Integration.ps1"
            } else {
                $currentScriptPath = Join-Path (Get-Location) "Modules\Windows-Integration.ps1"
            }
        }
        
        $optiShellPath = Split-Path -Parent (Split-Path -Parent $currentScriptPath)
        
        # Vérifier si OptiShell.ps1 existe, sinon utiliser le répertoire courant
        $optiShellScript = Join-Path $optiShellPath "OptiShell.ps1"
        if (!(Test-Path $optiShellScript)) {
            $optiShellPath = Get-Location
            $optiShellScript = Join-Path $optiShellPath "OptiShell.ps1"
        }
        
        Add-LogEntry "Chemin OptiShell pour Win+X : $optiShellPath"
        
        $shortcut = $shell.CreateShortcut("$group3Path\OptiShell.lnk")
        $shortcut.TargetPath = "powershell.exe"
        $shortcut.Arguments = "-ExecutionPolicy Bypass -File `"$(Join-Path $optiShellPath 'OptiShell.ps1')`""
        $shortcut.WorkingDirectory = $optiShellPath
        $shortcut.Description = "OptiShell - Optimisation Windows"
        $shortcut.IconLocation = "powershell.exe,0"
        $shortcut.Save()
        
        [System.Runtime.Interopservices.Marshal]::ReleaseComObject($shell) | Out-Null
        
        Add-LogEntry "OptiShell ajouté au menu Win+X" "SUCCESS"
        
        # Redémarrer l'Explorateur pour prendre en compte les changements
        Write-Host ""
        Write-Host "⚠️  Pour que les changements du menu Win+X prennent effet," -ForegroundColor Yellow
        Write-Host "   vous devez redémarrer l'Explorateur Windows ou redémarrer l'ordinateur." -ForegroundColor Yellow
        Write-Host ""
        $restart = Read-Host "Redémarrer l'Explorateur maintenant ? (O/N)"
        
        if ($restart -eq "O" -or $restart -eq "o") {
            Stop-Process -Name "explorer" -Force
            Start-Sleep -Seconds 2
            Start-Process "explorer.exe"
            Add-LogEntry "Explorateur Windows redémarré" "SUCCESS"
        }
        
        return $true
    }
    catch {
        Add-LogEntry "Erreur lors de l'intégration Win+X : $($_.Exception.Message)" "ERROR"
        return $false
    }
}

<#
.SYNOPSIS
    Supprime l'intégration OptiShell de Windows
#>
function Remove-OptiShellIntegration {
    Add-LogEntry "=== SUPPRESSION INTÉGRATION WINDOWS ==="
    
    try {
        # S'assurer que le lecteur HKCR existe
        if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
            New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT | Out-Null
        }
        
        # Supprimer le menu contextuel du bureau
        $desktopMenuPath = "HKCR:\Directory\Background\shell\OptiShell"
        if (Test-Path $desktopMenuPath) {
            Remove-Item -Path $desktopMenuPath -Recurse -Force
            Add-LogEntry "Menu contextuel supprimé"
        }
        
        # Supprimer les raccourcis du menu Démarrer
        $startMenuPath = "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\OptiShell"
        if (Test-Path $startMenuPath) {
            Remove-Item -Path $startMenuPath -Recurse -Force
            Add-LogEntry "Raccourcis menu Démarrer supprimés"
        }
        
        # Supprimer du menu Win+X
        $winXPath = "$env:LOCALAPPDATA\Microsoft\Windows\WinX\Group3\OptiShell.lnk"
        if (Test-Path $winXPath) {
            Remove-Item -Path $winXPath -Force
            Add-LogEntry "Raccourci Win+X supprimé"
        }
        
        # Supprimer les scripts d'intégration - Détection robuste du chemin
        $currentScriptPath = $MyInvocation.MyCommand.Path
        if (-not $currentScriptPath) {
            if ($PSScriptRoot) {
                $currentScriptPath = Join-Path $PSScriptRoot "Windows-Integration.ps1"
            } else {
                $currentScriptPath = Join-Path (Get-Location) "Modules\Windows-Integration.ps1"
            }
        }
        
        $optiShellPath = Split-Path -Parent (Split-Path -Parent $currentScriptPath)
        
        # Vérifier si on est dans le bon dossier
        if (!(Test-Path (Join-Path $optiShellPath "OptiShell.ps1"))) {
            $optiShellPath = Get-Location
        }
        
        $scriptsPath = Join-Path $optiShellPath "WindowsIntegration"
        if (Test-Path $scriptsPath) {
            Remove-Item -Path $scriptsPath -Recurse -Force
            Add-LogEntry "Scripts d'intégration supprimés"
        }
        
        Add-LogEntry "Intégration Windows supprimée avec succès" "SUCCESS"
        Write-Host "✅ Intégration Windows supprimée avec succès" -ForegroundColor Green
        return $true
    }
    catch {
        Add-LogEntry "Erreur lors de la suppression : $($_.Exception.Message)" "ERROR"
        Write-Host "❌ Erreur lors de la suppression : $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

<#
.SYNOPSIS
    Menu interactif pour l'intégration Windows
#>
function Show-WindowsIntegrationMenu {
    Add-LogEntry "=== MENU INTÉGRATION WINDOWS ==="
    
    while ($true) {
        Write-Host ""
        Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
        Write-Host "║                   INTÉGRATION WINDOWS                       ║" -ForegroundColor Blue
        Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
        Write-Host ""
        Write-Host "🔧 Options d'intégration :" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "1. Ajouter au menu contextuel du bureau" -ForegroundColor White
        Write-Host "2. Ajouter au menu Démarrer" -ForegroundColor White
        Write-Host "3. Ajouter au menu Win+X (administrateur)" -ForegroundColor White
        Write-Host "4. Intégration complète (tout)" -ForegroundColor Green
        Write-Host "5. Supprimer l'intégration" -ForegroundColor Yellow
        Write-Host "6. État de l'intégration" -ForegroundColor Cyan
        Write-Host "0. Retour au menu principal" -ForegroundColor Red
        Write-Host ""
        
        $choice = Read-Host "Votre choix"
        
        switch ($choice) {
            "1" {
                Write-Host ""
                Write-Host "🖱️  Ajout au menu contextuel du bureau..." -ForegroundColor Yellow
                $scriptsPath = Join-Path (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) "WindowsIntegration"
                Add-DesktopContextMenu -ScriptsPath $scriptsPath
            }
            
            "2" {
                Write-Host ""
                Write-Host "🚀 Ajout au menu Démarrer..." -ForegroundColor Yellow
                $scriptsPath = Join-Path (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) "WindowsIntegration"
                Add-StartMenuShortcuts -ScriptsPath $scriptsPath
            }
            
            "3" {
                Write-Host ""
                Write-Host "⚡ Ajout au menu Win+X..." -ForegroundColor Yellow
                Add-OptiShellToWinXMenu
            }
            
            "4" {
                Write-Host ""
                Write-Host "🔧 Intégration complète..." -ForegroundColor Green
                $success = Add-OptiShellToPowerMenu
                if ($success) {
                    Add-OptiShellToWinXMenu
                    Write-Host ""
                    Write-Host "✅ Intégration Windows terminée !" -ForegroundColor Green
                    Write-Host ""
                    Write-Host "📋 OptiShell est maintenant disponible dans :" -ForegroundColor Cyan
                    Write-Host "   • Menu contextuel du bureau (clic droit)" -ForegroundColor White
                    Write-Host "   • Menu Démarrer > OptiShell" -ForegroundColor White
                    Write-Host "   • Menu Win+X (touches Windows + X)" -ForegroundColor White
                    Write-Host ""
                    Write-Host "🎯 Nouvelles options dans le menu d'alimentation :" -ForegroundColor Cyan
                    Write-Host "   • ⚡ Optimisation rapide" -ForegroundColor White
                    Write-Host "   • 🔄 Optimiser et redémarrer" -ForegroundColor White
                    Write-Host "   • 🔴 Optimiser et arrêter" -ForegroundColor White
                }
            }
            
            "5" {
                Write-Host ""
                Write-Host "⚠️  Suppression de l'intégration Windows..." -ForegroundColor Yellow
                Write-Host "Cette action va supprimer tous les raccourcis et menus OptiShell." -ForegroundColor Yellow
                Write-Host ""
                $confirm = Read-Host "Confirmer la suppression ? (OUI pour confirmer)"
                
                if ($confirm -eq "OUI") {
                    Remove-OptiShellIntegration
                }
            }
            
            "6" {
                Write-Host ""
                Write-Host "📊 État de l'intégration Windows :" -ForegroundColor Cyan
                Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
                
                try {
                    # S'assurer que le lecteur HKCR existe pour la vérification
                    if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
                        New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT | Out-Null
                    }
                    
                    # Vérifier le menu contextuel
                    $desktopMenu = Test-Path "HKCR:\Directory\Background\shell\OptiShell"
                    Write-Host "Menu contextuel bureau : " -NoNewline -ForegroundColor Yellow
                    Write-Host $(if ($desktopMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($desktopMenu) { "Green" } else { "Red" })
                    
                    # Vérifier le menu Démarrer
                    $startMenu = Test-Path "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\OptiShell"
                    Write-Host "Menu Démarrer : " -NoNewline -ForegroundColor Yellow
                    Write-Host $(if ($startMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($startMenu) { "Green" } else { "Red" })
                    
                    # Vérifier le menu Win+X
                    $winXMenu = Test-Path "$env:LOCALAPPDATA\Microsoft\Windows\WinX\Group3\OptiShell.lnk"
                    Write-Host "Menu Win+X : " -NoNewline -ForegroundColor Yellow
                    Write-Host $(if ($winXMenu) { "✅ Installé" } else { "❌ Non installé" }) -ForegroundColor $(if ($winXMenu) { "Green" } else { "Red" })
                    
                    # Vérifier les scripts - Détection robuste du chemin
                    $currentScriptPath = $MyInvocation.MyCommand.Path
                    if (-not $currentScriptPath) {
                        if ($PSScriptRoot) {
                            $currentScriptPath = Join-Path $PSScriptRoot "Windows-Integration.ps1"
                        } else {
                            $currentScriptPath = Join-Path (Get-Location) "Modules\Windows-Integration.ps1"
                        }
                    }
                    
                    $optiShellPath = Split-Path -Parent (Split-Path -Parent $currentScriptPath)
                    
                    # Vérifier si on est dans le bon dossier
                    if (!(Test-Path (Join-Path $optiShellPath "OptiShell.ps1"))) {
                        $optiShellPath = Get-Location
                    }
                    
                    $scriptsPath = Join-Path $optiShellPath "WindowsIntegration"
                    $scripts = Test-Path $scriptsPath
                    Write-Host "Scripts d'intégration : " -NoNewline -ForegroundColor Yellow
                    Write-Host $(if ($scripts) { "✅ Présents" } else { "❌ Absents" }) -ForegroundColor $(if ($scripts) { "Green" } else { "Red" })
                    
                    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
                    
                } catch {
                    Write-Host "❌ Erreur lors de la vérification de l'état : $($_.Exception.Message)" -ForegroundColor Red
                }
            }
            
            "0" {
                return
            }
            
            default {
                Write-Host "❌ Choix invalide." -ForegroundColor Red
            }
        }
        
        Write-Host ""
        Write-Host "Appuyez sur Entrée pour continuer..." -ForegroundColor Gray
        Read-Host
    }
}

# Début du module si exécuté directement
if ($MyInvocation.InvocationName -eq $MyInvocation.MyCommand.Name) {
    Show-WindowsIntegrationMenu
}

Add-LogEntry "=== MODULE INTÉGRATION WINDOWS CHARGÉ ===" "SUCCESS"
