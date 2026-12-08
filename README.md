# Psique

> **Projeto arquivado em 08/12/2026.** Não está mais no ar. Este repositório tem tudo para reativá-lo.

Portal de consulta ao acervo de Referências Técnicas do CREPOP (Conselho Federal de Psicologia): busca por palavra nas publicações, com a página exata para citar, edições e versões preservadas, e privacidade por padrão. Projeto integrador de Banco de Dados (EC4, SETREM 2026-2).

## O que está guardado aqui

| O quê | Onde |
|---|---|
| Código (API, web, migrações) | `api/`, `web/`, `db/` |
| Os 41 PDFs do acervo (documentos públicos do CFP/CREPOP) | `dados/acervo/` |
| Banco pronto: publicações, páginas, eixos, leis | `arquivo/psique-acervo.dump` |
| Documentação e apresentações | `docs/` |

**Não está aqui, de propósito:** senhas, `.env`, credencial do túnel, contas de usuário, listas de leitura e histórico de consultas.

## Reativar, passo a passo

### 1. Requisitos
Linux com Docker e Docker Compose v2, `git`, `openssl`, cerca de 2 GB de RAM e 3 GB de disco.

### 2. Baixar
```bash
git clone <URL-DESTE-REPOSITORIO> psique && cd psique
```

### 3. Subir tudo
```bash
bash scripts/restaurar.sh
```
O script cria o `.env` com senhas novas, constrói as imagens, restaura o banco, prepara os PDFs, sobe o site e cria o administrador.

Confira e pegue a senha do administrador:
```bash
curl -s http://127.0.0.1:8098/api/saude     # {"ok":true}
grep ^ADMIN_ .env
```

Abra **http://localhost:8098** (o cookie de sessão só funciona em `localhost` ou HTTPS). De outro computador:
```bash
ssh -L 8098:127.0.0.1:8098 usuario@SEU_SERVIDOR
```

### 4. Publicar na internet (opcional)
Precisa do `cloudflared` no host, já logado no seu domínio (`cloudflared tunnel login`).
1. Em `scripts/criar-tunel.sh`, ajuste `HOST` para o seu endereço, e o mesmo em `hostname` de `deploy/cloudflared.yml`.
2. `bash scripts/criar-tunel.sh`
3. `docker compose up -d tunnel`

### 5. Extras (opcionais)
- **Sugestão de eixos por IA:** Ollama no host com `ollama pull qwen2.5:3b`, depois `docker compose run --rm cli python -m app.ingest.cli sugerir-eixos`.
- **Vigia de carga:** `bash ops/instalar-vigia.sh` (ele espera o projeto em `~/projects/psique`).
- **Testes:** `docker compose run --rm cli python -m pytest -q`
- **Reconstruir o banco só a partir dos PDFs:** veja [07-deploy-e-seguranca](docs/07-deploy-e-seguranca.md).

## Documentação

| Documento | Conteúdo |
|---|---|
| [00-COMO-USAR](docs/00-COMO-USAR.md) | Guia simples: usar por perfil, operar o servidor, backup, o que fazer se cair |
| [01-visao-geral](docs/01-visao-geral.md) | Problema, perfis, o que o portal faz, números reais |
| [02-arquitetura](docs/02-arquitetura.md) | Containers, fluxo da busca, escolhas e comparação com o repositório de referência |
| [03-guia-do-codigo](docs/03-guia-do-codigo.md) | Mapa de pastas e onde mexer para cada mudança |
| [04-modelo-de-dados](docs/04-modelo-de-dados.md) | DER, modelo lógico, dicionário de dados, gatilhos, papéis do banco, busca FTS |
| [05-regras-e-decisoes](docs/05-regras-e-decisoes.md) | As quatro tensões do relatório e como cada regra de negócio é garantida |
| [06-api](docs/06-api.md) | Endpoints, perfis, entradas e saídas |
| [07-deploy-e-seguranca](docs/07-deploy-e-seguranca.md) | Subir do zero, segredos, túnel, camadas de segurança, limites |
| [08-testes](docs/08-testes.md) | O que cada teste cobre, como rodar, desempenho |
| [09-rastreabilidade](docs/09-rastreabilidade.md) | Requisito, tabela, código e teste dos 23 requisitos |
| [10-auditoria-seguranca](docs/10-auditoria-seguranca.md) | Achados de segurança por severidade e correções |
| [Apresentação](docs/apresentacao/Psique-apresentacao.pdf) | Slides do projeto (fonte em `docs/apresentacao/slides.html`) |
| [Apresentação de Banco de Dados](docs/apresentacao/banco-de-dados/Psique-BD.pdf) | Slides da disciplina |

## Stack

PostgreSQL 16 (busca em texto completo `pt_unaccent`) · FastAPI + SQLAlchemy 2 + Alembic (Python 3.12) · React 18 + Vite + TypeScript + pdf.js · nginx · Docker Compose · túnel Cloudflare.
