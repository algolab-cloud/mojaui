defmodule MojaUI.Examples.Spinner.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The words follow the spinner from the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <p id={@id} dir="rtl" lang="ar" class="flex items-center gap-2 text-sm">
      <.spinner label="جارٍ التحميل" />{"جارٍ تجهيز الطلب"}
    </p>
    """
  end
end
