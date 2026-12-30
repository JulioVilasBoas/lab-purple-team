# 09 — Dump do LSASS

- **Técnica MITRE ATT&CK:** T1003.001 — OS Credential Dumping: LSASS Memory
- **Alvo / execução:** pt-win (192.168.56.20), com o Microsoft Defender ligado
- **Método:** método nativo (`rundll32` + `comsvcs.dll` MiniDump) sobre o processo lsass

## O que foi feito
Tentativa de extrair a memória do processo LSASS para capturar credenciais, usando um método nativo do Windows, com o Defender ativo.

## Resultado medido: PREVENIDO
O **Microsoft Defender** bloqueou a ação: a execução do `rundll32` falhou e o arquivo de dump não chegou a ser criado.

Fonte de detecção: eventos do Microsoft Defender `1116` (ameaça detectada, 2) e `1117` (ação de proteção executada, 1), registrados como alertas no Wazuh. Como o ataque foi barrado, não há dump de credenciais — o resultado é prevenção, não apenas detecção.

## Reteste com as regras próprias (30/12/2026)
Resultado: **PREVENIDO**, com alerta de regra própria

Horário dos alertas (UTC-3): 16:27:37 e 16:27:56.

- **100092** (nível 13), 2 alertas: `Defender agiu contra acesso a credenciais do LSASS: HackTool:PowerShell/Lsassdump.A`

Desta vez o bloqueio veio antes: o PowerShell recusou o comando (`ScriptContainedMaliciousContent`) e o `rundll32` não chegou a rodar. Por isso a detecção veio do evento do Defender. O evento 10 do Sysmon não foi coletado, e as regras 100090 e 100091 não foram exercitadas.
