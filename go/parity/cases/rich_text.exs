defmodule Parity.Cases.RichText do
  use Parity.Cases
  import MojaUI.Components.{Button, Field, RichText}

  def cases do
    assigns = %{
      doc: MojaUI.RichText.from_text("Hello world")
    }

    [
      {"no toolbar",
       ~H|<.rich_text id="rt-none" name="body" label="Note" toolbar="none" slash={false} />|},
      {"floating with counter and no limit",
       ~H|<.rich_text id="rt-float" name="body" label="Note" toolbar="floating" counter variant="filled" />|},
      {"with mentions and required form",
       ~H"""
       <.rich_text
         id="rt-m"
         name="body"
         label="Note"
         form="f1"
         required
         debounce="150"
         mentions={[%{id: "1", label: "Amina", description: "Shop"}, %{id: "2", label: "Baraka"}]}
         on_mention="find"
         tools={~w(bold italic link)}
         class="mt-2"
         content_class="min-h-40"
       >
         <:actions>
           <.button type="submit" size="sm">Post</.button>
         </:actions>
       </.rich_text>
       """},
      {"field with error",
       ~H"""
       <.field
         :let={c}
         id="rt-err"
         name="body"
         label="Body"
         description="Write here"
         errors={["Required"]}
       >
         <.rich_text {c} tools={~w(bold italic)} />
       </.field>
       """},
      {"content empty fallback",
       ~H"""
       <.rich_text_content value={nil} class="text-muted-foreground">Nothing yet</.rich_text_content>
       """},
      {"content with doc",
       ~H"""
       <.rich_text_content value={@doc} class="mt-2" />
       """}
    ]
  end
end
