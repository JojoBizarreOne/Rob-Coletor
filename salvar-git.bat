@echo off
rem Faz o commit dos arquivos que o Git ja acompanha e envia a main ao GitHub.
rem Arquivos novos nao entram sozinhos (evita mandar senha, chave ou arquivo grande).
setlocal
cd /d "%~dp0"
echo.
echo === Salvando no GitHub ===
set "RAMO="
for /f %%b in ('git branch --show-current') do set "RAMO=%%b"
if not "%RAMO%"=="main" goto outroramo
git add -u || goto falhou
git diff --cached --quiet && goto enviar
git commit -m "%~1" || goto falhou
:enviar
git pull --rebase origin main || goto conflito
git push origin main || goto falhou
echo Enviado ao GitHub.
echo Arquivos novos que ficaram de fora (se aparecer algum, avise o Claude):
git ls-files --others --exclude-standard
exit /b 0

:outroramo
echo AVISO: a pasta nao esta na main. Nada foi salvo nem enviado.
exit /b 1

:conflito
git rebase --abort >nul 2>nul
:falhou
echo AVISO: nao consegui salvar ou enviar ao GitHub. Copie o texto desta janela e mande para o Claude.
exit /b 1
