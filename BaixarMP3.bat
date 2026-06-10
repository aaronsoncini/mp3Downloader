@echo off
chcp 65001 > nul
title Baixador de Audios do YouTube (yt-dlp)

:: Forca o script a rodar na pasta onde ele esta guardado
cd /d "%~dp0"

echo =======================================================
echo        BAIXADOR DE AUDIOS DO YOUTUBE (MP3)
echo =======================================================
echo.

:: -------------------------------------------------------
:: VERIFICACAO E INSTALACAO DO yt-dlp
:: -------------------------------------------------------
where yt-dlp >nul 2>nul
if %errorlevel% neq 0 (
    echo [AVISO] yt-dlp nao encontrado. Tentando instalar via winget...
    echo.
    winget install --id yt-dlp.yt-dlp -e --accept-source-agreements --accept-package-agreements
    if %errorlevel% neq 0 (
        echo.
        echo [ERRO] Falha ao instalar yt-dlp automaticamente.
        echo Execute o script como Administrador e tente novamente.
        pause
        exit /b
    )
    echo [SUCESSO] yt-dlp instalado com sucesso!
    echo.
    :: Atualiza o PATH da sessao atual apos instalacao via winget
    for /f "tokens=2*" %%A in ('reg query "HKCU\Environment" /v PATH 2^>nul') do set "USERPATH=%%B"
    for /f "tokens=2*" %%A in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v PATH 2^>nul') do set "SYSPATH=%%B"
    set "PATH=%SYSPATH%;%USERPATH%"
)

:: -------------------------------------------------------
:: VERIFICACAO E INSTALACAO DO ffmpeg
:: -------------------------------------------------------
where ffmpeg >nul 2>nul
if %errorlevel% neq 0 (
    echo [AVISO] ffmpeg nao encontrado. Tentando instalar via winget...
    echo.
    winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
    if %errorlevel% neq 0 (
        echo.
        echo [ERRO] Falha ao instalar ffmpeg automaticamente.
        echo Execute o script como Administrador e tente novamente.
        pause
        exit /b
    )
    echo [SUCESSO] ffmpeg instalado com sucesso!
    echo.
    :: Atualiza o PATH da sessao atual apos instalacao via winget
    for /f "tokens=2*" %%A in ('reg query "HKCU\Environment" /v PATH 2^>nul') do set "USERPATH=%%B"
    for /f "tokens=2*" %%A in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v PATH 2^>nul') do set "SYSPATH=%%B"
    set "PATH=%SYSPATH%;%USERPATH%"
)

:: Confirmacao final de que as ferramentas estao disponiveis
where yt-dlp >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERRO] yt-dlp ainda nao foi encontrado no PATH.
    echo Feche este script, abra um novo Prompt de Comando e execute novamente.
    pause
    exit /b
)
where ffmpeg >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERRO] ffmpeg ainda nao foi encontrado no PATH.
    echo Feche este script, abra um novo Prompt de Comando e execute novamente.
    pause
    exit /b
)

echo [OK] Todas as ferramentas estao prontas.
echo.

:: -------------------------------------------------------
:: LOOP DE DOWNLOAD
:: -------------------------------------------------------
:inicio
echo -------------------------------------------------------
echo O audio MP3 sera salvo nesta mesma pasta:
echo %~dp0
echo -------------------------------------------------------
echo.

set "link="
set /p "link=Cole o link do video e pressione ENTER: "

if "%link%"=="" (
    echo [ERRO] Nenhum link informado. Tente novamente.
    echo.
    goto inicio
)

echo.
echo [PROCESSANDO] Baixando e convertendo para MP3...
echo.
yt-dlp -x --audio-format mp3 --audio-quality 0 -o "%~dp0%%(title)s.%%(ext)s" "%link%"

if %errorlevel%==0 (
    echo.
    echo [SUCESSO] Download concluido! Arquivo salvo em: %~dp0
) else (
    echo.
    echo [ERRO] Falha no download. Verifique o link e tente novamente.
)

echo.
echo -------------------------------------------------------
echo 1. Baixar outro audio
echo 2. Sair
echo -------------------------------------------------------
set "opcao="
set /p "opcao=Escolha (1 ou 2): "

if "%opcao%"=="1" (
    cls
    goto inicio
)

echo.
echo Ate mais!
timeout /t 2 >nul
exit
