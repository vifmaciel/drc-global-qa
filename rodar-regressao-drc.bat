@echo off
REM Regressao completa da API DRC Global (Radar Pet) - reteste CT-29 + 5 colecoes validadas
REM Rodar da pasta onde estao os arquivos .json (Downloads)
REM Gera os 6 arquivos resultado-*-reteste.json na mesma pasta

cd /d C:\Users\Vinni\Downloads

set APIKEY=SUA_CHAVE_DE_TESTE_AQUI
set CLIENTID=cli_my819gtv71ce0d65571c

echo ===== 0/6 Reteste CT-29 - bloqueio por profissional =====
npx newman run postman-drc-api-v1-reteste-ct29.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-reteste-ct29.json

echo ===== 1/6 Smoke =====
npx newman run postman-drc-api-v1.json --env-var "apiKey=%APIKEY%" --env-var "clientId=%CLIENTID%" --reporters cli,json --reporter-json-export resultado-smoke-reteste.json

echo ===== 2/6 Negativos e Bordas =====
npx newman run postman-drc-api-v1-negativos-bordas-v2.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-negativos-reteste.json

echo ===== 3/6 Parte 3 =====
npx newman run postman-drc-api-v1-parte-3.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-parte-3-reteste.json

echo ===== 4/6 Parte 4 - Mecanicos =====
npx newman run postman-drc-api-v1-parte-4-mecanicos.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-parte-4-reteste.json

echo ===== 5/6 Parte 5 =====
npx newman run postman-drc-api-v1-parte-5-corrigida-v2.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-parte-5-reteste.json

echo.
echo ===== Regressao concluida. Resultados em resultado-*-reteste.json =====
pause
