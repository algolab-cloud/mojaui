defmodule Parity.Cases.Typography do
  use Parity.Cases
  import MojaUI.Components.Typography

  def cases do
    assigns = %{}

    [
      {"h1", ~H|<.typography_h1 class="text-start" id="h1">Heading 1</.typography_h1>|},
      {"h2", ~H|<.typography_h2 class="mt-4">Heading 2</.typography_h2>|},
      {"h3", ~H|<.typography_h3>Heading 3</.typography_h3>|},
      {"h4", ~H|<.typography_h4>Heading 4</.typography_h4>|},
      {"p", ~H|<.typography_p class="text-sm">Paragraph</.typography_p>|},
      {"blockquote", ~H|<.typography_blockquote>Quote</.typography_blockquote>|},
      {"list", ~H|<.typography_list>
  <li>One</li><li>Two</li>
</.typography_list>|},
      {"code", ~H|<.typography_code>code</.typography_code>|},
      {"lead", ~H|<.typography_lead>Lead</.typography_lead>|},
      {"large", ~H|<.typography_large>Large</.typography_large>|},
      {"small", ~H|<.typography_small>Small</.typography_small>|},
      {"muted", ~H|<.typography_muted data-m="1">Muted</.typography_muted>|}
    ]
  end
end
