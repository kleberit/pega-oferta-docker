# pega-oferta-docker

Imagem Docker do [pega-oferta](https://github.com/matheusmongarde/pega-oferta) (MIT), que não publica imagem própria.
O `Dockerfile` baixa o código do commit fixo em `PEGA_REF` e monta painel (Next.js) + serviço de WhatsApp (Baileys).
O workflow publica em `ghcr.io/<dono>/pega-oferta:<7 primeiros caracteres do commit>`.

Para atualizar: trocar `PEGA_REF` no Dockerfile pelo novo commit e dar push.
