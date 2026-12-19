defmodule MojaUIDocsWeb.RegistryController do
  @moduledoc """
  Serves `priv/registry/registry.json` at `/r/registry.json`, for tools.
  """
  use MojaUIDocsWeb, :controller

  def show(conn, _params) do
    conn
    |> put_resp_content_type("application/json")
    |> put_resp_header("access-control-allow-origin", "*")
    |> send_resp(200, MojaUIDocs.Registry.raw())
  end
end
