# Incidente 03: tentativa de dump do LSASS

> Exercício em laboratório isolado. A atividade foi simulada de propósito; o relatório trata os alertas como um SOC os trataria.

## Resumo executivo

Em 30/12/2026, houve na pt-win (192.168.56.20) uma tentativa de extrair a memória do processo LSASS com `rundll32` e `comsvcs.dll` (MiniDump), para obter credenciais. A tentativa foi **prevenida**: o PowerShell recusou o comando (`ScriptContainedMaliciousContent`), o `rundll32` não chegou a rodar e o Microsoft Defender registrou a ameaça `HackTool:PowerShell/Lsassdump.A`.

## Severidade

**Média.** Não houve dump de credenciais, mas quem tenta essa técnica já executa comandos na máquina e normalmente precisa de privilégio administrativo. A regra 100092 tem nível 13 e o alerta pede investigação imediata da origem.

## Linha do tempo

Horários dos alertas no painel do Wazuh, em 30/12/2026, no horário local do laboratório (UTC-3).

| Horário | Regra (nível) | O que o alerta registrou |
|---|---|---|
| 16:27:37.229 | 100092 (13) | Defender agiu contra acesso a credenciais do LSASS: `HackTool:PowerShell/Lsassdump.A` |
| 16:27:56.234 | 100092 (13) | Segundo alerta, mesma ameaça |

## Evidências

![Alertas 100092 no painel do Wazuh](../evidence/lsass.png)

- Eventos na origem da regra: Microsoft Defender `1116` e `1117`.
- Detalhe da técnica em [`attacks/09`](../attacks/09-dump-lsass.md).

## Indicadores (IOCs)

| Tipo | Valor |
|---|---|
| Host afetado | 192.168.56.20 (pt-win) |
| Nome da ameaça no Defender | `HackTool:PowerShell/Lsassdump.A` |
| Método | `comsvcs.dll` MiniDump via `rundll32` |

Não há arquivo de dump nem hash a registrar.

## Mapeamento MITRE ATT&CK

| Tática | Técnica | Regra |
|---|---|---|
| Credential Access | T1003.001, LSASS Memory | 100092 |

## Contenção

Ações recomendadas. No exercício, a resposta não foi executada.

1. Isolar a pt-win e identificar a sessão e a conta que executaram o comando.
2. Procurar arquivos de dump e outras tentativas no mesmo período.
3. Se houver sinal de que outra tentativa passou, trocar as senhas das contas com sessão na máquina.

## Recomendações

- Manter o Defender ligado, com proteção em tempo real, e alertar quando for desativado ou alterado.
- Ativar a proteção adicional do LSA (LSA Protection) e, onde houver suporte, o Credential Guard.
- Restringir privilégios de administrador local.
- Coletar o evento 10 do Sysmon ([`detections/sysmon/`](../detections/sysmon/)) para não depender só do antivírus.

## Limites desta detecção

A detecção veio somente do Defender. O evento 10 do Sysmon não foi coletado, e as regras 100090 (linha de comando) e 100091 (acesso à memória) não foram exercitadas com um ataque real. Uma variação que o Defender não reconheça não está coberta por este teste.
