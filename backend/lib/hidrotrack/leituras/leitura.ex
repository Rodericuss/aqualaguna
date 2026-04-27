defmodule Hidrotrack.Leituras.Leitura do
  use Ecto.Schema
  import Ecto.Changeset

  schema "leituras" do
    field :valor_m3, :decimal
    field :consumo_m3, :decimal
    field :foto_url, :string
    field :ocr_raw, :string
    field :ocr_confianca, :string
    field :alerta, :boolean, default: false
    field :inserido_em, :utc_datetime, autogenerate: false
  end

  def changeset(leitura, attrs) do
    leitura
    |> cast(attrs, [:valor_m3, :consumo_m3, :foto_url, :ocr_raw, :ocr_confianca, :alerta])
    |> validate_required([:valor_m3])
    |> validate_number(:valor_m3, greater_than_or_equal_to: 0)
    |> validate_inclusion(:ocr_confianca, ["ok", "incerto", "manual"])
  end
end
