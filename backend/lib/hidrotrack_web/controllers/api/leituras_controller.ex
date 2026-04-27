defmodule HidrotrackWeb.API.LeiturasController do
  use HidrotrackWeb, :controller
  alias Hidrotrack.Leituras

  def create(conn, params) do
    valor_manual = params["valor_manual"]

    attrs = %{
      valor_m3: valor_manual,
      ocr_confianca: "manual",
      ocr_raw: nil,
      foto_url: nil
    }

    if is_nil(valor_manual) do
      conn
      |> put_status(:unprocessable_entity)
      |> json(%{
        error: "params_invalidos",
        mensagem: "valor_manual é obrigatório nesta fase (OCR ainda não implementado)"
      })
    else
      case Leituras.registrar_leitura(attrs) do
        {:ok, %{leitura: leitura, estimativa_mes: est}} ->
          conn
          |> put_status(:created)
          |> json(leitura_criada_json(leitura, est))

        {:error, changeset} ->
          conn
          |> put_status(:unprocessable_entity)
          |> json(%{error: "leitura_invalida", details: format_errors(changeset)})
      end
    end
  end

  def hoje(conn, _params) do
    case Leituras.leitura_hoje() do
      nil ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "sem_leitura_hoje"})

      leitura ->
        json(conn, leitura_json(leitura))
    end
  end

  def index(conn, params) do
    with {:ok, from_date} <- parse_date(params["from"]),
         {:ok, to_date} <- parse_date(params["to"]) do
      {leituras, sumario} = Leituras.leituras_por_periodo(from_date, to_date)

      json(conn, %{
        periodo: %{from: from_date, to: to_date},
        sumario: sumario,
        leituras: Enum.map(leituras, &leitura_periodo_json/1)
      })
    else
      _ ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: "params_invalidos", mensagem: "from e to são obrigatórios (ISO 8601)"})
    end
  end

  def historico(conn, params) do
    limit = String.to_integer(params["limit"] || "10")
    leituras = Leituras.historico(limit)
    json(conn, %{leituras: Enum.map(leituras, &leitura_json/1)})
  end

  defp leitura_criada_json(l, est) do
    %{
      id: l.id,
      valor_m3: l.valor_m3,
      consumo_m3: l.consumo_m3,
      ocr_confianca: l.ocr_confianca,
      alerta: l.alerta,
      inserido_em: l.inserido_em,
      estimativa_mes: %{
        consumo_acumulado_m3: est.consumo_acumulado_m3,
        valor_reais: est.valor_reais,
        tarifa_utilizada: est.tarifa_utilizada
      }
    }
  end

  defp leitura_json(l) do
    %{
      id: l.id,
      valor_m3: l.valor_m3,
      consumo_m3: l.consumo_m3,
      alerta: l.alerta,
      inserido_em: l.inserido_em
    }
  end

  defp leitura_periodo_json(l) do
    %{
      dia: DateTime.to_date(l.inserido_em),
      consumo_m3: l.consumo_m3,
      valor_m3: l.valor_m3,
      alerta: l.alerta
    }
  end

  defp parse_date(nil), do: :error

  defp parse_date(str) do
    case Date.from_iso8601(str) do
      {:ok, d} -> {:ok, d}
      _ -> :error
    end
  end

  defp format_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {k, v}, acc ->
        String.replace(acc, "%{#{k}}", to_string(v))
      end)
    end)
  end
end
