@echo off
REM Regressao completa da API DRC Global (Radar Pet) - reteste CT-29 + 5 colecoes validadas
REM Gera os 6 arquivos resultado-*-reteste.json numa pasta com data e hora, e abre a pasta no final
REM Rodar da pasta onde estao os arquivos .json (Downloads)
REM IMPORTANTE: usar CALL antes do npx - sem ele o .bat morre no primeiro comando e os outros 5 nao rodam

cd /d C:\Users\Vinni\Downloads

set APIKEY=SUA_CHAVE_DE_TESTE_AQUI
set CLIENTID=cli_my819gtv71ce0d65571c

for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd-HHmm"') do set stamp=%%I
set OUTDIR=resultados-drc-%stamp%
mkdir "%OUTDIR%" 2>nul

echo ===== 0/6 Reteste CT-29 - bloqueio por profissional =====
call npx newman run postman-drc-api-v1-reteste-ct29.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export "%OUTDIR%\resultado-reteste-ct29.json"

echo ===== 1/6 Smoke =====
call npx newman run postman-drc-api-v1.json --env-var "apiKey=%APIKEY%" --env-var "clientId=%CLIENTID%" --reporters cli,json --reporter-json-export "%OUTDIR%\resultado-smoke-reteste.json"

echo ===== 2/6 Negativos e Bordas =====
call npx newman run postman-drc-api-v1-negativos-bordas-v2.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export "%OUTDIR%\resultado-negativos-reteste.json"

echo ===== 3/6 Parte 3 =====
call npx newman run postman-drc-api-v1-parte-3.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export "%OUTDIR%\resultado-parte-3-reteste.json"

echo ===== 4/6 Parte 4 - Mecanicos =====
call npx newman run postman-drc-api-v1-parte-4-mecanicos.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export "%OUTDIR%\resultado-parte-4-reteste.json"

echo ===== 5/6 Parte 5 =====
call npx newman run postman-drc-api-v1-parte-5-corrigida-v2.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export "%OUTDIR%\resultado-parte-5-reteste.json"

echo.
echo ===== Regressao concluida. Resultados em %OUTDIR% =====
explorer "%OUTDIR%"
pause
