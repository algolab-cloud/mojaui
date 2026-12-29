defmodule MojaUI.Examples.FilterBuilder.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterBuilder

  @fields [
    %{
      id: "status",
      label: "الحالة",
      type: "select",
      options: [{"مدفوع", "paid"}, {"متأخر", "late"}]
    },
    %{id: "name", label: "الاسم", type: "text"}
  ]

  @impl true
  def title, do: dgettext("examples", "Right to left")

  @impl true
  def description,
    do: dgettext("examples", "The chips begin on the right, and the arrow back turns.")

  @impl true
  def mount(socket) do
    first = %{"id" => "a", "field" => "status", "operator" => "is", "value" => "late"}
    {:ok, assign(socket, filter: %{"filters" => [first]})}
  end

  @impl true
  def handle_event("filter", params, socket),
    do: {:noreply, assign(socket, filter: cast(params, @fields))}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, fields: @fields)

    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-2xl">
      <.filter_builder
        id="rtl-filter"
        fields={@fields}
        value={@filter}
        on_change="filter"
        target={@myself}
        label="عوامل التصفية"
        add_text="إضافة عامل"
      />
    </div>
    """
  end
end
