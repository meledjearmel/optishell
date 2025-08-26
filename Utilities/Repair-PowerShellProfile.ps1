#Requires -Version 5.1

<#
.SYNOPSIS
    Script de réparation du profil PowerShell
.DESCRIPTION
    Répare les erreurs de syntaxe dans le profil PowerShell causées par une désinstallation incorrecte
.AUTHOR
    Expert Windows PowerShell
.VERSION
    1.0
#>

Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║              RÉPARATION PROFIL POWERSHELL                   ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

$profilePath = $PROFILE.CurrentUserAllHosts

Write-Host "🔍 Vérification du profil PowerShell..." -ForegroundColor Yellow
Write-Host "   Chemin : $profilePath" -ForegroundColor Gray
Write-Host ""

if (!(Test-Path $profilePath)) {
    Write-Host "ℹ️  Aucun profil PowerShell trouvé. Création d'un profil minimal..." -ForegroundColor Cyan
    
    # Créer le répertoire si nécessaire
    $profileDir = Split-Path -Parent $profilePath
    if (!(Test-Path $profileDir)) {
        New-Item -Path $profileDir -ItemType Directory -Force | Out-Null
    }
    
    # Créer un profil minimal
    "# Profil PowerShell - Créé par OptiShell Repair" | Out-File -FilePath $profilePath -Encoding UTF8
    Write-Host "✅ Profil PowerShell créé avec succès" -ForegroundColor Green
    exit 0
}

try {
    # Lire le contenu actuel
    $content = Get-Content $profilePath -Raw
    Write-Host "📄 Contenu actuel du profil :" -ForegroundColor Cyan
    Write-Host $content -ForegroundColor Gray
    Write-Host ""
    
    # Vérifier les erreurs de syntaxe communes
    $hasErrors = $false
    $errorMessages = @()
    
    # Vérification des accolades orphelines
    $openBraces = ($content -split '' | Where-Object { $_ -eq '{' }).Count
    $closeBraces = ($content -split '' | Where-Object { $_ -eq '}' }).Count
    
    if ($closeBraces -gt $openBraces) {
        $hasErrors = $true
        $errorMessages += "Accolades fermantes orphelines détectées"
    }
    
    # Vérification d'autres erreurs communes
    if ($content -match '^\s*}\s*$') {
        $hasErrors = $true
        $errorMessages += "Accolade fermante isolée en début de ligne"
    }
    
    if ($hasErrors) {
        Write-Host "⚠️  Erreurs détectées dans le profil :" -ForegroundColor Red
        foreach ($error in $errorMessages) {
            Write-Host "   • $error" -ForegroundColor Yellow
        }
        Write-Host ""
        
        # Créer une sauvegarde
        $backupPath = "$profilePath.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item $profilePath $backupPath
        Write-Host "💾 Sauvegarde créée : $backupPath" -ForegroundColor Cyan
        
        # Nettoyer le contenu
        Write-Host "🔧 Réparation en cours..." -ForegroundColor Yellow
        
        $cleanedContent = $content
        
        # Supprimer les accolades orphelines
        $cleanedContent = $cleanedContent -replace '^\s*}\s*$', ''
        
        # Supprimer les lignes vides multiples
        $cleanedContent = $cleanedContent -replace '\n\s*\n\s*\n+', "`n`n"
        $cleanedContent = $cleanedContent.Trim()
        
        # Si le contenu est vide, créer un profil minimal
        if ([string]::IsNullOrWhiteSpace($cleanedContent)) {
            $cleanedContent = "# Profil PowerShell - Réparé par OptiShell Repair"
        }
        
        # Sauvegarder le profil réparé
        $cleanedContent | Out-File -FilePath $profilePath -Encoding UTF8 -NoNewline
        
        Write-Host "✅ Profil PowerShell réparé avec succès" -ForegroundColor Green
        Write-Host ""
        Write-Host "📄 Nouveau contenu :" -ForegroundColor Cyan
        Write-Host $cleanedContent -ForegroundColor Gray
    } else {
        Write-Host "✅ Aucune erreur détectée dans le profil PowerShell" -ForegroundColor Green
    }
    
} catch {
    Write-Host "❌ Erreur lors de la réparation : $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "🔧 Solution manuelle :" -ForegroundColor Yellow
    Write-Host "   1. Ouvrez : $profilePath" -ForegroundColor White
    Write-Host "   2. Supprimez les accolades orphelines (}) au début des lignes" -ForegroundColor White
    Write-Host "   3. Sauvegardez le fichier" -ForegroundColor White
}

Write-Host ""
Write-Host "🚀 Redémarrez PowerShell pour que les changements prennent effet" -ForegroundColor Green
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Blue
