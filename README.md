# lab-purple-team

Laboratório purple team isolado: 10 técnicas MITRE ATT&CK contra um Windows, detectadas com Wazuh, Suricata, Sysmon e Defender.
As 10 técnicas geraram alerta: 9 detectadas e 1 prevenida pelo Defender, cada uma com regra própria dedicada.
As regras próprias correlacionam o brute force com o acesso, ajustam a severidade e mapeiam cada alerta ao ATT&CK.

## Resultado: antes e depois

| | Antes | Depois |
|---|---|---|
| Ataques com algum sinal | 10 de 10 (9 detectados, 1 prevenido) | 10 de 10 (9 detectados, 1 prevenido) |
| Ataques com regra própria dedicada | 0 | 10 de 10 |

As regras próprias melhoraram a qualidade do alerta e o contexto para o analista:

- **Correlação:** o logon com sucesso e a sessão RDP depois do brute force viraram alertas de possível comprometimento, de níveis 14 e 15. Antes, apareciam como eventos sem ligação com as falhas.
- **Severidade:** cada técnica gera um alerta de nível 8 a 15, com uma descrição do que aconteceu.
- **Mapeamento ATT&CK:** cada alerta traz a técnica específica. O padrão, por exemplo, associa a conta nova a T1098 em vez de T1136.001.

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

O detalhe de cada ataque, antes e depois, está em [`attacks/`](attacks/).

## Destaques

**Brute force seguido de acesso.** As falhas de logon, o logon com sucesso e a sessão RDP viram uma sequência de alertas, até o nível 15. [Relatório](reports/01-brute-force-acesso.md).

![Alertas de brute force e possível comprometimento](evidence/brute-force-comprometimento.png)

**Persistência.** Conta local, chave Run e tarefa agendada, cada uma com alerta e técnica próprios. [Relatório](reports/02-persistencia.md).

![Alertas de persistência](evidence/persistencia.png)

**Acesso a credenciais.** A tentativa de dump do LSASS foi prevenida pelo Defender e gerou alerta de nível 13. [Relatório](reports/03-acesso-credenciais.md).

![Alertas da tentativa de dump do LSASS](evidence/lsass.png)

**Reteste.** Contagem de alertas por regra própria.

![Contagem de alertas das regras próprias no reteste](evidence/reteste-regras-proprias.png)

## Regras próprias

São 16 regras do Wazuh em [`detections/wazuh/local_rules.xml`](detections/wazuh/local_rules.xml), com equivalentes em [Sigma](detections/sigma/). No reteste, 12 delas dispararam. A tabela das regras, a instalação e o roteiro de reteste estão em [`detections/README.md`](detections/README.md).

## Relatórios de incidente

- [Brute force seguido de acesso](reports/01-brute-force-acesso.md)
- [Persistência](reports/02-persistencia.md)
- [Tentativa de dump do LSASS](reports/03-acesso-credenciais.md)

## Como reproduzir

Use somente máquinas suas, em rede isolada.

1. Crie três VMs no VirtualBox, com o adaptador 1 em host-only e um adaptador NAT só para instalação:

   | VM | Sistema | RAM usada |
   |---|---|---|
   | `pt-wazuh` (192.168.56.10) | Ubuntu Server LTS | 4 GB |
   | `pt-win` (192.168.56.20) | Windows 11 Enterprise de avaliação | 4 GB |
   | `pt-kali` (192.168.56.30) | Kali Linux | 1 a 1,5 GB |

2. Na `pt-wazuh`, instale o Wazuh 4.14 (instalador oficial, all-in-one) e o Suricata com as regras ET Open. Libere o modo promíscuo para VMs no adaptador host-only e aplique [`detections/suricata/`](detections/suricata/) e [`servidor-suricata.conf`](detections/wazuh/servidor-suricata.conf).
3. Na `pt-win`, instale o Sysmon com a configuração SwiftOnSecurity e o agente Wazuh. Aplique [`agente-windows.conf`](detections/wazuh/agente-windows.conf) e [`auditoria-windows.ps1`](detections/wazuh/auditoria-windows.ps1).
4. Crie uma conta de teste com senha fraca, usada só no laboratório. Para o ataque 4, habilite o RDP para essa conta.
5. Desconecte o NAT, tire um snapshot e execute os ataques descritos em [`attacks/`](attacks/), deixando a limpeza de logs por último.
6. Instale as regras próprias e repita os ataques, seguindo [`detections/README.md`](detections/README.md).

## Limitações

- **Falsos positivos:** a validação contra uso normal teve 24 cenários sintéticos em um Wazuh separado e um teste curto de uso normal na VM. Nesse teste, a contagem de alertas das regras próprias não mudou em relação à do reteste. Foi uma checagem breve, sem registro da duração nem das ações, e não substitui um período longo de uso real.
- **LSASS:** o Defender bloqueou o ataque 9 antes de o `rundll32` rodar. A detecção veio do evento do Defender. O evento 10 do Sysmon não foi coletado, e as regras que olham a linha de comando (100090) e o acesso à memória (100091) não foram exercitadas.
- **Regra 100070:** no reteste ela disparou uma vez, para o `sihost.exe` gravando em `RunNotification`, que não é a chave Run. Quem detectou o ataque 7 foi a 100071.
- **Comparação:** as duas rodadas não foram idênticas. No reteste, o ataque 5 usou a abreviação `-enc` em vez de `-EncodedCommand`, e as senhas do ataque 2 foram tentadas uma a uma.
- **Escala:** são 10 técnicas, uma execução por rodada e uma única vítima. O resultado não mede a cobertura em um ambiente real.

## Próximos passos

- Executar o roteiro completo de uso normal na VM, por mais tempo e com as ações registradas, para medir falsos positivos.
- Aplicar o ajuste do Sysmon (evento 10) e testar as regras 100090 e 100091.
- Restringir a regra 100070 para não disparar em `RunNotification`.
- Repetir as duas rodadas com comandos idênticos e mais de uma execução por técnica.
