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

## Matriz de detecção: antes e depois

"Antes" é a configuração padrão. "Depois" é o reteste de 30/12/2026, com os 10 ataques repetidos e as regras próprias ativas.

| # | Técnica | ATT&CK | Antes | Fonte no padrão | Depois | Regra própria (nível) | Alertas |
|---|---------|--------|-------|-----------------|--------|-----------------------|---------|
| 1 | Varredura de serviços | T1046 | Detectado | Suricata (assinaturas ET SCAN) | Detectado | 100011 (10) | 2 |
| 2 | Brute force | T1110.001 | Detectado | Security 4625 (eventos isolados; a correlação padrão exige 8 falhas) | Detectado | 100020 (10) | 2 |
| 3 | Conta válida | T1078 | Detectado | Security 4624 | Detectado | 100030 (14) | 3 |
| 4 | Acesso remoto RDP | T1021.001 | Detectado | Security 4624 (tipo 10) + Suricata ET INFO RDP | Detectado | 100041 (15) | 1 |
| 5 | PowerShell codificado | T1059.001 | Detectado | Sysmon 1 (regra padrão 92057) | Detectado | 100050 (13) | 1 |
| 6 | Conta local | T1136.001 | Detectado | Security 4720 | Detectado | 100060 (10) | 1 |
| 7 | Chave Run | T1547.001 | Detectado | Sysmon 13 (regra padrão 92302) | Detectado | 100071 (10) | 1 |
| 8 | Tarefa agendada | T1053.005 | Detectado | Security 4698 (+ Sysmon 1) | Detectado | 100080 (8) | 1 |
| 9 | Dump do LSASS | T1003.001 | Prevenido | Microsoft Defender (1116/1117) | Prevenido, com alerta próprio | 100092 (13) | 2 |
| 10 | Limpeza de logs | T1070.001 | Detectado | Security 1102 | Detectado | 100100 (12) | 1 |

| | Antes | Depois |
|---|---|---|
| Ataques com algum sinal | 10 de 10 (9 detectados, 1 prevenido) | 10 de 10 (9 detectados, 1 prevenido) |
| Ataques com regra própria dedicada | 0 | 10 de 10 |

As regras próprias melhoraram a qualidade do alerta e o contexto para o analista:

- **Correlação:** o logon com sucesso e a sessão RDP depois do brute force viraram alertas de possível comprometimento, de níveis 14 e 15. Antes, apareciam como eventos sem ligação com as falhas.
- **Severidade:** cada técnica gera um alerta de nível 8 a 15, com uma descrição do que aconteceu.
- **Mapeamento ATT&CK:** cada alerta traz a técnica específica. O padrão, por exemplo, associa a conta nova a T1098 em vez de T1136.001.

![Contagem de alertas das regras próprias no reteste](evidence/reteste-regras-proprias.png)

O detalhe de cada ataque, antes e depois, está em [`attacks/`](attacks/).

## Regras próprias

São 16 regras do Wazuh em [`detections/wazuh/local_rules.xml`](detections/wazuh/local_rules.xml), com equivalentes em [Sigma](detections/sigma/). No reteste, 12 delas dispararam. A tabela das regras, a instalação e o roteiro de reteste estão em [`detections/README.md`](detections/README.md).

## Limitações

- **Falsos positivos:** a validação contra uso normal foi feita com 24 cenários sintéticos em um Wazuh separado, não com uso real da VM.
- **LSASS:** o Defender bloqueou o ataque 9 antes de o `rundll32` rodar. A detecção veio do evento do Defender. O evento 10 do Sysmon não foi coletado, e as regras que olham a linha de comando (100090) e o acesso à memória (100091) não foram exercitadas.
- **Regra 100070:** no reteste ela disparou uma vez, para o `sihost.exe` gravando em `RunNotification`, que não é a chave Run. Quem detectou o ataque 7 foi a 100071.
- **Comparação:** as duas rodadas não foram idênticas. No reteste, o ataque 5 usou a abreviação `-enc` em vez de `-EncodedCommand`, e as senhas do ataque 2 foram tentadas uma a uma.
- **Escala:** são 10 técnicas, uma execução por rodada e uma única vítima. O resultado não mede a cobertura em um ambiente real.

## Reproduzir

Ver `detections/` para os trechos de configuração do Wazuh (coleta de Sysmon e Defender, políticas de auditoria, regras próprias), do Sysmon (coleta opcional do acesso ao LSASS, não aplicada neste laboratório) e do Suricata (ajustes sobre a configuração padrão e leitura do `eve.json`).
