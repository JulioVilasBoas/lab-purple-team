# 03 — Uso de conta válida

- **Técnica MITRE ATT&CK:** T1078 — Valid Accounts
- **Alvo:** pt-win (192.168.56.20), conta `labalvo`
- **Origem:** pt-kali (192.168.56.30)
- **Ferramenta:** netexec (SMB), com a senha correta

## O que foi feito
Autenticação bem-sucedida na conta de teste depois de descoberta a senha no ataque anterior.

## Resultado medido: DETECTADO
Fonte de detecção: **Windows Security** — evento `4624` (logon bem-sucedido), registrado como alerta no Wazuh.

Observação de fidelidade: o logon bem-sucedido é visto, mas na configuração padrão não há vínculo entre ele e as falhas anteriores do ataque 02. A correlação "falhas seguidas de sucesso na mesma conta" é feita pela regra própria 100030.

## Reteste com as regras próprias (30/12/2026)
Resultado: **DETECTADO**, agora ligado ao brute force anterior

Horário dos alertas (UTC-3): 16:16:38, 16:17:44 e 16:19:00.

- **100030** (nível 14), 3 alertas: `Possível comprometimento: logon com sucesso na conta labalvo a partir de 192.168.56.30 após brute force`
