# 06 — Criação de conta local

- **Técnica MITRE ATT&CK:** T1136.001 — Create Account: Local Account
- **Alvo / execução:** pt-win (192.168.56.20)
- **Ferramenta:** `net user /add` (conta `labtest`)

## O que foi feito
Criação de uma conta local nova na máquina vítima.

## Resultado medido: DETECTADO
Fonte de detecção: **Windows Security** — evento `4720` (conta de usuário criada), registrado como alerta no Wazuh (2 ocorrências).
