defmodule MojaUI.Examples.HoverCard.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.HoverCard
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A profile preview")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "A card with a short profile opens when the pointer rests on a name or the keyboard reaches it."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="text-sm">
      <div class="flex items-center gap-1">
        <span>{dgettext("examples", "Written by")}</span>
        <.hover_card id="hover-card-basic">
          <.hover_card_trigger>
            <a
              id="hover-card-basic-link"
              href="#amani"
              class="font-medium underline underline-offset-4"
            >
              {"@amani"}
            </a>
          </.hover_card_trigger>
          <.hover_card_content class="w-80">
            <div class="flex justify-between gap-4">
              <span
                aria-hidden="true"
                class="flex size-10 shrink-0 items-center justify-center rounded-full bg-muted text-sm font-medium"
              >
                {"AM"}
              </span>
              <div class="space-y-1">
                <h4 class="text-sm font-semibold">{"@amani"}</h4>
                <p class="text-sm">
                  {dgettext("examples", "Amani Mushi designs forms and writes about them.")}
                </p>
                <div class="flex items-center gap-2 pt-2 text-xs text-muted-foreground">
                  <.icon name="calendar" class="size-4" />
                  <span>{dgettext("examples", "Joined December 2021")}</span>
                </div>
              </div>
            </div>
          </.hover_card_content>
        </.hover_card>
      </div>
    </div>
    """
  end
end
