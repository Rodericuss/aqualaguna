defmodule HidrotrackWeb.Router do
  use HidrotrackWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
    plug HidrotrackWeb.Plugs.Auth
  end

  scope "/api", HidrotrackWeb.API do
    pipe_through :api

    post "/leituras", LeiturasController, :create
    get "/leituras/hoje", LeiturasController, :hoje
    get "/leituras/historico", LeiturasController, :historico
    get "/leituras", LeiturasController, :index

    post "/tarifas", TarifasController, :create
    get "/tarifas", TarifasController, :index
  end

  # Enable Swoosh mailbox preview in development
  if Application.compile_env(:hidrotrack, :dev_routes) do

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
