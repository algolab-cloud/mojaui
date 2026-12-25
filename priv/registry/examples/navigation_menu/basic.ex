defmodule MojaUI.Examples.NavigationMenu.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.NavigationMenu
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Site navigation")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Site links with panels that share one moving box.")

  # The links go to anchors on the same page, so a press leaves the example in
  # place; a host passes `navigate` or `patch`.
  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex min-h-80 w-full items-start justify-center">
      <.navigation_menu id="nav-basic" label={dgettext("examples", "Site")} viewport>
        <.navigation_menu_list for="nav-basic">
          <.navigation_menu_item for="nav-basic" value="home">
            <.navigation_menu_trigger for="nav-basic" value="home">
              {dgettext("examples", "Home")}
            </.navigation_menu_trigger>
            <.navigation_menu_content for="nav-basic" value="home">
              <ul class="grid gap-2 md:w-[400px] lg:w-[500px] lg:grid-cols-[.75fr_1fr]">
                <li class="row-span-3">
                  <.navigation_menu_link
                    for="nav-basic"
                    href="#welcome"
                    class="h-full w-full justify-end bg-linear-to-b from-muted/50 to-muted p-4 no-underline duration-200 select-none focus:shadow-md"
                  >
                    <div class="mt-4 mb-2 text-lg font-medium">
                      {dgettext("examples", "Welcome")}
                    </div>
                    <p class="text-sm leading-tight text-muted-foreground">
                      {dgettext(
                        "examples",
                        "Beautifully designed components that you can copy and paste into your apps."
                      )}
                    </p>
                  </.navigation_menu_link>
                </li>
                <.list_item href="#introduction" title={dgettext("examples", "Introduction")}>
                  {dgettext("examples", "Re-usable components built with Tailwind CSS.")}
                </.list_item>
                <.list_item href="#installation" title={dgettext("examples", "Installation")}>
                  {dgettext("examples", "How to install dependencies and structure your app.")}
                </.list_item>
                <.list_item href="#typography" title={dgettext("examples", "Typography")}>
                  {dgettext("examples", "Styles for headings, paragraphs, lists and more.")}
                </.list_item>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
          <.navigation_menu_item for="nav-basic" value="components">
            <.navigation_menu_trigger for="nav-basic" value="components">
              {dgettext("examples", "Components")}
            </.navigation_menu_trigger>
            <.navigation_menu_content for="nav-basic" value="components">
              <ul class="grid w-[400px] gap-2 md:w-[500px] md:grid-cols-2 lg:w-[600px]">
                <.list_item :for={{title, href, text} <- components()} href={href} title={title}>
                  {text}
                </.list_item>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
          <.navigation_menu_item for="nav-basic" value="docs">
            <.navigation_menu_link
              for="nav-basic"
              href="#docs"
              class={navigation_menu_trigger_style()}
            >
              {dgettext("examples", "Docs")}
            </.navigation_menu_link>
          </.navigation_menu_item>
          <.navigation_menu_item for="nav-basic" value="list" class="hidden md:block">
            <.navigation_menu_trigger for="nav-basic" value="list">
              {dgettext("examples", "List")}
            </.navigation_menu_trigger>
            <.navigation_menu_content for="nav-basic" value="list">
              <ul class="grid w-[300px] gap-4">
                <li>
                  <.navigation_menu_link for="nav-basic" href="#components-list">
                    <div class="font-medium">{dgettext("examples", "Components")}</div>
                    <div class="text-muted-foreground">
                      {dgettext("examples", "Browse all components in the library.")}
                    </div>
                  </.navigation_menu_link>
                  <.navigation_menu_link for="nav-basic" href="#documentation">
                    <div class="font-medium">{dgettext("examples", "Documentation")}</div>
                    <div class="text-muted-foreground">
                      {dgettext("examples", "Learn how to use the library.")}
                    </div>
                  </.navigation_menu_link>
                  <.navigation_menu_link for="nav-basic" href="#blog">
                    <div class="font-medium">{dgettext("examples", "Blog")}</div>
                    <div class="text-muted-foreground">
                      {dgettext("examples", "Read our latest blog posts.")}
                    </div>
                  </.navigation_menu_link>
                </li>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
          <.navigation_menu_item for="nav-basic" value="simple" class="hidden md:block">
            <.navigation_menu_trigger for="nav-basic" value="simple">
              {dgettext("examples", "Simple")}
            </.navigation_menu_trigger>
            <.navigation_menu_content for="nav-basic" value="simple">
              <ul class="grid w-[200px] gap-4">
                <li>
                  <.navigation_menu_link for="nav-basic" href="#simple-components">
                    {dgettext("examples", "Components")}
                  </.navigation_menu_link>
                  <.navigation_menu_link for="nav-basic" href="#simple-documentation">
                    {dgettext("examples", "Documentation")}
                  </.navigation_menu_link>
                  <.navigation_menu_link for="nav-basic" href="#simple-blocks">
                    {dgettext("examples", "Blocks")}
                  </.navigation_menu_link>
                </li>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
          <.navigation_menu_item for="nav-basic" value="icons" class="hidden md:block">
            <.navigation_menu_trigger for="nav-basic" value="icons">
              {dgettext("examples", "With icon")}
            </.navigation_menu_trigger>
            <.navigation_menu_content for="nav-basic" value="icons">
              <ul class="grid w-[200px] gap-4">
                <li>
                  <.navigation_menu_link
                    for="nav-basic"
                    href="#backlog"
                    class="flex-row items-center gap-2"
                  >
                    <.icon name="circle-question-mark" />
                    {dgettext("examples", "Backlog")}
                  </.navigation_menu_link>
                  <.navigation_menu_link
                    for="nav-basic"
                    href="#todo"
                    class="flex-row items-center gap-2"
                  >
                    <.icon name="circle" />
                    {dgettext("examples", "To do")}
                  </.navigation_menu_link>
                  <.navigation_menu_link
                    for="nav-basic"
                    href="#done"
                    class="flex-row items-center gap-2"
                  >
                    <.icon name="circle-check" />
                    {dgettext("examples", "Done")}
                  </.navigation_menu_link>
                </li>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
        </.navigation_menu_list>
      </.navigation_menu>
    </div>
    """
  end

  attr :title, :string, required: true
  attr :href, :string, required: true
  slot :inner_block, required: true

  defp list_item(assigns) do
    ~H"""
    <li>
      <.navigation_menu_link for="nav-basic" href={@href}>
        <div class="text-sm leading-none font-medium">{@title}</div>
        <p class="line-clamp-2 text-sm leading-snug text-muted-foreground">
          {render_slot(@inner_block)}
        </p>
      </.navigation_menu_link>
    </li>
    """
  end

  defp components do
    [
      {dgettext("examples", "Alert Dialog"), "#alert-dialog",
       dgettext(
         "examples",
         "A modal dialog that interrupts the user with important content and expects a response."
       )},
      {dgettext("examples", "Hover Card"), "#hover-card",
       dgettext("examples", "For sighted users to preview content available behind a link.")},
      {dgettext("examples", "Progress"), "#progress",
       dgettext(
         "examples",
         "Displays an indicator showing the completion progress of a task, typically displayed as a progress bar."
       )},
      {dgettext("examples", "Scroll Area"), "#scroll-area",
       dgettext("examples", "Visually or semantically separates content.")},
      {dgettext("examples", "Tabs"), "#tabs",
       dgettext(
         "examples",
         "A set of layered sections of content, known as tab panels, that are displayed one at a time."
       )},
      {dgettext("examples", "Tooltip"), "#tooltip",
       dgettext(
         "examples",
         "A popup that displays information related to an element when the element receives keyboard focus or the mouse hovers over it."
       )}
    ]
  end
end
