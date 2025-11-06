@echo off
:: Define o diretório base para todas as operações
set "BASE_DIR=C:\GestorArquivos"

:: =================================================================
:: 🚀 Inicialização e Estrutura de Diretórios
:: =================================================================
call :CRIAR_ESTRUTURA
if errorlevel 1 goto FIM

:: =================================================================
:: 📄 Criação de Arquivos de Documentos
:: =================================================================
call :CRIAR_DOCUMENTOS
if errorlevel 1 goto FIM

:: =================================================================
:: 📝 Geração do Log de Operações
:: =================================================================
call :GERAR_LOG "Verificação de Sistema"

:: =================================================================
:: 💾 Execução do Backup
:: =================================================================
call :FAZER_BACKUP
if errorlevel 1 goto FIM

:: =================================================================
:: ✅ Relatório Final
:: =================================================================
call :RELATORIO_FINAL 3 5
goto FIM

:: =================================================================
:: Funções (Rótulos)
:: =================================================================

:CRIAR_ESTRUTURA
setlocal
echo ============================================
echo :: Criação de Pastas ::
echo ============================================
echo Criando diretório base: %BASE_DIR%
if not exist "%BASE_DIR%" mkdir "%BASE_DIR%" || (
    echo ERRO: Falha ao criar diretório base %BASE_DIR%
    exit /b 1
)

:: Cria as subpastas
set "PASTA_DOCS=%BASE_DIR%\Documentos"
set "PASTA_LOGS=%BASE_DIR%\Logs"
set "PASTA_BACKUPS=%BASE_DIR%\Backups"

echo Criando %PASTA_DOCS%
if not exist "%PASTA_DOCS%" mkdir "%PASTA_DOCS%" || (
    echo ERRO: Falha ao criar %PASTA_DOCS%
    exit /b 1
)
echo Criando %PASTA_LOGS%
if not exist "%PASTA_LOGS%" mkdir "%PASTA_LOGS%" || (
    echo ERRO: Falha ao criar %PASTA_LOGS%
    exit /b 1
)
echo Criando %PASTA_BACKUPS%
if not exist "%PASTA_BACKUPS%" mkdir "%PASTA_BACKUPS%" || (
    echo ERRO: Falha ao criar %PASTA_BACKUPS%
    exit /b 1
)

pause
endlocal
exit /b 0

:CRIAR_DOCUMENTOS
setlocal
echo ============================================
echo :: Criação de Arquivos ::
echo ============================================
set "PASTA_DOCS=%BASE_DIR%\Documentos"

echo Aqui entra o relatorio de uso >> "%PASTA_DOCS%\relatorio.txt"
echo Aqui fica os dado de login >> "%PASTA_DOCS%\dados.csv"
echo Aqui fica a configuraco de login >> "%PASTA_DOCS%\config.in"

echo Arquivos de documentos criados em: %PASTA_DOCS%
pause
endlocal
exit /b 0

:GERAR_LOG
setlocal
title Registro de Operações
set "OPERACAO=%~1"
set "LOG_FILE=%BASE_DIR%\Logs\logderegistro.txt"

echo ============================================
echo :: Geração do Arquivo Log ::
echo ============================================
echo Executando %OPERACAO%...
timeout /t 2 >nul

:: Simula sucesso (errorlevel 0) para a operação
set /a errorlevel=0
if %errorlevel%==0 (
    set "STATUS=SUCESSO"
) else (
    set "STATUS=FALHA (código %errorlevel%)"
)

:: Registra o log no arquivo
echo [%date% - %time%] Operação: %OPERACAO% - Resultado: %STATUS% >> "%LOG_FILE%"

echo Operacao: %OPERACAO%
echo Resultado: %STATUS%
echo Log salvo em: %LOG_FILE%
echo ============================================
pause
endlocal
exit /b 0

:FAZER_BACKUP
setlocal
title Backup de Arquivos
set "ORIGEM=%BASE_DIR%\Documentos"
set "DESTINO=%BASE_DIR%\Backups"
set "LOG_BACKUP=%DESTINO%\log_backup.txt"

echo ============================================
echo :: Fazendo o Backup com Robocopy ::
echo ============================================
echo   Iniciando Backup com Robocopy...
echo   Origem: %ORIGEM%
echo   Destino: %DESTINO%
echo   Log: %LOG_BACKUP%
echo ============================================

:: Robocopy: /E (Inclui subdiretórios, incluindo vazios) /COPYALL (Copia tudo, incluindo atributos, carimbos de data/hora, etc.) /R:2 (2 Repetições em falhas) /W:2 (Espera 2 segundos em falhas)
robocopy "%ORIGEM%" "%DESTINO%" /E /COPYALL /R:2 /W:2 /LOG:"%LOG_BACKUP%" >nul

if errorlevel 8 (
    echo ERRO CRÍTICO: Robocopy retornou código de erro >= 8. O backup pode ter falhado.
    exit /b 1
) else (
    echo ============================================
    echo   Backup concluído!
    echo   Verifique o log em "%LOG_BACKUP%"
    echo ============================================
)
pause
endlocal
exit /b 0

:RELATORIO_FINAL
setlocal
set "TOTAL_ARQUIVOS=%~1"
set "TOTAL_PASTAS=%~2"
set "ARQUIVO_RELATORIO=%BASE_DIR%\resumo_execucao.txt"

echo ============================================
echo :: Resultado Final - Relatório de Execução ::
echo ============================================

(
    echo Relatório de Execução
    echo ----------------------
    echo Total de Arquivos Criados: %TOTAL_ARQUIVOS%
    echo Total de Pastas Criadas: %TOTAL_PASTAS%
    echo Data/Hora do Backup: %date% %time%
    echo Diretório Base: %BASE_DIR%
) > "%ARQUIVO_RELATORIO%"

echo.
echo Relatório '%ARQUIVO_RELATORIO%' gerado com sucesso.
echo.

endlocal
pause
exit /b 0

:FIM
echo ============================================
echo Execução do Script Concluída.
echo ============================================
exit