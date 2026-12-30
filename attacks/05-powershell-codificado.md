# 05 — PowerShell codificado

- **Técnica MITRE ATT&CK:** T1059.001 — Command and Scripting Interpreter: PowerShell
- **Alvo / execução:** pt-win (192.168.56.20)

## O que foi feito
Execução de um comando PowerShell inofensivo passado em Base64 (parâmetro `-EncodedCommand`), para simular o uso de codificação como forma de ofuscação.

## Resultado medido: DETECTADO
Fonte de detecção: **Sysmon** (evento 1) e as regras padrão do Wazuh para PowerShell.

A regra padrão 92057 (nível 12), específica para comando em Base64, disparou 2 vezes na linha de base. Ela só cobre o PowerShell iniciado por outro PowerShell e não reconhece a abreviação `-enc`. A regra própria 100050 cobre esses casos.

## Reteste com as regras próprias (30/12/2026)
Resultado: **DETECTADO**

Horário aproximado (UTC-3): ≈16:22. Derivado da hora em que o ataque foi executado, porque os prints não mostram o horário do alerta.

- **100050** (nível 13), 1 alerta: `PowerShell com comando codificado em Base64, iniciado por C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`

Diferença em relação à linha de base: o reteste usou a abreviação `-enc`, que a regra padrão 92057 não reconhece.
