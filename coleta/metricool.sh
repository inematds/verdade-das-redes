#!/usr/bin/env bash
# Coleta diária do Instagram e do TikTok pelo conector MCP metricool-inematds (só leitura).
# Autorizado pelo Nei em 07/11/2026 ("pode criar e liberar o metricool").
# Padrão (25/11/2026): uma leitura direta no MCP por marca × conjunto (metricool_direto.py, sem LLM); VR_COLETA=llm usa o ia_motor; janela móvel de 14 dias,
# uma foto por dia em dados/metricool/AAAA-MM-DD/<marca>-<conjunto>.json — assim dá para ver o crescimento de cada peça.
set -uo pipefail
export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:/usr/local/bin:/usr/bin:/bin"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
HOJE=$(date +%F)
FUSO=${VR_FUSO:--03:00}   # seu fuso horário
DE=$(date -d '14 days ago' +%F)T00:00:00$FUSO
ATE=${HOJE}T23:59:59$FUSO
OUT="$RAIZ/dados/metricool/$HOJE"
mkdir -p "$OUT"

# marca:nome (IDs do Metricool; descubra os seus pedindo ao Claude Code "chame getBrandSettings do conector Metricool")
MARCAS=${VR_MARCAS:-"7797870:inema-tds 7800440:eventosextremos 7908265:ftd"}
# nome do conector MCP do Metricool no seu Claude Code (claude mcp list)
MCP=${VR_MCP:-metricool-inematds}
# conjunto:métricas (a 1ª é a data, a 2ª o texto — o texto traz "No YouTube: <link>", que liga a peça entre as redes)
CONJ=(
  "tiktok:TKPO02,TKPO05,TKPO06,TKPO07,TKPO08,TKPO09,TKPO10,TKPO11,TKPO15,TKPO16,TKPO21,TKPO03"
  "ig-reels:IGRE02,IGRE03,IGRE23,IGRE11,IGRE24,IGRE10,IGRE07,IGRE21,IGRE12,IGRE06"
  "ig-posts:IGPO02,IGPO03,IGPO07,IGPO28,IGPO14,IGPO13,IGPO08,IGPO27,IGPO15,IGPO29,IGPO06"
)

falhas=0
# 25/11/2026: o login OAuth do metricool-inematds dentro do Codex vence e derruba as 9 leituras.
# Padrão agora = cliente direto do MCP, sem LLM, com login próprio e refresh automático (o mesmo do metritds).
# VR_COLETA=llm volta ao caminho antigo (Codex/Claude pelo ia_motor).
DIRETO=${VR_DIRETO:-$HOME/projetos/metricool-inematds/auto/metricool_direto.py}
if [ "${VR_COLETA:-direto}" = direto ] && [ -f "$DIRETO" ]; then
  # Confere a conta dona e guarda a lista de marcas e redes ligadas (painel do v3: "ligações do Metricool").
  LISTA="$RAIZ/dados/metricool/marcas.json"
  python3 "$DIRETO" marcas >"$LISTA.novo"; rc=$?
  [ $rc = 0 ] && [ -s "$LISTA.novo" ] && mv -f "$LISTA.novo" "$LISTA"
  [ $rc = 4 ] && echo "AVISO: login do Metricool vencido; o Nei roda: $DIRETO login"
  [ $rc = 0 ] || { echo "fim: conta do Metricool não confirmada (código $rc) -> $OUT"; exit 9; }
