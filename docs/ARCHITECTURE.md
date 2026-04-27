# Arquitetura do HidroTrack

## Visão Geral

```
[Foto do hidrômetro]
        │
        ▼
  ┌─────────────────────────────┐
  │     Backend (Elixir/Phoenix) │
  │                             │
  │  ┌─────────┐  ┌──────────┐  │
  │  │ OCR     │  │ Business │  │
  │  │ Service │  │  Logic   │  │
  │  └─────────┘  └──────────┘  │
  │         │          │        │
  │         └────┬─────┘        │
  │              ▼              │
  │        ┌──────────┐         │
  │        │PostgreSQL│         │
  │        └──────────┘         │
  └─────────────────────────────┘
        │              │
        ▼              ▼
      CLI           App Android
   (escript)         (Flutter)
```

O backend é o único dono da lógica de negócio. CLI e app são clientes burros que apenas enviam requisições e exibem respostas.

---

## Decisões de Stack

### Backend: Elixir + Phoenix

**Por quê Elixir:**
- Projeto de aprendizado — Elixir é o alvo de estudo
- Supervisores OTP permitem agendar lembretes e processar OCR assincronamente de forma nativa, sem precisar de ferramentas externas como Celery/Redis
- Pattern matching torna o parsing de respostas da API de OCR mais expressivo

**Por quê Phoenix:**
- Framework web maduro e idiomático para Elixir
- Phoenix tem suporte excelente a uploads de arquivo via `Plug.Upload`
- Geração de contextos via `mix phx.gen.context` acelera o desenvolvimento

**Estrutura de contextos Phoenix:**
```
lib/hidrotrack/
├── leituras/         # contexto de leituras e consumo
├── tarifas/          # contexto de tarifas
├── ocr/              # serviço de OCR (wrapper da API externa)
└── alertas/          # lógica de detecção de anomalia
```

### Banco: PostgreSQL via Supabase

**Por quê não SQLite:**
- CLI (computador) e app Android (celular) precisam do mesmo banco centralizado
- SQLite é local por natureza

**Por quê Supabase:**
- PostgreSQL gerenciado com tier gratuito generoso
- Painel web para visualizar dados durante desenvolvimento
- Fácil de migrar para instância própria futuramente

### OCR: Claude API (vision) ou Google Vision API

**Opção recomendada para V1: Claude API**
- Você já tem acesso
- Lida bem com imagens de baixa qualidade e ângulos variados
- Prompt pode ser ajustado para extrair especificamente o número do hidrômetro

**Prompt base para OCR:**
```
Analise esta imagem de um hidrômetro de água.
Extraia APENAS o número da leitura atual exibida no display/contador.
Responda SOMENTE com o número, sem texto adicional.
Exemplo de resposta esperada: 00123.456
Se não conseguir identificar o número com clareza, responda: INCERTO
```

**Fallback:** Se o OCR retornar `INCERTO`, a API retorna status 422 e o cliente solicita entrada manual ao usuário.

### CLI: Elixir escript

**O que é escript:**
`escript` é um mecanismo do Elixir que compila seu projeto num único binário executável. Não precisa do Elixir instalado na máquina de destino (o BEAM runtime é embutido).

```bash
mix escript.build
# gera ./hidrotrack
./hidrotrack send foto.jpg
```

### App: Flutter

**Por quê Flutter e não React Native:**
- Sem experiência mobile prévia — Dart é mais simples de aprender que JS + React
- Flutter tem pacotes prontos e bem mantidos: `image_picker`, `fl_chart`, `dio` (HTTP)
- Performance nativa no Android

---

## Fluxo de uma leitura (happy path)

```
1. Usuário envia POST /api/leituras com a imagem
2. Phoenix salva a imagem temporariamente
3. OCR.Service envia a imagem para a Claude API
4. Retorna o número extraído
5. Leituras.Context calcula consumo (leitura_atual - leitura_anterior)
6. Verifica alerta de consumo anormal (> 2x média 7 dias)
7. Salva no banco
8. Retorna JSON com leitura, consumo, alerta e estimativa do mês
```

---

## Variáveis de Ambiente necessárias

```bash
# Backend
DATABASE_URL=postgresql://user:pass@host/hidrotrack
ANTHROPIC_API_KEY=sk-ant-...
API_SECRET_TOKEN=token-para-autenticar-cli-e-app

# Opcional
PHX_HOST=seu-dominio.com
PORT=4000
```
