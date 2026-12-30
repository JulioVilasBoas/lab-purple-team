# Incidente 01: brute force seguido de acesso

> Exercício em laboratório isolado. A atividade foi simulada de propósito; o relatório trata os alertas como um SOC os trataria.

## Resumo executivo

Em 30/12/2026, o host 192.168.56.30 errou várias vezes a senha da conta `labalvo` na máquina 192.168.56.20 (pt-win), depois entrou com a senha correta e abriu uma sessão RDP. O Wazuh correlacionou as falhas com o acesso e gerou alertas de possível comprometimento. A conta deve ser considerada comprometida.

## Severidade

**Crítica.** Houve acesso bem-sucedido e sessão interativa remota após o brute force (regra 100041, nível 15).

## Linha do tempo

Horários dos alertas no painel do Wazuh, em 30/12/2026, no horário local do laboratório (UTC-3).

| Horário | Regra (nível) | O que o alerta registrou |
|---|---|---|
| 16:15:11.259 | 100020 (10) | Várias falhas de logon em `labalvo` a partir de 192.168.56.30 |
| 16:15:43.916 | 100020 (10) | Novo alerta de brute force, mesma conta e origem |
| 16:16:38.450 | 100030 (14) | Logon com sucesso na conta após o brute force |
| 16:17:44.851 | 100030 (14) | Logon com sucesso, mesma conta e origem |
| 16:19:00.367 | 100030 (14) | Logon com sucesso, mesma conta e origem |
| 16:19:07.549 | 100041 (15) | Sessão RDP na conta após o brute force |

## Evidências

![Alertas 100020, 100030 e 100041 no painel do Wazuh](../evidence/brute-force-comprometimento.png)

- Eventos do Windows na origem das regras: `4625` (falha de logon) e `4624` (logon com sucesso; tipo 10 na sessão RDP).
- Detalhe das técnicas em [`attacks/02`](../attacks/02-brute-force.md), [`attacks/03`](../attacks/03-conta-valida.md) e [`attacks/04`](../attacks/04-acesso-remoto-rdp.md).

## Indicadores (IOCs)

| Tipo | Valor |
|---|---|
| IP de origem | 192.168.56.30 |
| Host afetado | 192.168.56.20 (pt-win) |
| Conta afetada | `labalvo` |
| Protocolos | SMB (445/TCP) e RDP (3389/TCP) |

Os endereços são da rede host-only do laboratório e não têm valor fora dele.

## Mapeamento MITRE ATT&CK

| Tática | Técnica | Regra |
|---|---|---|
| Credential Access | T1110.001, Password Guessing | 100020 |
| Initial Access / Defense Evasion | T1078, Valid Accounts | 100030 |
| Lateral Movement | T1021.001, Remote Desktop Protocol | 100041 |

## Contenção

Ações recomendadas. No exercício, a resposta não foi executada.

1. Isolar a pt-win da rede ou bloquear 192.168.56.30 no firewall.
2. Encerrar a sessão RDP aberta e desabilitar a conta `labalvo`.
3. Trocar a senha antes de reabilitar a conta.
4. Verificar o que a conta fez depois de 16:16: processos, contas novas, chaves Run e tarefas agendadas.

## Recomendações

- Definir bloqueio de conta após tentativas erradas e exigir senhas fortes, recusando as que estão em listas vazadas.
- Manter o RDP desligado onde não for necessário. No laboratório ele estava desligado por padrão e foi habilitado só para o teste.
- Restringir SMB e RDP a origens de administração.
- Tratar os alertas 100030 e 100041 como prioridade máxima de triagem.
- Revisar o limite da 100020 antes de usar em produção: quatro falhas em 5 minutos foi escolhido pelo volume do laboratório.
