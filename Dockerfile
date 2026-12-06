# pega-oferta (https://github.com/matheusmongarde/pega-oferta, MIT) — imagem única para painel + WhatsApp (Baileys).
# O repositório não publica imagem; este Dockerfile baixa o código do commit fixo (PEGA_REF) e monta tudo.
# O mesmo contexto serve para os 3 serviços do stack (web, whatsapp, coletor); o que muda é o comando.
FROM node:22.22-alpine

ARG PEGA_REF=ee30574608d90252b7a7db56efda8698c2dad7ea
# Domínio público (vira NEXT_PUBLIC_APP_URL no build). Só é usado nos links curtos e no cookie Secure.
ARG NEXT_PUBLIC_APP_URL=https://ofertas.bhlinux.com.br

ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    NEXT_PUBLIC_APP_URL=${NEXT_PUBLIC_APP_URL}

WORKDIR /app

# Código do commit fixo (sem git na imagem).
RUN wget -qO /tmp/src.tgz "https://github.com/matheusmongarde/pega-oferta/archive/${PEGA_REF}.tar.gz" \
 && tar -xzf /tmp/src.tgz --strip-components=1 -C /app \
 && rm /tmp/src.tgz

# Painel (Next.js). As devDependencies ficam: o next.config.ts e o build precisam do typescript.
RUN NODE_ENV=development npm ci --no-audit --no-fund && npm run build

# Serviço do WhatsApp (roda com tsx, que é devDependency dele).
RUN cd servicos/whatsapp && NODE_ENV=development npm ci --no-audit --no-fund

# /data/dados  = banco SQLite do painel (PEGA_DADOS_DIR)
# /data/whatsapp = sessões do WhatsApp e arquivos de estado (o serviço grava em relação à pasta atual)
RUN mkdir -p /data/dados /data/whatsapp && chown -R node:node /data /app/.next

USER node
EXPOSE 3000 4320
CMD ["npx", "next", "start", "-H", "0.0.0.0", "-p", "3000"]
