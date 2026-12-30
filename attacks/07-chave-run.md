# 07 — Persistência por chave Run

- **Técnica MITRE ATT&CK:** T1547.001 — Boot or Logon Autostart Execution: Registry Run Keys
- **Alvo / execução:** pt-win (192.168.56.20)

## O que foi feito
Criação de um valor de registro em uma chave Run (valor `LabTest`, apontando para `notepad.exe`), simulando persistência que executa um programa a cada logon.

## Resultado medido: DETECTADO
Fonte de detecção: **Sysmon** — evento `13` (Registry value set), registrado como alerta no Wazuh.
