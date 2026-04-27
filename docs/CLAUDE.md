# HidroTrack — Instruções para o Claude Code

## O que é este projeto

HidroTrack é um sistema para monitoramento de consumo de água via leitura automática de hidrômetros da Sanepar.

O usuário fotografa o cavalete de água diariamente. O sistema extrai o número via OCR, persiste no banco, calcula o consumo e expõe os dados via API REST — consumida por uma CLI e um app Android.

## Estrutura do repositório

```
hidrotrack/
├── backend/          # Elixir + Phoenix (API REST)
├── cli/              # Elixir escript (cliente de terminal)
├── app/              # Flutter (Android)
└── docs/             # Esta pasta com os MDs de orientação
    ├── CLAUDE.md         ← você está aqui
    ├── REQUIREMENTS.md   ← requisitos funcionais e não funcionais
    ├── ARCHITECTURE.md   ← decisões de arquitetura e stack
    ├── DATABASE.md       ← schema do banco de dados
    ├── API.md            ← contrato da API REST
    └── ROADMAP.md        ← ordem de implementação sugerida
```

## Como usar estes documentos

Leia os arquivos nesta ordem antes de implementar qualquer coisa:

1. `REQUIREMENTS.md` — entenda o que o sistema deve fazer
2. `ARCHITECTURE.md` — entenda as decisões técnicas e por quê
3. `DATABASE.md` — entenda o modelo de dados
4. `API.md` — entenda o contrato entre backend e clientes
5. `ROADMAP.md` — siga a ordem de implementação

## Princípios gerais

- **Backend é o núcleo.** CLI e app são apenas clientes da API. Toda lógica de negócio vive no backend.
- **Não duplique lógica.** Cálculo de consumo, validações e regras de tarifa ficam exclusivamente no backend.
- **API first.** Implemente e teste a API antes de tocar em CLI ou app.
- **Migrations versionadas.** Todo schema change deve ser feito via Ecto Migration, nunca diretamente no banco.
- **Variáveis de ambiente para segredos.** Nunca hardcode de API keys, credenciais de banco ou tokens.
