# ============================================================
# LIMPEZA TOTAL DO WINDOWS 10 + REINICIALIZACAO
# Salve este arquivo em: C:\Scripts\limpeza_total.ps1
# Execute como ADMINISTRADOR
#   (botao direito > Executar com o PowerShell > como administrador)
# Caso o duplo-clique nao funcione, rode primeiro:
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
# ============================================================

# --- Verifica se esta rodando como administrador ---
$isAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
    ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "Solicitando elevacao de privilegios (UAC)..." -ForegroundColor Yellow

    # URL fixa do script neste repositorio (necessaria pois quando executado
    # via "irm ... | iex" nao existe um arquivo .ps1 real em disco para reabrir)
    $scriptUrl = "https://raw.githubusercontent.com/HelzadyDev/pc-cleanup/main/clean/CleanWin10.ps1"
    $scriptPath = $MyInvocation.MyCommand.Path

    try {
        # Se o script foi executado a partir de um arquivo real (.ps1 salvo em disco),
        # reaproveita esse arquivo. Caso contrario (rodado via irm | iex), baixa uma
        # copia temporaria para poder reabrir com -File.
        if ([string]::IsNullOrEmpty($scriptPath)) {
            $tempScript = Join-Path $env:TEMP "CleanWin10.ps1"
            Invoke-RestMethod -Uri $scriptUrl -OutFile $tempScript
            $scriptPath = $tempScript
        }

        Start-Process powershell -ArgumentList "-NoExit -NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`"" -Verb RunAs
    } catch {
        Write-Host "ERRO: A elevacao foi cancelada ou falhou." -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
        Pause
    }
    exit
    
}

