defmodule MojaUI.Examples.Typography.Article do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Typography

  def title, do: dgettext("examples", "An article")

  def description,
    do: dgettext("examples", "A whole article in the type styles.")

  @impl true
  def render(assigns) do
    ~H"""
    <article id={@id} class="max-w-2xl p-6">
      <.typography_h1 class="text-start">
        {dgettext("examples", "Keeping the books on a small shop")}
      </.typography_h1>
      <.typography_lead class="mt-4">
        {dgettext("examples", "A few habits that save an hour every week.")}
      </.typography_lead>
      <.typography_h2 class="mt-10">
        {dgettext("examples", "Write it down the same day")}
      </.typography_h2>
      <.typography_p>
        {dgettext(
          "examples",
          "A sale you note tonight is a sale you do not have to remember on Friday."
        )}
        {dgettext("examples", "Keep one notebook, or open the")}
        <.typography_code>{dgettext("examples", "Sales")}</.typography_code>
        {dgettext("examples", "page, and use it for everything.")}
      </.typography_p>
      <.typography_blockquote>
        {dgettext("examples", "What is not written down did not happen.")}
      </.typography_blockquote>
      <.typography_h3 class="mt-8">{dgettext("examples", "What to note")}</.typography_h3>
      <.typography_list>
        <li>{dgettext("examples", "Every sale, however small")}</li>
        <li>{dgettext("examples", "Money you took out for yourself")}</li>
        <li>{dgettext("examples", "Stock that came in")}</li>
      </.typography_list>
      <.typography_h4 class="mt-8">{dgettext("examples", "A note on mobile money")}</.typography_h4>
      <.typography_p>
        {dgettext("examples", "Record the fee as its own line, so your profit stays honest.")}
      </.typography_p>
    </article>
    """
  end
end
