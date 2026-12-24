defmodule MojaUI.Examples.Typography.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Typography

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Headings, quotes and lists mirror with the page.")

  @impl true
  def render(assigns) do
    ~H"""
    <article id={@id} dir="rtl" lang="ar" class="w-full max-w-md">
      <.typography_h3>{"دليل الاستخدام"}</.typography_h3>
      <.typography_p>{"هذه فقرة قصيرة لتجربة الخط."}</.typography_p>
      <.typography_blockquote>{"الوضوح أهم من الزخرفة."}</.typography_blockquote>
      <.typography_list>
        <li>{"سهل القراءة"}</li><li>{"متوازن"}</li>
      </.typography_list>
    </article>
    """
  end
end
