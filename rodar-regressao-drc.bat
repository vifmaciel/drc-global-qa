@echo off
REM Regressao completa da API DRC Global (Radar Pet) - 5 colecoes validadas
REM Rodar da pasta onde estao os arquivos .json (Downloads)
REM Gera os 5 arquivos resultado-*-reteste.json na mesma pasta

cd /d C:\Users\Vinni\Downloads

set APIKEY=SUA_CHAVE_DE_TESTE_AQUI
set CLIENTID=cli_my819gtv71ce0d65571c

echo ===== 1/5 Smoke =====
npx newman run postman-drc-api-v1.json --env-var "apiKey=%APIKEY%" --env-var "clientId=%CLIENTID%" --reporters cli,json --reporter-json-export resultado-smoke-reteste.json

echo ===== 2/5 Negativos e Bordas =====
npx newman run postman-drc-api-v1-negativos-bordas-v2.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-negativos-reteste.json

echo ===== 3/5 Parte 3 =====
npx newman run postman-drc-api-v1-parte-3.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-parte-3-reteste.json

echo ===== 4/5 Parte 4 - Mecanicos =====
npx newman run postman-drc-api-v1-parte-4-mecanicos.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-parte-4-reteste.json

echo ===== 5/5 Parte 5 =====
npx newman run postman-drc-api-v1-parte-5-corrigida-v2.json --env-var "apiKey=%APIKEY%" --reporters cli,json --reporter-json-export resultado-parte-5-reteste.json

echo.
echo ===== Regressao concluida. Resultados em resultado-*-reteste.json =====
pause
