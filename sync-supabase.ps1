#!/usr/bin/env pwsh

# Script de Sincronização Automática Supabase + GitHub
# Use: pwsh sync-supabase.ps1
# Para parar: Ctrl+C

$SyncInterval = 300  # 5 minutos
$SupabaseDir = "supabase"
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "🔄 Sincronização Automática Supabase iniciada..." -ForegroundColor Green
Write-Host "📁 Monitorando: $SupabaseDir/" -ForegroundColor Cyan
Write-Host "⏱️  Intervalo: $SyncInterval segundos" -ForegroundColor Yellow
Write-Host "⚠️  Pressione Ctrl+C para parar" -ForegroundColor Red
Write-Host ""

while ($true) {
    try {
        Push-Location $ProjectRoot
        
        # Verificar mudanças
        $status = git status --porcelain -- $SupabaseDir
        
        if ($status) {
            Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] 📝 Mudanças detectadas!" -ForegroundColor Yellow
            
            # Adicionar e fazer commit
            git add "$SupabaseDir/"
            $timestamp = Get-Date -Format 'dd/MM/yyyy HH:mm:ss'
            git commit -m "🔄 Sincronização automática Supabase [$timestamp]"
            
            # Fazer push
            git push origin principal
            
            Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ✅ Sincronizado com sucesso!" -ForegroundColor Green
        }
        else {
            Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ✓ Sem mudanças" -ForegroundColor Gray
        }
        
        Pop-Location
    }
    catch {
        Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ❌ Erro: $_" -ForegroundColor Red
    }
    
    # Aguardar próximo ciclo
    Start-Sleep -Seconds $SyncInterval
}
