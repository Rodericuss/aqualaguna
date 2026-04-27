defmodule Hidrotrack.Tarifas.Tarifa do
  use Ecto.Schema
  import Ecto.Changeset

  schema "tarifas" do
    field :preco_por_m3, :decimal
    field :vigente_desde, :date
    field :inserido_em, :utc_datetime, autogenerate: false
  end

  def changeset(tarifa, attrs) do
    tarifa
    |> cast(attrs, [:preco_por_m3, :vigente_desde])
    |> validate_required([:preco_por_m3, :vigente_desde])
    |> validate_number(:preco_por_m3, greater_than: 0)
  end
end
