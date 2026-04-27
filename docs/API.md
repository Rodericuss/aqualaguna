# Contrato da API REST

## Autenticação

Todas as rotas exigem header:
```
Authorization: Bearer <API_SECRET_TOKEN>
```

Retorno em caso de token inválido:
```json
HTTP 401
{ "error": "unauthorized" }
```

---

## Base URL

```
http://localhost:4000/api      (desenvolvimento)
https://seu-dominio.com/api   (produção)
```

---

## Rotas

### POST /leituras
Envia uma foto do hidrômetro para leitura e registro.

**Request:** `multipart/form-data`
```
foto        : arquivo de imagem (jpg/png)
valor_manual: (opcional) número em caso de override do OCR
```

**Response 201 — leitura criada:**
```json
{
  "id": 42,
  "valor_m3": 123.456,
  "consumo_m3": 0.312,
  "ocr_confianca": "ok",
  "alerta": false,
  "inserido_em": "2025-04-27T08:30:00Z",
  "estimativa_mes": {
    "consumo_acumulado_m3": 4.821,
    "valor_reais": 28.12,
    "tarifa_utilizada": 5.832
  }
}
```

**Response 422 — OCR incerto (sem valor_manual):**
```json
{
  "error": "ocr_incerto",
  "mensagem": "Não foi possível extrair o número com clareza. Envie novamente com valor_manual.",
  "ocr_raw": "INCERTO"
}
```

---

### GET /leituras/hoje
Retorna a leitura do dia atual.

**Response 200:**
```json
{
  "id": 42,
  "valor_m3": 123.456,
  "consumo_m3": 0.312,
  "alerta": false,
  "inserido_em": "2025-04-27T08:30:00Z"
}
```

**Response 404 — sem leitura hoje:**
```json
{ "error": "sem_leitura_hoje" }
```

---

### GET /leituras?from=<data>&to=<data>
Retorna leituras e sumário de um intervalo de datas.

**Query params:**
```
from : data início (ISO 8601, ex: 2025-04-01)
to   : data fim    (ISO 8601, ex: 2025-04-27)
```

**Response 200:**
```json
{
  "periodo": {
    "from": "2025-04-01",
    "to": "2025-04-27"
  },
  "sumario": {
    "total_m3": 8.432,
    "media_diaria_m3": 0.312,
    "dia_maior_consumo": "2025-04-15",
    "maior_consumo_m3": 0.621,
    "estimativa_reais": 49.16
  },
  "leituras": [
    {
      "dia": "2025-04-01",
      "consumo_m3": 0.298,
      "valor_m3": 115.234,
      "alerta": false
    }
  ]
}
```

---

### GET /leituras/historico?limit=<n>
Retorna as últimas N leituras.

**Query params:**
```
limit : número de registros (default: 10, max: 100)
```

**Response 200:**
```json
{
  "leituras": [
    {
      "id": 42,
      "valor_m3": 123.456,
      "consumo_m3": 0.312,
      "alerta": false,
      "inserido_em": "2025-04-27T08:30:00Z"
    }
  ]
}
```

---

### POST /tarifas
Cadastra uma nova tarifa.

**Request:** `application/json`
```json
{
  "preco_por_m3": 5.8320,
  "vigente_desde": "2025-01-01"
}
```

**Response 201:**
```json
{
  "id": 3,
  "preco_por_m3": 5.832,
  "vigente_desde": "2025-01-01",
  "inserido_em": "2025-04-27T10:00:00Z"
}
```

---

### GET /tarifas
Lista todas as tarifas cadastradas.

**Response 200:**
```json
{
  "tarifas": [
    {
      "id": 3,
      "preco_por_m3": 5.832,
      "vigente_desde": "2025-01-01"
    }
  ]
}
```

---

## Códigos de erro padronizados

| HTTP | `error`            | Situação                              |
|------|--------------------|---------------------------------------|
| 400  | `params_invalidos` | Parâmetros ausentes ou mal formatados |
| 401  | `unauthorized`     | Token ausente ou inválido             |
| 404  | `nao_encontrado`   | Recurso não existe                    |
| 422  | `ocr_incerto`      | OCR não conseguiu extrair o número    |
| 422  | `leitura_invalida` | Valor menor que a leitura anterior    |
| 500  | `erro_interno`     | Erro inesperado no servidor           |
