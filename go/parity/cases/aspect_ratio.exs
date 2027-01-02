defmodule Parity.Cases.AspectRatio do
  use Parity.Cases
  import MojaUI.Components.AspectRatio

  def cases do
    assigns = %{}

    [
      {"default", ~H|<.aspect_ratio><span>Box</span></.aspect_ratio>|},
      {"square",
       ~H|<.aspect_ratio ratio="1/1" class="rounded-lg bg-muted"><span>1:1</span></.aspect_ratio>|},
      {"decimal",
       ~H|<.aspect_ratio ratio="1.5" id="ar1" data-a="1"><span>1.5</span></.aspect_ratio>|},
      {"portrait", ~H|<.aspect_ratio ratio="3/4"><span>3:4</span></.aspect_ratio>|}
    ]
  end
end
