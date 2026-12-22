@echo off
setlocal

set "BASE_SOURCE=%~dp0"
set "BASE_COPILOT=%USERPROFILE%\.copilot"
set "BASE_CODEX=%USERPROFILE%\.codex"
set "BASE_CLAUDE=%USERPROFILE%\.claude"
set "SOURCE_FILE=%BASE_SOURCE%RTK-PWSH.md"

call :RemoveJunction "%BASE_COPILOT%" "SKILLS"
call :RemoveJunction "%BASE_CODEX%"   "SKILLS"
call :RemoveJunction "%BASE_CLAUDE%"  "SKILLS"

call :CreateSymlink "%USERPROFILE%\.claude"
call :CreateSymlink "%USERPROFILE%\.codex"
call :CreateSymlink "%USERPROFILE%\.copilot"

echo.
echo Todos os links foram criados.
pause
exit /b


:RemoveJunction
set "BASE=%~1"
set "TARGET=%BASE%\%~2"

if exist "%TARGET%" (
    echo.
    echo ========================================
    echo Removendo: %TARGET%
    rmdir "%TARGET%" 2>nul
    if exist "%TARGET%" (
        rmdir /s /q "%TARGET%"
    )
)

goto :eof


:CreateSymlink
set "BASE=%~1"
set "TARGET=%BASE%\RTK-PWSH.md"

if not exist "%BASE%\" (
    echo.
    echo Pasta nao encontrada, pulando: %BASE%
    goto :eof
)

echo.
echo ========================================
echo Origem : %SOURCE_FILE%
echo Destino: %TARGET%

REM Remove destino existente
if exist "%TARGET%" (
    echo Removendo destino existente...
    del /f /q "%TARGET%" 2>nul
)

REM Cria link simbolico do arquivo
mklink "%TARGET%" "%SOURCE_FILE%"

goto :eof