# 05 — PowerShell codificado

- **Técnica MITRE ATT&CK:** T1059.001 — Command and Scripting Interpreter: PowerShell
- **Alvo / execução:** pt-win (192.168.56.20)

## O que foi feito
Execução de um comando PowerShell inofensivo passado em Base64 (parâmetro `-EncodedCommand`), para simular o uso de codificação como forma de ofuscação.

## Resultado medido: PARCIAL
Fonte de detecção: **Sysmon** (evento 1) e as regras padrão do Wazuh para PowerShell.

O Wazuh viu o processo e gerou alertas genéricos ("Windows PowerShell", "A process was created"), mas na configuração padrão **não sinalizou a codificação/ofuscação em si**. A detecção específica do `-EncodedCommand` (e da linha de comando longa em Base64) é uma oportunidade clara de regra própria.
