# 02 — Brute force de autenticação

- **Técnica MITRE ATT&CK:** T1110.001 — Brute Force: Password Guessing
- **Alvo:** pt-win (192.168.56.20), conta de teste `labalvo`
- **Origem:** pt-kali (192.168.56.30)
- **Ferramenta:** netexec (SMB)

## O que foi feito
Tentativas de autenticação SMB contra a conta `labalvo` com uma lista reduzida de senhas (6 senhas erradas seguidas da senha correta). Usou-se uma lista curta, e não a rockyou completa, porque a VM vítima com 1 vCPU levava a lista inteira a estourar o tempo limite.

## Resultado medido: DETECTADO
Fonte de detecção: **Windows Security** — evento `4625` (falha de logon), 4 ocorrências registradas como alertas no Wazuh.

Observação de fidelidade: na configuração padrão, cada falha aparece como um evento isolado. Não há, por padrão, correlação que agrupe as tentativas e as classifique como um ataque de força bruta. Essa correlação é um ganho previsto para as regras próprias.
