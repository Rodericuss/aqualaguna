# Requisitos do HidroTrack

## Requisitos Funcionais

### RF01 — Envio de leitura
- O usuário deve poder enviar uma foto do hidrômetro via CLI ou app Android
- O sistema deve extrair automaticamente o valor numérico do hidrômetro via OCR
- O valor extraído deve ser confirmado ou corrigido pelo usuário antes de ser salvo (exceto no modo `--force`)
- Cada leitura é associada a uma data/hora de envio

### RF02 — Cálculo de consumo
- O sistema deve calcular o consumo diário automaticamente como a diferença entre a leitura atual e a anterior
- O sistema deve calcular o consumo acumulado para qualquer intervalo de datas fornecido
- O sistema deve estimar o valor da conta com base no consumo acumulado do mês corrente e na tarifa vigente

### RF03 — Tarifas
- O sistema deve permitir cadastro de tarifas com data de vigência (R$/m³)
- O cálculo de estimativa deve usar sempre a tarifa vigente para o período consultado
- A tarifa da Sanepar deve ser configurável (não hardcoded), pois muda periodicamente

### RF04 — Visualização e consultas
- O usuário deve poder consultar o consumo de um dia específico
- O usuário deve poder consultar um intervalo de datas (ex: 2025-04-01 até 2025-04-27)
- O sistema deve agrupar e sumarizar dados do intervalo consultado:
  - Total consumido (m³)
  - Média diária (m³)
  - Estimativa de custo (R$)
  - Dia de maior consumo
- O app deve exibir gráfico de consumo diário para o intervalo selecionado

### RF05 — Alertas
- O sistema deve identificar consumo anormalmente alto (> 2x a média dos últimos 7 dias)
- O backend deve retornar flag de alerta na resposta da leitura quando detectado

### RF06 — CLI
- A CLI deve permitir as seguintes operações:
  - `hidrotrack send <arquivo>` — envia foto para leitura
  - `hidrotrack hoje` — mostra leitura e consumo do dia atual
  - `hidrotrack stats --from <data> --to <data>` — mostra relatório do período
  - `hidrotrack tarifas add --valor <R$> --desde <data>` — cadastra nova tarifa
  - `hidrotrack historico` — lista as últimas N leituras

### RF07 — App Android
- O app deve permitir abrir a câmera e enviar a foto diretamente
- O app deve exibir a leitura extraída para confirmação antes de salvar
- O app deve exibir dashboard com consumo do dia, mês e gráfico dos últimos 30 dias
- O app deve permitir selecionar intervalo de datas para análise

---

## Requisitos Não Funcionais

### RNF01 — Disponibilidade
- O backend deve ser acessível via rede (não apenas localhost) para que o app Android consiga se conectar

### RNF02 — Segurança
- A API deve exigir autenticação via token (Bearer token simples é suficiente para V1)
- Credenciais e API keys nunca devem ser commitadas no repositório

### RNF03 — Portabilidade da CLI
- A CLI deve ser compilada como um binário `escript` executável diretamente no terminal Linux (Arch Linux / Wayland)

### RNF04 — Persistência
- Os dados devem ser armazenados em PostgreSQL (Supabase ou instância própria)
- O banco deve ser versionado via Ecto Migrations

### RNF05 — OCR
- A extração do número deve usar a API de visão computacional (Google Vision API ou Anthropic Claude API com vision)
- Em caso de falha do OCR, o sistema deve solicitar entrada manual do valor ao usuário

### RNF06 — Observabilidade mínima
- Erros de OCR e falhas de leitura devem ser logados com contexto suficiente para debug
