#!/usr/bin/env bash
# Reativa o Psique do zero a partir deste repositório. Uso: bash scripts/restaurar.sh
# Pede o e-mail do administrador; gera as senhas e grava em .env (chmod 600).
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  : "${ADMIN_EMAIL:=}"; [ -n "$ADMIN_EMAIL" ] || read -rp "E-mail do administrador: " ADMIN_EMAIL
  seg(){ openssl rand -hex 32; }
  umask 077
  sed -e "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(seg)/" -e "s/^APP_DB_PASSWORD=.*/APP_DB_PASSWORD=$(seg)/" \
      -e "s/^SECRET_KEY=.*/SECRET_KEY=$(seg)/" -e "s/^ADMIN_EMAIL=.*/ADMIN_EMAIL=$ADMIN_EMAIL/" \
      -e "s/^ADMIN_SENHA=.*/ADMIN_SENHA=$(openssl rand -hex 12)/" .env.example > .env
  echo ".env criado. A senha do administrador está em ADMIN_SENHA."
fi
porta_pedida=${HTTP_PORT:-}
set -a; . ./.env; set +a
[ -z "$porta_pedida" ] || export HTTP_PORT=$porta_pedida

docker compose build api web
docker compose up -d --wait db

if [ "$(docker compose exec -T db psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Atc "select to_regclass('public.publicacao') is not null")" = f ]; then
  docker compose exec -T db pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" --no-owner --exit-on-error < arquivo/psique-acervo.dump
  echo "banco restaurado"
else
  echo "o banco já tem dados: não restaurei por cima"
fi

# PDFs: a aplicação os lê por hash em dados/versoes (usuário 10001 do contêiner)
mkdir -p dados/versoes
docker compose run --rm -T --user root cli sh -c '
  for f in /pdfs/*.pdf; do h=$(sha256sum "$f" | cut -d" " -f1); [ -f /versoes/$h.pdf ] || cp "$f" /versoes/$h.pdf; done
  chown -R 10001:10001 /versoes; chmod 750 /versoes'

docker compose up -d web backup
docker compose run --rm -T cli python -m app.ingest.cli seed
echo "Pronto: http://127.0.0.1:${HTTP_PORT:-8098}  (publicar na internet: veja o README, passo 4)"
