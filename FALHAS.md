| data | o que quebrou | menor correção | prompt \| infra |
|---|---|---|---|
| 2026-11-25 | Coleta Metricool: 9 de 9 falharam (login OAuth do metricool-inematds vencido no ~/.codex-2 → "conta/conector não confirmado"); eventosextremos tiktok/ig-reels também passam do teto de 25 mil tokens do MCP (em 24/11 já não tinham .json) | coleta/metricool.sh lê pelo metricool_direto.py (sem LLM, OAuth próprio com refresh; VR_COLETA=llm volta ao antigo) e divide em 2 metades de 7 dias quando passa do teto | infra |
| 2026-11-07 | Coleta YouTube: 11 de 18 canais com invalid_grant (tokens vencem 7 dias após autorizar) | coleta tolera falha por canal e lista os que precisam reautorizar | infra |
