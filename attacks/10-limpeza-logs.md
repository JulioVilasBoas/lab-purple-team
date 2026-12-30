# 10 — Limpeza de logs

- **Técnica MITRE ATT&CK:** T1070.001 — Indicator Removal: Clear Windows Event Logs
- **Alvo / execução:** pt-win (192.168.56.20)
- **Ferramenta:** `wevtutil cl Security`

## O que foi feito
Limpeza do log de eventos de Segurança do Windows, simulando a tentativa de um atacante de apagar rastros. Executado por último, por apagar os registros anteriores.

## Resultado medido: DETECTADO
Fonte de detecção: **Windows Security** — evento `1102` (log de auditoria de segurança foi limpo), registrado como alerta no Wazuh. Esse evento é gerado pelo próprio Windows no momento da limpeza e não é apagado por ela.

## Reteste com as regras próprias (30/12/2026)
Resultado: **DETECTADO**

Horário aproximado (UTC-3): ≈16:29. Derivado da hora em que o ataque foi executado, porque os prints não mostram o horário do alerta.

- **100100** (nível 12), 1 alerta: `Log de Segurança do Windows apagado por labadmin`
