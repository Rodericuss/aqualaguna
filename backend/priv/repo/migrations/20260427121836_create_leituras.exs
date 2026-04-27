defmodule Hidrotrack.Repo.Migrations.CreateLeituras do
  use Ecto.Migration

  def change do
    create table(:leituras) do
      add :valor_m3, :decimal, precision: 10, scale: 3, null: false
      add :consumo_m3, :decimal, precision: 10, scale: 3
      add :foto_url, :text
      add :ocr_raw, :text
      add :ocr_confianca, :string
      add :alerta, :boolean, null: false, default: false

      timestamps(type: :utc_datetime, updated_at: false, inserted_at: :inserido_em)
    end
  end
end
