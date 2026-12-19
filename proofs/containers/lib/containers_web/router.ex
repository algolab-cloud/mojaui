defmodule ContainersWeb.Router do
  use ContainersWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {ContainersWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", ContainersWeb do
    pipe_through :browser

    live "/", LabLive
    live "/other", OtherLive
  end

  # Other scopes may use custom stacks.
  # scope "/api", ContainersWeb do
  #   pipe_through :api
  # end
end
