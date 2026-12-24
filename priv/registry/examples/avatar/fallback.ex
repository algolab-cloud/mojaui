defmodule MojaUI.Examples.Avatar.Fallback do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "Fallback")

  def description,
    do: dgettext("examples", "Initials show when there is no picture or it fails to load.")

  def render(assigns) do
    # A user without a photo has no URL.
    assigns = assign(assigns, :photo_url, nil)

    ~H"""
    <div id={@id} class="flex flex-col gap-6 p-6">
      <div class="flex items-center gap-4">
        <.avatar id={"#{@id}-no-src"}>
          <.avatar_image src={@photo_url} alt={dgettext("examples", "Neema Kileo")} />
          <.avatar_fallback>{"NK"}</.avatar_fallback>
        </.avatar>
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "No picture: the initials show.")}
        </p>
      </div>
      <div class="flex items-center gap-4">
        <.avatar id={"#{@id}-broken"}>
          <.avatar_image src="/images/missing-avatar.png" alt={dgettext("examples", "Juma Ally")} />
          <.avatar_fallback>{"JA"}</.avatar_fallback>
        </.avatar>
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "The picture did not load: the initials stay.")}
        </p>
      </div>
    </div>
    """
  end
end
