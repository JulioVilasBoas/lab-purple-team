# 01 — Varredura de serviços

- **Técnica MITRE ATT&CK:** T1046 — Network Service Discovery
- **Alvo:** pt-win (192.168.56.20)
- **Origem:** pt-kali (192.168.56.30)
- **Ferramenta:** nmap

## O que foi feito
Varredura de portas e serviços da máquina vítima a partir do atacante, na rede host-only.

## Resultado medido: DETECTADO
Fonte de detecção: **Suricata** (regras ET Open), com os alertas lidos pelo Wazuh via `eve.json`.

Assinaturas que dispararam:
- `ET SCAN Suspicious inbound to PostgreSQL port 5432` (2)
- `ET SCAN Suspicious inbound to Oracle SQL port 1521` (2)
- `ET SCAN Suspicious inbound to mySQL port 3306` (2)
- `ET SCAN Suspicious inbound to MSSQL port 1433` (2)
- `ET SCAN Potential SSH Scan` (3)
- `ET SCAN Potential VNC Scan 5800-5820` (1)
- `GPL ICMP_INFO PING *NIX` (13)

## Reteste com as regras próprias (30/12/2026)
Resultado: **DETECTADO**

Horário aproximado (UTC-3): ≈16:09. Derivado da hora em que o ataque foi executado, porque os prints não mostram o horário do alerta.

- **100011** (nível 10), 2 alertas: `Varredura de serviços: 192.168.56.30 acionou assinaturas ET SCAN em várias portas de 192.168.56.20`
- **100010** (nível 5), 10 alertas: um por assinatura ET SCAN, nas portas 445, 1433, 1521, 3306, 3389, 5432 e 5811
