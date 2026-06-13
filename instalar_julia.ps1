# -------------------------------------------------------------------
# Script PowerShell para Instalação Automatizada do Julia e Pacotes
# -------------------------------------------------------------------

# Forçar a saída a usar UTF8 para evitar caracteres estranhos no console
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "============== INICIANDO INSTALAÇÃO DO JULIA ==============" -ForegroundColor Cyan

# 1. Baixar e instalar o Julia usando o Winget
Write-Host "[1/3] Baixando e instalando o Julia via Winget..." -ForegroundColor Yellow
winget install --id JuliaLang.Julia --exact --silent --accept-source-agreements --accept-package-agreements

if ($LASTEXITCODE -ne 0) {
    Write-Host "Julia já pode estar instalado ou o instalador retornou um aviso. Tentando atualizar..." -ForegroundColor Yellow
    winget upgrade --id JuliaLang.Julia --silent
}

# 2. Recarregar as variáveis de ambiente (Linha unificada para evitar erros de sintaxe com a crase)
Write-Host "[2/3] Atualizando variáveis de ambiente..." -ForegroundColor Yellow
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Verificar se o comando Julia está disponível
if (Get-Command julia -ErrorAction SilentlyContinue) {
    $version = & julia --version
    Write-Host "Julia detectado com sucesso: $version" -ForegroundColor Green
} else {
    Write-Host "Aviso: O comando 'julia' não foi encontrado no PATH atual." -ForegroundColor Magenta
    Write-Host "Tentando localizar o executável dinamicamente..." -ForegroundColor Magenta

    # Busca o julia.exe dentro do diretório padrão do usuário
    $juliaPath = Get-ChildItem "$env:LOCALAPPDATA\Programs\" -Filter julia.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

    if ($juliaPath) {
        # Define o alias como Global para persistir na sessão atual do usuário
        Set-Alias -Name julia -Value $juliaPath.FullName -Scope Global
        Write-Host "Julia encontrado em: $($juliaPath.FullName)" -ForegroundColor Green
    } else {
        Write-Host "Não foi possível localizar o Julia no computador." -ForegroundColor Red
        Write-Host "Por favor, reinicie o PowerShell e execute o script novamente." -ForegroundColor Red
        Read-Host "`nPressione ENTER para fechar esta janela"
        Exit
    }
}

# 3. Instalar os pacotes Julia
Write-Host "[3/3] Instalando os pacotes (Plots, CSV, DataFrames)." -ForegroundColor Yellow
Write-Host "Isso pode levar alguns minutos devido à pré-compilação automática..." -ForegroundColor Yellow

# Comando limpo enviado direto para o interpretador do Julia
$juliaCmd = 'using Pkg; Pkg.add(["Plots","CSV","DataFrames"])'
julia -e $juliaCmd

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "============== PROCESSO CONCLUÍDO COM SUCESSO ==============" -ForegroundColor Green
    Write-Host "Julia e os pacotes foram instalados e pré-compilados com sucesso!" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "Ocorreu um erro durante a instalação ou pré-compilação dos pacotes." -ForegroundColor Red
}

Read-Host "`nPressione ENTER para fechar esta janela"