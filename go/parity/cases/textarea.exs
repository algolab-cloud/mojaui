defmodule Parity.Cases.Textarea do
  use Parity.Cases
  import MojaUI.Components.{Field, Textarea}

  def cases do
    looks =
      for variant <- ~w(outline filled underline),
          size <- ~w(default sm lg),
          resize <- ~w(auto vertical none) do
        assigns = %{variant: variant, size: size, resize: resize}

        {"#{variant} #{size} #{resize}",
         ~H|<.textarea id="t" name="t" variant={@variant} size={@size} resize={@resize} />|}
      end

    assigns = %{}

    looks ++
      [
        {"counter no limit one char", ~H|<.textarea id="t" name="t" value="a" counter />|},
        {"counter no limit many", ~H|<.textarea id="t" name="t" value="hello" counter />|},
        {"counter near limit",
         ~H|<.textarea id="t" name="t" value="123456789" maxlength="10" counter />|},
        {"counter with field description",
         ~H"""
         <.field :let={c} id="t" name="t" label="Bio" description="Short bio">
           <.textarea {c} value="Hi" maxlength="20" counter />
         </.field>
         """},
        {"counter without id", ~H|<.textarea name="t" value="ab" counter />|}
      ]
  end
end
