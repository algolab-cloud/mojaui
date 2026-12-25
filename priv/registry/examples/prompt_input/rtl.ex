defmodule MojaUI.Examples.PromptInput.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup
  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The tools and the button change sides with the page.")

  @impl true
  def handle_event("ask", _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-lg">
      <.prompt_input
        id={"#{@id}-ask"}
        on_submit="ask"
        target={@myself}
        label="رسالة"
        placeholder="اكتب رسالة…"
        send_label="إرسال"
      >
        <:tools>
          <.input_group_button size="icon-sm" label="إضافة ملف"><.icon name="paperclip" /></.input_group_button>
        </:tools>
      </.prompt_input>
    </div>
    """
  end
end
