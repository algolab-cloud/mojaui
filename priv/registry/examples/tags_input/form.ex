defmodule MojaUI.Examples.TagsInput.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.TagsInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "In a form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The tags are sent with the form and checked by the server.")

  @impl true
  def mount(socket) do
    {:ok, assign(socket, tick: 0, saved: nil, form: to_form(%{"tags" => []}, as: "post"))}
  end

  @impl true
  def handle_event("validate", %{"post" => params}, socket) do
    {:noreply, assign(socket, saved: nil, form: changed_form(params))}
  end

  def handle_event("save", %{"post" => params}, socket) do
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)
    saved = if errors(params) == [], do: tags(params)

    {:noreply, assign(socket, saved: saved, form: changed_form(params))}
  end

  defp changed_form(params),
    do: to_form(%{"tags" => tags(params)}, as: "post", errors: shown_errors(params))

  # The list arrives with one empty string when there is no tag.
  defp tags(params), do: params |> Map.get("tags", []) |> Enum.reject(&(&1 == ""))

  defp errors(params) do
    if tags(params) == [], do: [tags: {"can't be blank", []}], else: []
  end

  # An error shows only once the field has been used.
  defp shown_errors(%{"_unused_tags" => _}), do: []
  defp shown_errors(params), do: errors(params)

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-4"
      >
        <.field
          :let={c}
          field={@form[:tags]}
          label={dgettext("examples", "Topics")}
          description={dgettext("examples", "Enter or a comma adds one.")}
        >
          <.tags_input {c} max={5} />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Save")}</.button>
        <p :if={@saved} id={"#{@id}-saved"} role="status" class="text-sm font-medium">
          {dgettext("examples", "Saved:")} {Enum.join(@saved, ", ")}
        </p>
      </.form>
    </div>
    """
  end
end
