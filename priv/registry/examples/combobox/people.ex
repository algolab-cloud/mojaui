defmodule MojaUI.Examples.Combobox.People do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.Combobox

  def title, do: dgettext("examples", "Options with more than text")

  def description,
    do:
      dgettext(
        "examples",
        "A slot draws each option. Typing also matches its keywords, here the user name."
      )

  def render(assigns) do
    assigns =
      assign(assigns, :people, [
        person("Amina Juma", "amina", dgettext("examples", "Owner")),
        person("Baraka Mushi", "baraka", dgettext("examples", "Editor")),
        person("Neema Kileo", "neema.k", dgettext("examples", "Editor")),
        person("Juma Salim", "jsalim", dgettext("examples", "Viewer"))
      ])

    ~H"""
    <div id={@id} class="p-6">
      <.combobox
        id="people-assignee"
        name="assignee"
        label={dgettext("examples", "Assignee")}
        placeholder={dgettext("examples", "Choose a person")}
        options={@people}
        class="w-[280px]"
      >
        <:item :let={person}>
          <.avatar class="size-7">
            <.avatar_fallback class="text-xs">{person.initials}</.avatar_fallback>
          </.avatar>
          <span class="flex min-w-0 flex-col">
            <span class="truncate">{person.label}</span>
            <span class="truncate text-xs text-muted-foreground">@{person.value}</span>
          </span>
          <span class="ms-auto text-xs text-muted-foreground">{person.role}</span>
        </:item>
      </.combobox>
    </div>
    """
  end

  defp person(name, user, role) do
    initials = name |> String.split() |> Enum.map_join(&String.first/1)
    %{label: name, value: user, role: role, initials: initials, keywords: [user]}
  end
end
