defmodule Hidrotrack.Repo do
  use Ecto.Repo,
    otp_app: :hidrotrack,
    adapter: Ecto.Adapters.Postgres
end
