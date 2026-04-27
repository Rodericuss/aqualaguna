defmodule Hidrotrack.Repo.Migrations.AddIndexes do
  use Ecto.Migration

  def change do
    create index(:leituras, [:inserido_em])
    create index(:tarifas, [:vigente_desde])
  end
end
