defmodule Parity.Cases.EmojiPicker do
  use Parity.Cases
  import MojaUI.Components.EmojiPicker
  alias Phoenix.LiveView.JS

  def cases do
    form = Phoenix.Component.to_form(%{"mood" => "🎉"}, as: "note")
    assigns = %{form: form}

    [
      {"picker default", ~H|<.emoji_picker id="ep-def" />|},
      {"picker sm bottom tabs", ~H|<.emoji_picker
  id="ep-sm"
  size="sm"
  columns={7}
  tabs="bottom"
  label="Mood"
  class="w-full"
  grid_class="h-48"
/>|},
      {"picker lg none tabs",
       ~H|<.emoji_picker id="ep-lg" size="lg" columns={6} tabs="none" recent={0} />|},
      {"picker quick", ~H|<.emoji_picker id="ep-quick" quick={~w(👍 ❤️ 😂)} on_select="pick" />|},
      {"picker emojis only", ~H|<.emoji_picker
  id="ep-only"
  emojis={~w(😍 🙂 😐)}
  columns={3}
  search={false}
  tones={false}
  preview={false}
/>|},
      {"picker custom and groups",
       ~H"""
       <.emoji_picker
         id="ep-custom"
         groups={~w(nature food)}
         custom_label="Team"
         custom={[
           %{id: "ship", label: "Ship it", src: "/images/ship.svg", words: ["boat", "go"]},
           %{id: "star", label: "Gold star", src: "/images/star.png"}
         ]}
       />
       """},
      {"picker form field", ~H|<.emoji_picker field={@form[:mood]} into="#msg" locale="sw" />|},
      {"picker name value js",
       ~H"""
       <.emoji_picker
         id="ep-nv"
         name="icon"
         value="🚀"
         on_select={JS.push("picked") |> JS.add_class("done", to: "#out")}
       />
       """},
      {"picker no search only",
       ~H|<.emoji_picker id="ep-nosearch" search={false} tones={false} preview={true} />|},
      {"picker no preview only",
       ~H|<.emoji_picker id="ep-noprev" tones={true} preview={false} />|},
      {"button default", ~H|<.emoji_button id="eb-def" on_select="pick" />|},
      {"button value keep_open into", ~H|<.emoji_button
  id="eb-open"
  label="Pick mood"
  name="mood"
  value="🌱"
  into="#msg"
  keep_open
  variant="outline"
  size="default"
  side="top"
  align="end"
  class="px-3"
/>|},
      {"button custom slot and picker",
       ~H"""
       <.emoji_button
         id="eb-slot"
         on_select={JS.push("pick") |> JS.add_class("picked", to: "#out")}
         quick={~w(🔥 🎉)}
         custom={[%{id: "badge", label: "Badge", src: "/images/badge.svg"}]}
         picker={[columns: 6, size: "sm", recent: 0, tabs: "bottom"]}
       >
         <span>React</span>
       </.emoji_button>
       """},
      {"button no on_select keep_open",
       ~H|<.emoji_button id="eb-noop" into="#body" keep_open />|},
      {"reactions empty",
       ~H|<.emoji_reactions id="er-empty" reactions={[]} on_toggle="toggle" />|},
      {"reactions single mine and zero filtered",
       ~H"""
       <.emoji_reactions
         id="er-one"
         label="Votes"
         class="mt-2"
         reactions={[
           %{emoji: "👍", count: 1, mine: true, names: "Member 1"},
           %{emoji: "😢", count: 0, mine: false}
         ]}
         on_toggle="toggle"
       />
       """},
      {"reactions readonly and custom src",
       ~H"""
       <.emoji_reactions
         id="er-ro"
         reactions={[
           %{emoji: "🔥", count: 3, mine: false, names: "Member 1, Member 2, Member 3"},
           %{emoji: "ship", count: 2, mine: true, src: "/images/ship.svg"}
         ]}
       />
       """},
      {"reactions no add and no quick",
       ~H"""
       <.emoji_reactions
         id="er-noadd"
         reactions={[%{emoji: "🎉", count: 5, mine: false}]}
         on_toggle="toggle"
         add={false}
       />
       """},
      {"reactions empty quick and custom picker",
       ~H"""
       <.emoji_reactions
         id="er-noquick"
         reactions={[%{emoji: "❤️", count: 2, mine: true}]}
         on_toggle={JS.push("toggle") |> JS.add_class("toggled", to: "#out")}
         quick={[]}
         custom={[%{id: "star", label: "Star", src: "/images/star.svg"}]}
         picker={[size: "sm", recent: 0]}
       />
       """}
    ]
  end
end
