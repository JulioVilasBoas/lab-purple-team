# 04 — Acesso remoto por RDP

- **Técnica MITRE ATT&CK:** T1021.001 — Remote Services: Remote Desktop Protocol
- **Alvo:** pt-win (192.168.56.20), conta `labalvo`
- **Origem:** pt-kali (192.168.56.30)
- **Ferramenta:** xfreerdp

## O que foi feito
Conexão RDP à máquina vítima usando a conta de teste.

Pré-condição: na configuração padrão o RDP estava **desligado**. Para o teste, foi habilitado na vítima (conexões remotas ligadas, porta 3389 liberada no firewall e a conta `labalvo` adicionada ao grupo de Usuários da Área de Trabalho Remota). Até ser habilitado, o acesso remoto está prevenido por padrão.

## Resultado medido: DETECTADO
Fontes de detecção:
- **Windows Security** — evento `4624` com tipo de logon 10 (logon remoto interativo).
- **Suricata** — `ET INFO RDP - Response To External Host` (6).

## Reteste com as regras próprias (30/12/2026)
Resultado: **DETECTADO**, agora ligado ao brute force anterior

Horário dos alertas (UTC-3): 16:19:07.

- **100041** (nível 15), 1 alerta: `Possível comprometimento: sessão RDP na conta labalvo a partir de 192.168.56.30 após brute force`