try {

Write-Host "============================================================"
Write-Host "  LIMPEZA TOTAL DO SISTEMA - WINDOWS 10" -ForegroundColor Cyan
Write-Host "============================================================"
Write-Host ""
Write-Host "Este script ira:"
Write-Host " - Limpar arquivos temporarios"
Write-Host " - Esvaziar a Lixeira"
Write-Host " - Limpar cache do Windows Update"
Write-Host " - Limpar cache DNS"
Write-Host " - Limpar cache de miniaturas e prefetch"
Write-Host " - Limpar logs de eventos e de erro"
Write-Host " - Desativar hibernacao/Fast Startup"
Write-Host " - Reiniciar o PC ao final"
Write-Host ""

$confirm = Read-Host "Deseja continuar? (S/N)"
if ($confirm -ne "S" -and $confirm -ne "s") {
    Write-Host "Operacao cancelada."
    Pause
    exit
}

# ------------------------------------------------------------
# Funcao auxiliar: roda uma etapa em segundo plano e mostra
# duas barras de progresso: geral (todas as etapas) e da etapa atual
# ------------------------------------------------------------
function Run-Step {
    param(
        [int]$Index,
        [int]$Total,
        [string]$Name,
        [scriptblock]$Action
    )

    $overallPercent = [int]((($Index - 1) / $Total) * 100)
    Write-Progress -Id 1 -Activity "Limpeza total do sistema" `
        -Status "Progresso geral: $overallPercent% concluido" `
        -PercentComplete $overallPercent

    Write-Progress -Id 2 -ParentId 1 -Activity "Etapa $Index de $Total" `
        -Status $Name -PercentComplete 0

    $job = Start-Job -ScriptBlock $Action

    $stepPercent = 0
    while ($job.State -eq "Running") {
        Start-Sleep -Milliseconds 300
        if ($stepPercent -lt 90) { $stepPercent += 5 }
        Write-Progress -Id 2 -ParentId 1 -Activity "Etapa $Index de $Total" `
            -Status $Name -PercentComplete $stepPercent
    }

    Receive-Job -Job $job -ErrorAction SilentlyContinue | Out-Null
    Remove-Job -Job $job -Force

    Write-Progress -Id 2 -ParentId 1 -Activity "Etapa $Index de $Total" `
        -Status $Name -PercentComplete 100
    Start-Sleep -Milliseconds 150

    Write-Host ("[{0}/{1}] {2}" -f $Index, $Total, $Name) -ForegroundColor Green
}

# ------------------------------------------------------------
# Lista de etapas
# ------------------------------------------------------------
$steps = @(
    @{ Name = "Limpando arquivos temporarios do usuario"; Action = {
        Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
    }},
    @{ Name = "Limpando arquivos temporarios do sistema"; Action = {
        Remove-Item "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
    }},
    @{ Name = "Esvaziando a Lixeira (todos os drives)"; Action = {
        Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    }},
    @{ Name = "Limpando cache do Windows Update"; Action = {
        Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
        Remove-Item "C:\Windows\SoftwareDistribution\*" -Recurse -Force -ErrorAction SilentlyContinue
        Start-Service -Name wuauserv -ErrorAction SilentlyContinue
    }},
    @{ Name = "Limpando cache DNS"; Action = {
        Clear-DnsClientCache
    }},
    @{ Name = "Limpando cache de miniaturas"; Action = {
        Remove-Item "$env:LOCALAPPDATA\Microsoft\Windows\Explorer\thumbcache_*.db" -Force -ErrorAction SilentlyContinue
    }},
    @{ Name = "Limpando arquivos de prefetch"; Action = {
        Remove-Item "C:\Windows\Prefetch\*" -Recurse -Force -ErrorAction SilentlyContinue
    }},
    @{ Name = "Limpando logs de erro do sistema (CBS)"; Action = {
        Remove-Item "C:\Windows\Logs\CBS\*" -Recurse -Force -ErrorAction SilentlyContinue
    }},
    @{ Name = "Limpando historico do Visualizador de Eventos"; Action = {
        Get-WinEvent -ListLog * -ErrorAction SilentlyContinue | ForEach-Object {
            try { wevtutil.exe cl $_.LogName } catch {}
        }
    }},
    @{ Name = "Executando Limpeza de Disco"; Action = {
        Start-Process cleanmgr.exe -ArgumentList "/sagerun:1" -Wait -ErrorAction SilentlyContinue
    }},
    @{ Name = "Desativando hibernacao e Fast Startup"; Action = {
        powercfg /hibernate off
    }},
    @{ Name = "Verificando arquivos do sistema (sfc /scannow)"; Action = {
        sfc /scannow
    }}
)

$total = $steps.Count
for ($i = 0; $i -lt $total; $i++) {
    Run-Step -Index ($i + 1) -Total $total -Name $steps[$i].Name -Action $steps[$i].Action
}

Write-Progress -Id 1 -Activity "Limpeza total do sistema" -Completed
Write-Progress -Id 2 -Activity "Etapa" -Completed

Write-Host ""
Write-Host "============================================================"
Write-Host "  LIMPEZA CONCLUIDA! (100%)" -ForegroundColor Green
Write-Host "============================================================"
Write-Host ""

# Verifica se ha reinicializacao pendente por causa do Windows Update
$rebootPending = Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired"
if ($rebootPending) {
    Write-Host "AVISO: Existe uma reinicializacao pendente por causa do Windows Update." -ForegroundColor Yellow
    Write-Host ""
}

$reiniciar = Read-Host "Reiniciar o PC agora? (S/N)"
if ($reiniciar -eq "S" -or $reiniciar -eq "s") {
    Write-Host "O PC sera reiniciado em 5 segundos..."
    Restart-Computer -Force -Delay 5
} else {
    Write-Host "Reinicializacao cancelada. Voce pode reiniciar manualmente quando quiser."
    Pause
}

} catch {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host "  OCORREU UM ERRO INESPERADO" -ForegroundColor Red
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    Write-Host "Linha: $($_.InvocationInfo.ScriptLineNumber)" -ForegroundColor Red
    Pause
}