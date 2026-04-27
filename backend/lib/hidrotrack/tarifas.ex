defmodule Hidrotrack.Tarifas do
  import Ecto.Query
  alias Hidrotrack.Repo
  alias Hidrotrack.Tarifas.Tarifa

  def criar_tarifa(attrs) do
    %Tarifa{}
    |> Tarifa.changeset(attrs)
    |> Repo.insert()
  end

  def listar_tarifas do
    Repo.all(from t in Tarifa, order_by: [desc: t.vigente_desde])
  end

  def tarifa_vigente_em(data) do
    Repo.one(
      from t in Tarifa,
        where: t.vigente_desde <= ^data,
        order_by: [desc: t.vigente_desde],
        limit: 1
    )
  end
end
