# Incidente 02: persistência em conta local, chave Run e tarefa agendada

> Exercício em laboratório isolado. A atividade foi simulada de propósito; o relatório trata os alertas como um SOC os trataria.

## Resumo executivo

Em 30/12/2026, em cerca de 80 segundos, a máquina pt-win (192.168.56.20) recebeu três mecanismos de persistência: a conta local `labtest2`, um valor em chave Run que abre o `notepad.exe` e a tarefa agendada `\LabTest2`. A conta e a tarefa foram criadas pelo usuário `labadmin`. Cada ação gerou um alerta próprio no Wazuh.

## Severidade

**Alta.** São três formas independentes de manter acesso, criadas em sequência. Remover só uma delas não encerra o incidente.

## Linha do tempo

Horários dos alertas no painel do Wazuh, em 30/12/2026, no horário local do laboratório (UTC-3).

| Horário | Regra (nível) | O que o alerta registrou |
|---|---|---|
| 16:23:29.751 | 100060 (10) | Conta local `labtest2` criada por `labadmin` |
| 16:24:19.765 | 100071 (10) | `C:\Windows\system32\reg.exe` gravou `notepad.exe` na chave Run |
| 16:24:50.554 | 100080 (8) | Tarefa agendada `\LabTest2` criada por `labadmin` |

## Evidências

![Alertas 100060, 100071 e 100080 no painel do Wazuh](../evidence/persistencia.png)

- Eventos na origem das regras: Security `4720`, Sysmon `13` e Security `4698`.
- Detalhe das técnicas em [`attacks/06`](../attacks/06-conta-local.md), [`attacks/07`](../attacks/07-chave-run.md) e [`attacks/08`](../attacks/08-tarefa-agendada.md).

## Indicadores (IOCs)

| Tipo | Valor |
|---|---|
| Host afetado | 192.168.56.20 (pt-win) |
| Conta criada | `labtest2` |
| Conta que executou | `labadmin` |
| Valor em chave Run | dados `notepad.exe`, gravados por `reg.exe` |
| Tarefa agendada | `\LabTest2` |

O comando executado pela tarefa não aparece nas evidências coletadas. O `notepad.exe` é um substituto inofensivo para o programa que um atacante usaria.

## Mapeamento MITRE ATT&CK

| Tática | Técnica | Regra |
|---|---|---|
| Persistence | T1136.001, Local Account | 100060 |
| Persistence / Privilege Escalation | T1547.001, Registry Run Keys | 100071 |
| Execution / Persistence / Privilege Escalation | T1053.005, Scheduled Task | 100080 |

## Contenção

Ações recomendadas. No exercício, a resposta não foi executada.

1. Isolar a pt-win.
2. Confirmar com o responsável pela conta `labadmin` se as ações são legítimas. Se não forem, tratar essa conta como comprometida e trocar a senha.
3. Desabilitar `labtest2`, exportar a tarefa e o valor da chave Run para análise e depois removê-los.
4. Procurar os mesmos nomes em outras máquinas.

Não há evidência que ligue estas ações ao acesso do [incidente 01](01-brute-force-acesso.md), que usou a conta `labalvo`.

## Recomendações

- Limitar o uso de contas administrativas e auditar a criação de contas locais.
- Revisar chaves Run e tarefas agendadas contra uma lista do que é esperado em cada máquina.
- Manter as políticas de auditoria que geram 4720 e 4698 e a coleta do Sysmon.
- Lembrar que um executável próprio que grave direto na chave Run só gera a regra 100070 (nível 5), o que pede atenção na triagem.