fi
for m in $MARCAS; do
  id=${m%%:*}; nome=${m#*:}
  for c in "${CONJ[@]}"; do
    conj=${c%%:*}; met=${c#*:}
    arq="$OUT/$nome-$conj.json"
    met_json=$(printf '"%s",' ${met//,/ }); met_json="[${met_json%,}]"
    if [ "${VR_COLETA:-direto}" = direto ] && [ -f "$DIRETO" ]; then
      args="{\"brandId\":\"$id\",\"from\":\"$DE\",\"to\":\"$ATE\",\"metrics\":$met_json}"
      timeout 300 python3 "$DIRETO" chamar getAnalyticsDataByMetrics "$args" >"$arq.direto.json" 2>/dev/null
      if grep -q "exceeds the maximum allowed size" "$arq.direto.json" 2>/dev/null; then
        # marca com muitas peças (eventosextremos) passa do teto de 25 mil tokens do MCP: duas metades de 7 dias
        MEIO_A=$(date -d '7 days ago' +%F)T00:00:00$FUSO; MEIO_B=$(date -d '8 days ago' +%F)T23:59:59$FUSO
        timeout 300 python3 "$DIRETO" chamar getAnalyticsDataByMetrics "{\"brandId\":\"$id\",\"from\":\"$DE\",\"to\":\"$MEIO_B\",\"metrics\":$met_json}" >"$arq.d1.json" 2>/dev/null
        timeout 300 python3 "$DIRETO" chamar getAnalyticsDataByMetrics "{\"brandId\":\"$id\",\"from\":\"$MEIO_A\",\"to\":\"$ATE\",\"metrics\":$met_json}" >"$arq.d2.json" 2>/dev/null
        python3 -I -c "import json,sys; a,b=(json.load(open(p)) for p in sys.argv[1:3]); a['rows']=a['rows']+b['rows']; json.dump(a,open(sys.argv[3],'w'),ensure_ascii=False)" \
          "$arq.d1.json" "$arq.d2.json" "$arq.direto.json" 2>/dev/null || cat "$arq.d1.json" "$arq.d2.json" >"$arq.direto.json"
        rm -f "$arq.d1.json" "$arq.d2.json"
      fi
      if [ -s "$arq.direto.json" ] \
        && python3 -I -c "import json,sys; d=json.load(open(sys.argv[1])); json.dump({'ok':True,'dados':d,'linhas':len(d['rows'])},open(sys.argv[2],'w'),ensure_ascii=False)" "$arq.direto.json" "$arq.resposta.json" \
        && python3 "$RAIZ/auto/salvar_metricas.py" "$arq.resposta.json" "$arq"; then
        rm -f "$arq.direto.json"
      else
        echo "FALHA $nome $conj: leitura direta do Metricool ($(head -c 200 "$arq.direto.json" 2>/dev/null))"; falhas=$((falhas+1)); continue
      fi
    else
    pedido="Somente leitura. Chame getBrandSettings e confirme a conta, depois UMA vez getAnalyticsDataByMetrics no servidor MCP $MCP, brandId=\"$id\", from=\"$DE\", to=\"$ATE\", metrics=$met_json. Devolva exatamente o resultado JSON da ferramenta, sem resumir ou mudar os valores, dentro de {\"ok\":true,\"dados\":<JSON da ferramenta>,\"linhas\":<quantidade original de rows>}. Erro: ok=false. Não escreva arquivos e não publique."
    if printf '%s' "$pedido" | timeout 900 python3 "$RAIZ/auto/ia_motor.py" executar metricool_analise --agente --pasta "$OUT" \
      --ferramentas "mcp__${MCP}__getBrandSettings mcp__${MCP}__getAnalyticsDataByMetrics" --saida "$arq.resposta.json" >/dev/null 2>&1 \
      && python3 "$RAIZ/auto/salvar_metricas.py" "$arq.resposta.json" "$arq"; then :
    else
      echo "FALHA $nome $conj: executor/contagem não confirmados"; falhas=$((falhas+1)); continue
    fi
    fi
    if python3 -I -c "import json,sys; d=json.load(open(sys.argv[1])); assert 'rows' in d; print(len(d['rows']))" "$arq" 2>/dev/null >"$arq.n"; then
      echo "ok $nome $conj: $(cat "$arq.n") linhas"
    else
      echo "FALHA $nome $conj"; falhas=$((falhas+1))
    fi
    rm -f "$arq.n"
  done
done
echo "fim: $falhas falha(s) -> $OUT"
exit $falhas
