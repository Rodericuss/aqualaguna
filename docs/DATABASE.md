# Schema do Banco de Dados

## Tabelas

### `leituras`

Armazena cada foto enviada com o valor lido e o consumo calculado.

```sql
CREATE TABLE leituras (
  id               BIGSERIAL PRIMARY KEY,
  valor_m3         NUMERIC(10, 3) NOT NULL,         -- ex: 00123.456
  consumo_m3       NUMERIC(10, 3),                  -- diferença da leitura anterior (null na primeira)
  foto_url         TEXT,                             -- path ou URL da imagem salva
  ocr_raw          TEXT,                             -- resposta bruta do OCR (para debug)
  ocr_confianca    TEXT,                             -- "ok" | "incerto" | "manual"
  alerta           BOOLEAN NOT NULL DEFAULT false,   -- consumo anormalmente alto?
  inserido_em      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

**Notas:**
- `consumo_m3` é nulo apenas na primeira leitura (sem anterior para comparar)
- `ocr_confianca = "manual"` quando o usuário corrigiu o valor extraído
- `foto_url` pode ser um path local (desenvolvimento) ou URL de storage (produção)

---

### `tarifas`

Histórico de tarifas da Sanepar com data de vigência.

```sql
CREATE TABLE tarifas (
  id               BIGSERIAL PRIMARY KEY,
  preco_por_m3     NUMERIC(8, 4) NOT NULL,           -- R$ por m³ ex: 5.8320
  vigente_desde    DATE NOT NULL,
  inserido_em      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

**Notas:**
- Para encontrar a tarifa de um período, busque a tarifa com `vigente_desde <= data` mais recente
- Não há `vigente_ate` — a tarifa é válida até que uma nova seja inserida

**Query para tarifa vigente em uma data:**
```sql
SELECT * FROM tarifas
WHERE vigente_desde <= $1
ORDER BY vigente_desde DESC
LIMIT 1;
```

---

## Índices recomendados

```sql
-- Busca de leitura anterior (para calcular consumo)
CREATE INDEX idx_leituras_inserido_em ON leituras (inserido_em DESC);

-- Filtro por range de datas (consultas e gráficos)
CREATE INDEX idx_leituras_data ON leituras (inserido_em);

-- Tarifa vigente
CREATE INDEX idx_tarifas_vigente_desde ON tarifas (vigente_desde DESC);
```

---

## Migrations Ecto

Crie as migrations nesta ordem:

```bash
mix ecto.gen.migration create_tarifas
mix ecto.gen.migration create_leituras
mix ecto.gen.migration add_indexes
```

Nunca altere uma migration já executada. Para mudanças no schema, crie uma nova migration.

---

## Queries importantes

### Consumo de um intervalo de datas
```sql
SELECT
  DATE(inserido_em) AS dia,
  SUM(consumo_m3)   AS consumo_total,
  MAX(inserido_em)  AS ultima_leitura
FROM leituras
WHERE inserido_em BETWEEN $1 AND $2
  AND consumo_m3 IS NOT NULL
GROUP BY DATE(inserido_em)
ORDER BY dia;
```

### Média dos últimos 7 dias (para alerta)
```sql
SELECT AVG(consumo_m3)
FROM leituras
WHERE inserido_em >= NOW() - INTERVAL '7 days'
  AND consumo_m3 IS NOT NULL;
```

### Estimativa da conta do mês corrente
```sql
SELECT
  SUM(l.consumo_m3) AS consumo_mes,
  SUM(l.consumo_m3) * t.preco_por_m3 AS estimativa_reais
FROM leituras l
CROSS JOIN LATERAL (
  SELECT preco_por_m3 FROM tarifas
  WHERE vigente_desde <= l.inserido_em
  ORDER BY vigente_desde DESC
  LIMIT 1
) t
WHERE DATE_TRUNC('month', l.inserido_em) = DATE_TRUNC('month', NOW())
  AND l.consumo_m3 IS NOT NULL;
```
