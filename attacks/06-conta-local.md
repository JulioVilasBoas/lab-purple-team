# 06 — Criação de conta local

- **Técnica MITRE ATT&CK:** T1136.001 — Create Account: Local Account
- **Alvo / execução:** pt-win (192.168.56.20)
- **Ferramenta:** `net user /add` (conta `labtest`)

## O que foi feito
Criação de uma conta local nova na máquina vítima.

## Resultado medido: DETECTADO
Fonte de detecção: **Windows Security** — evento `4720` (conta de usuário criada), registrado como alerta no Wazuh (2 ocorrências).

## Reteste com as regras próprias (30/12/2026)
Resultado: **DETECTADO** (conta `labtest2`)

Horário dos alertas (UTC-3): 16:23:29.

- **100060** (nível 10), 1 alerta: `Conta local labtest2 criada por labadmin`
