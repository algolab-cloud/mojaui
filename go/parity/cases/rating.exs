defmodule Parity.Cases.Rating do
  use Parity.Cases
  import MojaUI.Components.{Field, Rating}

  def cases do
    assigns = %{}

    [
      {"default empty", ~H|<.rating id="r" name="r" label="Score" />|},
      {"chosen clearable", ~H|<.rating id="r" name="r" value={3} clearable label="Score" />|},
      {"sm ten stars",
       ~H|<.rating id="r" name="r" value={7} max={10} size="sm" label="Score" />|},
      {"disabled clearable",
       ~H|<.rating id="r" name="r" value={2} disabled clearable label="Score" />|},
      {"heart icon", ~H|<.rating id="r" name="r" value={4} icon="heart" label="Love" />|},
      {"no name", ~H|<.rating id="r" value={2} label="Score" />|},
      {"readonly half", ~H|<.rating value={3.5} readonly label="Average" />|},
      {"readonly empty", ~H|<.rating value={nil} readonly />|},
      {"readonly with name and id",
       ~H|<.rating id="r" name="r" value={4} readonly size="sm" disabled class="mt-2" />|},
      {"with an error",
       ~H"""
       <.field :let={c} id="r" name="r" label="Score" value="" errors={["Required"]}>
         <.rating {c} clearable aria-labelledby={"#{c.id}-label"} />
       </.field>
       """}
    ]
  end
end
