# 02 — Brute force de autenticação

- **Técnica MITRE ATT&CK:** T1110.001 — Brute Force: Password Guessing
- **Alvo:** pt-win (192.168.56.20), conta de teste `labalvo`
- **Origem:** pt-kali (192.168.56.30)
- **Ferramenta:** netexec (SMB)

## O que foi feito
Tentativas de autenticação SMB contra a conta `labalvo` com uma lista reduzida de senhas (6 senhas erradas seguidas da senha correta). Usou-se uma lista curta, e não a rockyou completa, porque a VM vítima com 1 vCPU levava a lista inteira a estourar o tempo limite.

## Resultado medido: DETECTADO
Fonte de detecção: **Windows Security** — evento `4625` (falha de logon), 4 ocorrências registradas como alertas no Wazuh. Foram 6 senhas erradas, e a causa da diferença não foi apurada.

Observação de fidelidade: na configuração padrão, cada falha aparece como um evento isolado. O Wazuh tem uma correlação padrão (regra 60204), mas ela exige 8 falhas da mesma origem em 4 minutos, e o teste gerou 4. A regra própria 100020 trata esse caso.

## Reteste com as regras próprias (30/12/2026)
Resultado: **DETECTADO**

Horário dos alertas (UTC-3): 16:15:11 e 16:15:43.

- **100020** (nível 10), 2 alertas: `Brute force: várias falhas de logon na conta labalvo a partir de 192.168.56.30`

Diferença em relação à linha de base: as 6 senhas erradas foram tentadas uma a uma, e não a partir de uma lista, porque a lentidão da VM interrompia a execução com lista.
