# 08 — Tarefa agendada

- **Técnica MITRE ATT&CK:** T1053.005 — Scheduled Task/Job: Scheduled Task
- **Alvo / execução:** pt-win (192.168.56.20)
- **Ferramenta:** `schtasks` (tarefa `LabTest`)

## O que foi feito
Criação de uma tarefa agendada na máquina vítima.

## Resultado medido: DETECTADO
Fonte de detecção: **Windows Security** — evento `4698` (tarefa agendada criada), registrado como alerta no Wazuh (5 ocorrências). O Sysmon (evento 1) também registrou a criação do processo associado.
