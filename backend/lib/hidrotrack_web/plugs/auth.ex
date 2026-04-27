defmodule HidrotrackWeb.Plugs.Auth do
  import Plug.Conn
  import Phoenix.Controller, only: [json: 2]

  def init(opts), do: opts

  def call(conn, _opts) do
    expected = System.get_env("API_SECRET_TOKEN")

    with ["Bearer " <> token] <- get_req_header(conn, "authorization"),
         true <- expected != nil and token == expected do
      conn
    else
      _ ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "unauthorized"})
        |> halt()
    end
  end
end
