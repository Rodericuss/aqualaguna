defmodule Hidrotrack.Repo.Migrations.CreateTarifas do
  use Ecto.Migration

  def change do
    create table(:tarifas) do
      add :preco_por_m3, :decimal, precision: 8, scale: 4, null: false
      add :vigente_desde, :date, null: false

      timestamps(type: :utc_datetime, updated_at: false, inserted_at: :inserido_em)
    end
  end
end
