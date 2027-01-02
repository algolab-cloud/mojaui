defmodule Parity.Cases.TagsInput do
  use Parity.Cases
  import MojaUI.Components.{Field, TagsInput}

  def cases do
    looks =
      for variant <- ~w(outline filled underline),
          size <- ~w(default sm lg) do
        assigns = %{variant: variant, size: size}

        {"#{variant} #{size}",
         ~H|<.tags_input id="t" name="t" value={["One", "Two"]} variant={@variant} size={@size} />|}
      end

    assigns = %{}

    looks ++
      [
        {"empty with max 1", ~H|<.tags_input id="t" name="t" max={1} placeholder="Add" />|},
        {"max 3 animate", ~H|<.tags_input id="t" name="t" value={["A"]} max={3} animate />|},
        {"suggestions and on_search",
         ~H|<.tags_input id="t" name="t" suggestions={["Red", "Blue"]} on_search="find" />|},
        {"disabled no name",
         ~H|<.tags_input id="t" value={["Locked"]} disabled suggestions={["More"]} class="max-w-xs" />|},
        {"with an error",
         ~H"""
         <.field :let={c} id="t" name="t" label="Tags" value={[]} errors={["Required"]}>
           <.tags_input {c} />
         </.field>
         """}
      ]
  end
end
