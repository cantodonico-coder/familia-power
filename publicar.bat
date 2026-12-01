@echo off
chcp 65001 >nul
title Publicar Família Power
cd /d "%~dp0"

echo ==========================================
echo    Publicar Família Power no GitHub
echo ==========================================
echo.

where git >nul 2>nul
if errorlevel 1 (
  echo [ERRO] O Git não está instalado ou não está no PATH.
  echo Instale em https://git-scm.com e rode de novo.
  goto fim
)

if not exist ".git" (
  echo [ERRO] Esta pasta não é um repositório Git.
  echo Deixe o publicar.bat dentro da pasta familia-power.
  goto fim
)

if exist ".git\rebase-merge" goto retomar
if exist ".git\rebase-apply" goto retomar
goto normal

:retomar
echo Uma publicacao anterior parou no meio. Terminando agora...
findstr /m /c:"<<<<<<<" js\*.js sw.js style.css index.html >nul 2>nul
if not errorlevel 1 (
  echo [ERRO] Ainda ha arquivos com conflito. Me mande um print.
  goto fim
)
git add -A || goto erro
git -c core.editor=true rebase --continue || goto erro
echo Enviando para o GitHub...
git push origin main || goto erro
goto ok

:normal
echo Arquivos alterados:
git status --short
echo.

git diff --quiet && git diff --cached --quiet
if not errorlevel 1 (
  git ls-files --others --exclude-standard | findstr . >nul
  if errorlevel 1 (
    echo Nada para publicar. Tudo já está no GitHub.
    goto fim
  )
)

set "MSG="
set /p "MSG=Descreva a mudança (Enter = Atualização do app): "
if "%MSG%"=="" set "MSG=Atualização do app"

echo.
echo [1/4] Preparando arquivos...
git add -A || goto erro

echo [2/4] Salvando versão...
git commit -m "%MSG%" || goto erro

echo [3/4] Baixando mudanças do GitHub...
git pull --rebase origin main || goto erro

echo [4/4] Enviando para o GitHub...
git push origin main || goto erro

:ok
echo.
echo ==========================================
echo  PUBLICADO! O site atualiza em 1 a 2 min:
echo  https://cantodonico-coder.github.io/familia-power/
echo  Depois feche e abra o app nos aparelhos.
echo ==========================================
goto fim

:erro
echo.
echo [ERRO] Algo deu errado no passo acima. Leia a mensagem e me mande um print.

:fim
echo.
pause
