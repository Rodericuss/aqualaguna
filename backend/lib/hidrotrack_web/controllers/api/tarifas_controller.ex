defmodule HidrotrackWeb.API.TarifasController do
  use HidrotrackWeb, :controller
  alias Hidrotrack.Tarifas

  def index(conn, _params) do
    tarifas = Tarifas.listar_tarifas()
    json(conn, %{tarifas: Enum.map(tarifas, &tarifa_json/1)})
  end

  def create(conn, params) do
    case Tarifas.criar_tarifa(params) do
      {:ok, tarifa} ->
        conn
        |> put_status(:created)
        |> json(tarifa_json(tarifa))

      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{error: "params_invalidos", details: format_errors(changeset)})
    end
  end

  defp tarifa_json(t) do
    %{
      id: t.id,
      preco_por_m3: t.preco_por_m3,
      vigente_desde: t.vigente_desde,
      inserido_em: t.inserido_em
    }
  end

  defp format_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {k, v}, acc ->
        String.replace(acc, "%{#{k}}", to_string(v))
      end)
    end)
  end
end
