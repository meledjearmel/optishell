#Requires -Version 5.1

<#
.SYNOPSIS
    Script de correction pour ajouter Add-LogEntry à tous les modules
.DESCRIPTION
    Ajoute la fonction Add-LogEntry locale à tous les modules qui en ont besoin
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "🔧 CORRECTION DES MODULES - AJOUT ADD-LOGENTRY" -ForegroundColor Yellow
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Yellow
Write-Host ""

$modulesPath = "Modules"
$logEntryFunction = @"
# Fonction de logging locale si Add-LogEntry n'est pas disponible
if (-not (Get-Command "Add-LogEntry" -ErrorAction SilentlyContinue)) {
    function Add-LogEntry {
        param(
            [string]`$Message,
            [string]`$Type = "INFO"
        )
        `$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        `$logEntry = "[`$timestamp] [`$Type] `$Message"
        Write-Host `$logEntry -ForegroundColor `$(if (`$Type -eq "ERROR") { "Red" } elseif (`$Type -eq "SUCCESS") { "Green" } else { "White" })
    }
}

"@

# Modules à corriger (ceux qui ont échoué dans le test)
$modulesToFix = @(
    "Clean-UpdateCache.ps1",
    "Optimize-Startup.ps1",
    "Optimize-Services.ps1",
    "Optimize-Memory.ps1",
    "System-Maintenance.ps1",
    "Security-Check.ps1",
    "Get-SystemInfo.ps1",
    "Background-Optimization.ps1",
    "Scheduled-Optimization.ps1",
    "Power-Management.ps1"
)

foreach ($module in $modulesToFix) {
    $modulePath = Join-Path $modulesPath $module
    
    Write-Host "🔄 Correction de $module..." -ForegroundColor Cyan
    
    if (!(Test-Path $modulePath)) {
        Write-Host "   ❌ Fichier introuvable : $modulePath" -ForegroundColor Red
        continue
    }
    
    try {
        # Lire le contenu du module
        $content = Get-Content $modulePath -Raw
        
        # Vérifier si Add-LogEntry est déjà présent
        if ($content -like "*Add-LogEntry*function*") {
            Write-Host "   ✅ Add-LogEntry déjà présent" -ForegroundColor Green
            continue
        }
        
        # Trouver le bon endroit pour insérer la fonction
        $lines = Get-Content $modulePath
        $insertIndex = -1
        
        # Chercher après les commentaires d'en-tête et avant la première fonction
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match "^#>" -or $lines[$i] -match "^\.DESCRIPTION") {
                # Continuer à chercher après les commentaires
                continue
            } elseif ($lines[$i] -match "^#" -and $lines[$i] -notmatch "^#Requires") {
                # Commentaire normal, continuer
                continue
            } elseif ($lines[$i].Trim() -eq "") {
                # Ligne vide, continuer
                continue
            } else {
                # Première ligne de code trouvée
                $insertIndex = $i
                break
            }
        }
        
        if ($insertIndex -eq -1) {
            $insertIndex = $lines.Count
        }
        
        # Insérer la fonction Add-LogEntry
        $newLines = @()
        $newLines += $lines[0..($insertIndex-1)]
        $newLines += $logEntryFunction.Split("`n")
        $newLines += $lines[$insertIndex..($lines.Count-1)]
        
        # Sauvegarder le fichier modifié
        $newLines | Out-File -FilePath $modulePath -Encoding UTF8
        
        Write-Host "   ✅ Add-LogEntry ajouté avec succès" -ForegroundColor Green
    }
    catch {
        Write-Host "   ❌ Erreur lors de la correction : $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Yellow
Write-Host "🎉 CORRECTION TERMINÉE !" -ForegroundColor Green
Write-Host ""
Write-Host "Maintenant, testez à nouveau les modules avec :" -ForegroundColor Cyan
Write-Host ".\Tests\Test-ModuleLoading.ps1" -ForegroundColor White
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Yellow


