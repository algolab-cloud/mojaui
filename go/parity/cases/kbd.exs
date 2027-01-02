defmodule Parity.Cases.Kbd do
  use Parity.Cases
  import MojaUI.Components.{Icon, Kbd}

  def cases do
    looks =
      for variant <- ~w(default outline raised),
          size <- ~w(sm default lg) do
        assigns = %{variant: variant, size: size}
        {"#{variant} #{size}", ~H|<.kbd variant={@variant} size={@size}>K</.kbd>|}
      end

    pressed =
      for variant <- ~w(default outline raised) do
        assigns = %{variant: variant}
        {"pressed #{variant}", ~H|<.kbd variant={@variant} pressed>K</.kbd>|}
      end

    assigns = %{}

    looks ++
      pressed ++
      [
        {"with label and icon",
         ~H|<.kbd label="Command" class="ms-1" data-k="1"><.icon name="command" class="size-3" /></.kbd>|},
        {"group",
         ~H"""
         <.kbd_group class="gap-2" data-g="1">
           <.kbd>Ctrl</.kbd>
           <.kbd>K</.kbd>
         </.kbd_group>
         """}
      ]
  end
end
