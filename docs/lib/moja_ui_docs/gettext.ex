defmodule MojaUIDocs.Gettext do
  @moduledoc """
  Gettext backend for the docs site's own text (navigation, guides, examples).
  """
  use Gettext.Backend, otp_app: :moja_ui_docs, priv: "priv/gettext"
end
