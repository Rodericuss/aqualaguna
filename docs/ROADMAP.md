# Roadmap de Implementação

Siga esta ordem. Cada fase deve estar funcional antes de avançar para a próxima.

---

## Fase 1 — Backend: Fundação

**Objetivo:** API funcional com banco conectado, sem OCR ainda.

### Tarefas:
- [ ] Criar projeto Phoenix: `mix phx.new hidrotrack --no-html --no-assets`
- [ ] Configurar conexão com PostgreSQL (via variável `DATABASE_URL`)
- [ ] Criar migration e schema Ecto para `tarifas`
- [ ] Criar migration e schema Ecto para `leituras`
- [ ] Criar contexto `HidroTrack.Tarifas` com:
  - `criar_tarifa/1`
  - `listar_tarifas/0`
  - `tarifa_vigente_em/1` (busca tarifa para uma data)
- [ ] Criar contexto `HidroTrack.Leituras` com:
  - `registrar_leitura/1` (recebe valor_m3, calcula consumo, salva)
  - `leitura_hoje/0`
  - `leituras_por_periodo/2`
  - `historico/1`
  - `calcular_alerta/1` (compara com média 7 dias)
- [ ] Implementar rotas e controllers para todas as rotas do `API.md`
- [ ] Implementar autenticação via Bearer token (plug simples)
- [ ] Testar todos os endpoints com `curl` ou Insomnia

**Critério de aceite:** Todas as rotas do `API.md` retornam respostas corretas com valor_m3 enviado manualmente (sem foto ainda).

---

## Fase 2 — Backend: OCR

**Objetivo:** Integrar leitura automática de imagem.

### Tarefas:
- [ ] Criar módulo `HidroTrack.OCR.ClaudeVision`
- [ ] Implementar chamada à Anthropic API com a imagem em base64
- [ ] Usar o prompt definido em `ARCHITECTURE.md`
- [ ] Parsear resposta: número válido → `:ok, valor` | "INCERTO" → `:error, :incerto`
- [ ] Integrar OCR no controller de `POST /leituras`:
  - Se OCR ok → prossegue com o valor
  - Se OCR incerto e sem `valor_manual` → retorna 422
  - Se OCR incerto e com `valor_manual` → salva com `ocr_confianca: "manual"`
- [ ] Salvar imagem recebida (local em dev, configurável para storage em prod)

**Critério de aceite:** Envio de foto real do hidrômetro resulta em leitura correta salva no banco.

---

## Fase 3 — CLI

**Objetivo:** Binário de terminal funcional para todas as operações.

### Tarefas:
- [ ] Configurar `escript` no `mix.exs`
- [ ] Criar módulo `Mix.Tasks.Hidrotrack` ou `Hidrotrack.CLI.Main`
- [ ] Implementar parser de argumentos com `OptionParser`
- [ ] Implementar cliente HTTP (usar `req` ou `httpoison`)
- [ ] Implementar comandos:
  - `hidrotrack send <arquivo> [--force]`
  - `hidrotrack hoje`
  - `hidrotrack stats --from <data> --to <data>`
  - `hidrotrack historico [--limit N]`
  - `hidrotrack tarifas add --valor <R$> --desde <data>`
- [ ] Ler URL da API e token de variáveis de ambiente ou arquivo `~/.config/hidrotrack/config`
- [ ] Compilar: `mix escript.build`

**Critério de aceite:** `./hidrotrack send foto.jpg` envia foto, exibe confirmação e mostra consumo do dia.

---

## Fase 4 — App Android (Flutter)

**Objetivo:** App funcional para envio de foto e visualização de dados.

### Tarefas:
- [ ] Criar projeto Flutter: `flutter create hidrotrack_app`
- [ ] Configurar dependências no `pubspec.yaml`:
  - `dio` — cliente HTTP
  - `image_picker` — câmera e galeria
  - `fl_chart` — gráficos
  - `shared_preferences` — salvar token e URL da API localmente
- [ ] Criar serviço `ApiService` (wrapper do `dio`)
- [ ] Implementar tela de configuração (URL da API + token)
- [ ] Implementar tela de envio de foto:
  - Botão de câmera
  - Preview da imagem
  - Campo de correção manual (caso OCR incerto)
  - Botão de confirmar
- [ ] Implementar tela de dashboard:
  - Card: consumo hoje
  - Card: consumo do mês + estimativa R$
  - Gráfico de barras: últimos 30 dias (`fl_chart`)
  - Badge de alerta (vermelho) quando `alerta: true`
- [ ] Implementar tela de filtro por período:
  - Date picker para `from` e `to`
  - Exibe sumário do período
  - Exibe gráfico do período

**Critério de aceite:** App instalado no Android consegue tirar foto, confirmar leitura, ver dashboard e filtrar por período.

---

## Fase 5 — Polimento e produção

- [ ] Configurar deploy do backend (Fly.io ou Railway — ambos têm tier gratuito e suportam Elixir)
- [ ] Configurar storage de imagens (Supabase Storage ou S3)
- [ ] Adicionar seed inicial com tarifa atual da Sanepar
- [ ] Documentar como configurar a CLI (`~/.config/hidrotrack/config`)
- [ ] Gerar APK do Flutter para instalação no Android

---

## Dependências Elixir recomendadas

Adicionar ao `mix.exs`:

```elixir
{:phoenix, "~> 1.7"},
{:ecto_sql, "~> 3.11"},
{:postgrex, "~> 0.18"},
{:req, "~> 0.5"},          # cliente HTTP (OCR + CLI)
{:jason, "~> 1.4"},        # JSON
{:plug_cowboy, "~> 2.7"}
```

## Dependências Flutter recomendadas

Adicionar ao `pubspec.yaml`:

```yaml
dependencies:
  dio: ^5.4.0
  image_picker: ^1.0.7
  fl_chart: ^0.68.0
  shared_preferences: ^2.2.3
  intl: ^0.19.0             # formatação de datas e moeda
```
