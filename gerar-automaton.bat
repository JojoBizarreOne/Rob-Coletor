@echo off
title Lupus Automaton - gerador para Windows e Android
echo ==================================================
echo   PROGRAMA: Lupus Automaton (antes, Robos MCI)
echo   GERA: instalador para Windows e APK para Android
echo ==================================================
echo.
cd /d "%~dp0"
rem Baixa as mudancas feitas na nuvem e recomeca este arquivo, que pode ter mudado.
if /i "%~1"=="atualizado" goto atualizado
(
  echo Buscando a versao mais nova no GitHub...
  git switch main && git pull --ff-only origin main
  if errorlevel 1 (
    echo.
    echo FALHOU ao atualizar pelo GitHub. Copie o texto desta janela e mande para o Claude.
    pause
    exit /b 1
  )
  call "%~f0" atualizado
  exit /b
)
:atualizado
rem O codigo fica no repositorio do site. A pasta "montagem" e uma copia limpa da main dele,
rem so para gerar: a pasta de trabalho do site nao e trocada de ramo nem alterada.
set "SITE=%~dp0..\estudio-mci-worker"
set "M=%~dp0montagem"
set "V="
echo Comecou as %TIME:~0,5%. Leva alguns minutos. Nao feche esta janela.
echo Tudo o que esta sendo feito aparece abaixo.

call :gerar
if errorlevel 1 (
  echo.
  echo Lupus Automaton %V% - FALHOU as %TIME:~0,5%. Copie o texto desta janela e mande para o Claude.
  pause
  exit /b 1
)
echo.
echo Lupus Automaton %V% - PRONTO as %TIME:~0,5%.
rem Teste: com SO_GERAR definido, para aqui, sem enviar nem abrir o navegador.
if defined SO_GERAR exit /b 0
call "%~dp0salvar-git.bat" "Lupus Automaton %V% - arquivos da geracao"
echo Abrindo a pagina da release no navegador...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0publicar-release.ps1" -App automaton -Versao %V%
echo.
echo Arraste TODOS os arquivos da pasta: o latest.yml faz o app do Windows se atualizar sozinho.
echo Depois de publicar, avise o Claude: falta o site anunciar a versao %V%.
pause
exit /b 0

:gerar
echo.
echo === 1 de 5: copia limpa do codigo ===
if not exist "%SITE%\.git" (
  echo Nao achei a pasta do site: %SITE%
  exit /b 1
)
git -C "%SITE%" fetch origin main || exit /b 1
git -C "%SITE%" worktree prune
if exist "%M%\.git" (
  git -C "%M%" checkout --force --detach origin/main || exit /b 1
) else (
  git -C "%SITE%" worktree add --force --detach "%M%" origin/main || exit /b 1
)
for /f %%v in ('node -p "require('./montagem/apps/robos-desktop/package.json').version"') do set "V=%%v"
if not defined V exit /b 1
for /f %%v in ('node -p "require('./montagem/apps/robos-android/package.json').version"') do set "VA=%%v"
if not "%V%"=="%VA%" (
  echo As versoes do Windows, %V%, e do Android, %VA%, estao diferentes.
  exit /b 1
)
echo Versao que sera gerada: %V%
title Lupus Automaton %V%
echo.
echo === 2 de 5: conferindo o Java e a assinatura do APK ===
if not defined JAVA_HOME for /d %%D in ("%ProgramFiles%\Android\Android Studio\jbr" "%LOCALAPPDATA%\Programs\Android Studio\jbr" "%USERPROFILE%\.jdks\*17*" "%ProgramFiles%\Java\jdk-17*" "%ProgramFiles%\Microsoft\jdk-17*" "%ProgramFiles%\Eclipse Adoptium\jdk-17*") do if exist "%%~D\bin\java.exe" set "JAVA_HOME=%%~D"
echo JAVA_HOME=%JAVA_HOME%
if defined JAVA_HOME "%JAVA_HOME%\bin\java.exe" -version
rem Sem a chave, o celular de quem ja tem o app recusa a atualizacao.
if not exist "%SITE%\apps\robos-android\android\keystore.properties" (
  echo Falta a configuracao da assinatura do APK na pasta do site.
  exit /b 1
)
copy /y "%SITE%\apps\robos-android\android\keystore.properties" "%M%\apps\robos-android\android\" >nul || exit /b 1
copy /y "%SITE%\apps\robos-android\android\local.properties" "%M%\apps\robos-android\android\" >nul || exit /b 1
echo Assinatura encontrada.
echo.
echo === 3 de 5: instalando os componentes ===
cd /d "%M%\apps\robos-desktop" || exit /b 1
call npm ci || exit /b 1
cd /d "%M%\apps\robos-android" || exit /b 1
call npm ci || exit /b 1
title Lupus Automaton %V%
echo.
echo === 4 de 5: montando o instalador para Windows ===
cd /d "%M%\apps\robos-desktop" || exit /b 1
if exist dist rmdir /s /q dist
call npm run dist
title Lupus Automaton %V%
if not exist dist\latest.yml (
  rem O antivirus as vezes segura o arquivo recem-criado: espera e tenta mais uma vez.
  echo Nova tentativa do instalador em 30 segundos.
  timeout /t 30 /nobreak >nul 2>&1 || ping -n 31 127.0.0.1 >nul
  call npm run dist || exit /b 1
)
title Lupus Automaton %V%
if not exist dist\Robos-MCI-Setup.exe exit /b 1
if not exist dist\Robos-MCI-Setup.exe.blockmap exit /b 1
findstr /b /c:"version: %V%" dist\latest.yml || exit /b 1
echo.
echo === 5 de 5: montando o APK para Android ===
cd /d "%M%\apps\robos-android" || exit /b 1
if exist android\app\build\outputs\apk\release rmdir /s /q android\app\build\outputs\apk\release
call npm run apk || exit /b 1
title Lupus Automaton %V%
if not exist android\app\build\outputs\apk\release\app-release.apk exit /b 1
cd /d "%~dp0"
exit /b 0
