defmodule MojaUIDocsWeb.Router do
  use MojaUIDocsWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug MojaUIDocsWeb.Plugs.Locale
    plug MojaUIDocsWeb.Plugs.SiteTheme
    plug :put_root_layout, html: {MojaUIDocsWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  # The example routes have no chrome: the example only, on `bg-background`.
  pipeline :example do
    plug :put_root_layout, html: {MojaUIDocsWeb.Layouts, :example_root}
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", MojaUIDocsWeb do
    pipe_through :browser

    live_session :docs, on_mount: MojaUIDocsWeb.Plugs.Locale do
      live "/", HomeLive
      live "/blocks", BlocksLive
      live "/blocks/:group", BlocksLive
      live "/charts/:type", ChartsLive
      live "/colors", ColorsLive
      live "/examples/:page", ShowcaseLive
      live "/docs/:page", GuideLive
      live "/components", ComponentsLive
      live "/components/:name", ComponentLive
      live "/themes", ThemesLive
      live "/themes/:preset", ThemesLive
    end

    get "/docs", SiteController, :docs
    get "/theme/:code/moja_ui.css", ThemeController, :download
    post "/theme/:code/use", ThemeController, :use_here
    post "/theme/stop", ThemeController, :stop
  end

  scope "/", MojaUIDocsWeb do
    pipe_through [:browser, :example]

    live_session :examples,
      on_mount: MojaUIDocsWeb.Plugs.Locale,
      root_layout: {MojaUIDocsWeb.Layouts, :example_root} do
      live "/examples/:component/:example", ExampleLive
      live "/theme-preview/:scene", ThemePreviewLive
    end
  end

  scope "/", MojaUIDocsWeb do
    get "/llms.txt", SiteController, :llms
    get "/sitemap.xml", SiteController, :sitemap
    get "/robots.txt", SiteController, :robots
  end

  scope "/r", MojaUIDocsWeb do
    pipe_through :api

    get "/registry.json", RegistryController, :show
  end
end
