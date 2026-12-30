# 07 — Persistência por chave Run

- **Técnica MITRE ATT&CK:** T1547.001 — Boot or Logon Autostart Execution: Registry Run Keys
- **Alvo / execução:** pt-win (192.168.56.20)

## O que foi feito
Criação de um valor de registro em uma chave Run (valor `LabTest`, apontando para `notepad.exe`), simulando persistência que executa um programa a cada logon.

## Resultado medido: DETECTADO
Fonte de detecção: **Sysmon** — evento `13` (Registry value set). A regra padrão 92302 (nível 6), para gravação feita pelo `reg.exe`, disparou 1 vez.

## Reteste com as regras próprias (30/12/2026)
Resultado: **DETECTADO**

Horário dos alertas (UTC-3): 16:24:19 (regra 100071).

- **100071** (nível 10), 1 alerta: `Persistência: C:\Windows\system32\reg.exe gravou notepad.exe na chave Run`

A 100070 (nível 5) também gerou 1 alerta, mas para outro evento: o `sihost.exe`, do próprio Windows, gravou `StartupTNotiLabTest2` em `RunNotification`. Não é a chave Run, então não conta como detecção.
