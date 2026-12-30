# lab-purple-team

Laboratório purple team isolado para emular técnicas MITRE ATT&CK contra um Windows e medir a cobertura de detecção com Wazuh, Suricata e Sysmon.

## Arquitetura

```mermaid
flowchart LR
    kali["pt-kali<br/>192.168.56.30<br/>atacante"] -->|ataques| win
    win["pt-win<br/>192.168.56.20<br/>vítima<br/>Sysmon + agente Wazuh + Defender"] -->|eventos| wazuh
    kali -.->|tráfego inspecionado| wazuh
    wazuh["pt-wazuh<br/>192.168.56.10<br/>Wazuh (all-in-one) + Suricata"]
```

Rede host-only isolada. A pt-win envia eventos do Windows, do Sysmon e do Defender ao Wazuh pelo agente; o Suricata na pt-wazuh inspeciona o tráfego e entrega os alertas ao Wazuh via `eve.json`.

## Matriz de detecção — linha de base (configuração padrão, sem regras próprias)

| # | Técnica | ATT&CK | Resultado | Fonte / evento |
|---|---------|--------|-----------|----------------|
| 1 | Varredura de serviços | T1046 | Detectado | Suricata (assinaturas ET SCAN) |
| 2 | Brute force | T1110.001 | Detectado | Windows Security 4625 (eventos individuais; a correlação padrão exige 8 falhas) |
| 3 | Conta válida | T1078 | Detectado | Windows Security 4624 |
| 4 | Acesso remoto RDP | T1021.001 | Detectado | Windows Security 4624 (tipo 10) + Suricata ET INFO RDP |
| 5 | PowerShell codificado | T1059.001 | Parcial | Sysmon 1 / Wazuh (processo genérico; codificação não sinalizada) |
| 6 | Conta local | T1136.001 | Detectado | Windows Security 4720 |
| 7 | Chave Run | T1547.001 | Detectado | Sysmon 13 |
| 8 | Tarefa agendada | T1053.005 | Detectado | Windows Security 4698 (+ Sysmon 1) |
| 9 | Dump do LSASS | T1003.001 | Prevenido | Microsoft Defender (eventos 1116/1117; dump não criado) |
| 10 | Limpeza de logs | T1070.001 | Detectado | Windows Security 1102 |

**Placar da linha de base:** sinal em 10 de 10 ataques — 8 detectados, 1 parcial (nº 5) e 1 prevenido (nº 9).

As regras próprias têm como foco a **fidelidade** dos alertas: severidade adequada, correlação (falhas de logon seguidas de sucesso na mesma conta), detecção da codificação do PowerShell em todas as suas formas e mapeamento ATT&CK correto nos alertas.

O detalhe de cada ataque, com a ferramenta usada e o evento ou assinatura que disparou, está em [`attacks/`](attacks/).

## Regras próprias

São 16 regras do Wazuh em [`detections/wazuh/local_rules.xml`](detections/wazuh/local_rules.xml), com equivalentes em [Sigma](detections/sigma/). Elas correlacionam falhas de logon com o sucesso seguinte, cobrem o PowerShell codificado e o acesso ao LSASS e corrigem a severidade e o mapeamento ATT&CK.

A lógica foi validada com eventos sintéticos. O reteste com os ataques reais está pendente, por isso a matriz acima mostra só a linha de base. A tabela das regras, a instalação e o roteiro de reteste estão em [`detections/README.md`](detections/README.md).

## Reproduzir

Ver `detections/` para os trechos de configuração do Wazuh (coleta de Sysmon e Defender, políticas de auditoria, regras próprias), do Sysmon (coleta do acesso ao LSASS) e do Suricata (ajustes sobre a configuração padrão e leitura do `eve.json`).
