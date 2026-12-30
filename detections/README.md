# Regras próprias: instalação e reteste

| Pasta | Conteúdo |
|---|---|
| [`wazuh/local_rules.xml`](wazuh/local_rules.xml) | 16 regras próprias, IDs 100010 a 100100 |
| [`sigma/`](sigma/) | Regras equivalentes em Sigma |
| [`sysmon/`](sysmon/) | Coleta do evento 10, exigida pela regra 100091 (não aplicada no laboratório) |
| `wazuh/*.conf`, `wazuh/auditoria-windows.ps1`, `suricata/` | Configuração usada na linha de base |

## O que cada regra faz

O número do ataque está no ID: 1000**2**0 é o ataque 2, 100**10**0 é o ataque 10.

| Ataque | Regra | Nível | ATT&CK | Dispara quando | Regra padrão equivalente (nível) |
|---|---|---|---|---|---|
| 1 | 100010 | 5 | T1046 | Uma assinatura `ET SCAN` | 86601 (3) |
| 1 | 100011 | 10 | T1046 | `ET SCAN` em 4 portas diferentes, mesma origem, 2 min | nenhuma |
| 2 | 100020 | 10 | T1110.001 | 4 falhas na mesma conta, mesma origem remota, 5 min | 60204 (10), só com 8 falhas em 4 min |
| 3 | 100030 | 14 | T1110.001, T1078 | Logon com sucesso até 10 min depois da 100020, mesma conta e origem | nenhuma no teste |
| 3 | 100031 | 8 | T1078 | Logon de rede NTLM vindo de outra máquina | 92657 (6), como possível pass-the-hash |
| 4 | 100040 | 8 | T1021.001 | Sessão RDP vinda de outra máquina | 92653 (3) |
| 4 | 100041 | 15 | T1110.001, T1021.001 | Sessão RDP até 10 min depois da 100020, mesma conta e origem | nenhuma |
| 5 | 100050 | 13 | T1059.001 | `-EncodedCommand`, ou abreviação, seguido de Base64 | 92057 (12), só se o pai for `powershell.exe`, e não cobre `-enc` |
| 6 | 100060 | 10 | T1136.001 | Evento 4720 | 60109 (8), mapeada como T1098 |
| 7 | 100070 | 5 | T1547.001 | Qualquer programa grava em chave Run | nenhuma |
| 7 | 100071 | 10 | T1547.001 | Quem grava é `reg`, PowerShell ou outro interpretador | 92302 (6), só para `reg.exe` |
| 8 | 100080 | 8 | T1053.005 | Tarefa criada por usuário, fora de `\Microsoft\` | 60228 (4), para qualquer tarefa |
| 9 | 100090 | 14 | T1003.001 | `comsvcs.dll` com MiniDump na linha de comando | nenhuma |
| 9 | 100091 | 13 | T1003.001 | Leitura da memória do LSASS, com qualquer máscara que inclua `0x10` | 92900 (12), só para `0x1010` e `0x40` |
| 9 | 100092 | 13 | T1003.001 | Defender detecta ou bloqueia algo ligado ao LSASS | 62123 (12) e 62124 (3), sem ATT&CK |
| 10 | 100100 | 12 | T1070.001 | Evento 1102 | 63103 (5), mapeada como T1070 |

O ATT&CK revogou o T1070.001 em 2026 e o substituiu pelo T1685.005 (*Clear Windows Event Logs*). A regra do Wazuh mantém o ID antigo, o único que a base da versão 4.14.12 reconhece. A regra Sigma usa o novo.

## Situação dos testes

**Ataques reais:** em 30/12/2026 as regras foram instaladas na `pt-wazuh` e os 10 ataques foram repetidos, aproximadamente entre 16h08 e 16h29. Cada um gerou alerta de pelo menos uma regra própria. O resultado está na [matriz](../README.md#matriz-de-detecção-antes-e-depois).

Das 16 regras, 12 dispararam. As outras 4 só foram testadas com eventos sintéticos:

| Regra | Por que não disparou no reteste |
|---|---|
| 100031 e 100040 | Os logons vieram depois do brute force, e as regras de correlação (100030 e 100041) têm prioridade |
| 100090 | O Defender bloqueou o ataque 9 antes de o `rundll32` rodar |
| 100091 | O ajuste do Sysmon (passo 2) não foi aplicado, então o evento 10 não foi coletado |

**Uso normal:** a validação principal contra falso positivo usou eventos sintéticos, em um Wazuh 4.14.12 separado: 24 cenários de uso normal, além de 21 com os padrões dos ataques. No uso normal sintético, só dispararam as regras de contexto 100010, 100031 e 100070. Depois do reteste, um teste curto de uso normal na VM não acrescentou alertas das regras próprias. A duração e as ações não foram registradas, e o roteiro completo da seção 4 ainda não foi executado.

## 1. Instalar as regras no Wazuh

Copie o arquivo para a `pt-wazuh`:

```
scp -i <chave> detections/wazuh/local_rules.xml <usuario>@192.168.56.10:/tmp/
```

Na `pt-wazuh`, guarde o arquivo atual, instale o novo e valide:

```
sudo cp /var/ossec/etc/rules/local_rules.xml ~/local_rules.bak
sudo install -o wazuh -g wazuh -m 660 /tmp/local_rules.xml /var/ossec/etc/rules/local_rules.xml
sudo /var/ossec/bin/wazuh-analysisd -t
```

Se a validação não mostrar erro nem aviso sobre `local_rules.xml`, reinicie. Pode levar alguns minutos.

```
sudo systemctl restart wazuh-manager
sudo systemctl is-active wazuh-manager
```

Para desfazer, repita o `install` com `~/local_rules.bak` e reinicie.

## 2. Ligar a coleta do evento 10 no Sysmon (opcional)

A configuração SwiftOnSecurity deixa o evento 10 desligado. Sem este passo, a regra 100091 nunca dispara; as demais funcionam. O script foi conferido só na geração do arquivo: ainda não foi aplicado em um Windows.

Na `pt-win`, com esta pasta e o `sysmonconfig-export.xml` acessíveis (por exemplo, por pasta compartilhada do VirtualBox), abra o PowerShell como administrador:

```
powershell -ExecutionPolicy Bypass -File <pasta>\sysmon\aplicar-processaccess.ps1 -Config <pasta>\sysmonconfig-export.xml
```

O script gera uma cópia ajustada em `%TEMP%\sysmonconfig-lab.xml` e a aplica. O arquivo original não muda. Para desfazer: `Sysmon64.exe -c <pasta>\sysmonconfig-export.xml`.

## 3. Preparar o reteste

1. Tire um snapshot da `pt-win`, se houver espaço em disco.
2. Remova o que sobrou da linha de base, na `pt-win`, como administrador. Se algum item não existir, siga em frente.

```
net user labtest /delete
schtasks /delete /tn LabTest /f
reg delete HKCU\Software\Microsoft\Windows\CurrentVersion\Run /v LabTest /f
```

3. Confirme que o NAT está desconectado nas três VMs e anote a hora de início.

## 4. Uso normal, antes dos ataques

Primeiro o uso normal, para que um alerta de ataque não se confunda com falso positivo. Na `pt-win`:

| Ação | Esperado |
|---|---|
| Errar a senha 2 vezes na tela de login e depois acertar | Nenhuma regra 100020 ou 100030 |
| Abrir o PowerShell e rodar `Get-Process` | Nenhuma regra 100050 |
| Abrir o Bloco de Notas, o Edge e as Configurações | No máximo 100070 (nível 5) |
| Abrir o Gerenciador de Tarefas | Anotar se surgir a 100091: é falso positivo a tratar |
| Deixar a máquina parada por 15 minutos | Nenhuma regra própria de nível 8 ou mais |

## 5. Ataques, na ordem da linha de base

Repita cada ataque como descrito em [`attacks/`](../attacks/). Faça o 2, o 3 e o 4 em sequência, em menos de 10 minutos: a correlação depende disso.

| Ataque | Esperado | Observação |
|---|---|---|
| 1 | 100011 (10), junto com várias 100010 | SSH do host para a `pt-wazuh` gera só a 100010 |
| 2 | 100020 (10) na quarta falha | A linha de base registrou 4 falhas, exatamente o limite. Se vier menos, repita |
| 3 | 100030 (14) | Pode disparar já no fim do ataque 2, quando a senha certa é encontrada. Sem o ataque 2 antes, o esperado é 100031 (8) |
| 4 | 100041 (15) | Mais de 10 min depois do ataque 2, o esperado é 100040 (8) |
| 5 | 100050 (13) | |
| 6 | 100060 (10) | |
| 7 | 100071 (10) | |
| 8 | 100080 (8) | |
| 9 | 100092 (13) | O Defender bloqueia. A 100090 e a 100091 só aparecem se o processo chegar a iniciar |
| 10 | 100100 (12) | Sempre por último |

## 6. Ver o resultado

No painel, em **Threat Hunting > Events**, filtre por `rule.groups: lab_purple`. Confira `rule.id`, `rule.level`, `rule.mitre.id` e `timestamp`.

Pelo terminal da `pt-wazuh`, sem abrir o painel:

```
sudo grep -oE '"id":"100[0-9]{3}"' /var/ossec/logs/alerts/alerts.json | sort | uniq -c
sudo grep -E '"id":"100[0-9]{3}"' /var/ossec/logs/alerts/alerts.json | cut -c1-220
```

O primeiro comando conta os alertas por regra. O segundo mostra hora, nível e descrição. O arquivo recomeça à meia-noite; os dias anteriores ficam em `/var/ossec/logs/alerts/<ano>/<mês>/`.

Se uma regra esperada não aparecer, registre como não detectado. Antes de mudar a regra, procure o evento original (4625, 4698, Sysmon 1 etc.) para saber se faltou o evento ou se a regra não casou.

## Limites conhecidos

- **100020:** quatro falhas é um limite baixo, escolhido pelo volume medido no laboratório. Em produção, uma unidade mapeada com senha antiga dispararia. Tentativas espalhadas por várias contas não contam aqui.
- **100031:** logon de rede via NTLM é comum onde há compartilhamento de arquivos. Serve para estações, não para servidores.
- **100050:** ferramentas de gestão também usam `-EncodedCommand`.
- **100070:** herda da regra padrão 92300 um filtro que aceita qualquer chave começada por `Run`. No reteste, disparou para `RunNotification`, gravada pelo próprio Windows.
- **100070 e 100071:** um executável próprio que grave direto na chave Run só gera a 100070, de nível 5.
- **100091:** outros antivírus e ferramentas de monitoramento leem o LSASS e precisam de exceção.
