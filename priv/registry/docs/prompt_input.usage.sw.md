## Matumizi

```heex
<.prompt_input id="ask" on_submit="ask" on_stop="stop" busy={@answering}>
  <:tools>
    <.input_group_button aria-label="Ongeza faili" size="icon-sm">
      <.icon name="paperclip" />
    </.input_group_button>
  </:tools>
</.prompt_input>
```

```elixir
def handle_event("ask", %{"prompt" => text}, socket) do
  # Anzisha jibu, kisha rudi mara moja.
  {:noreply, assign(socket, answering: true)}
end
```

Ondoa `busy` jibu likiwa tayari. Kagua urefu wa maandishi kwenye seva: sehemu yenyewe haina kikomo.

## Muundo

```text
prompt_input
├── header (faili, maelezo)
├── maandishi
└── tools pamoja na kitufe
```

## Ufikikaji

Sehemu na kitufe vina majina kwa lugha ya ukurasa. Kitufe cha kutuma kikigeuka kuwa cha kusimamisha bado ni kitufe kile kile, kwa hiyo kitovu hubaki hapo. Kinachokuja na kuondoka kabla tu ya sehemu, kama mapendekezo, kifichwe badala ya kuondolewa: la sivyo kivinjari huihamisha sehemu, na kitovu hupotea. Sema katika `role="status"` yako mwenyewe jibu likiwa tayari.
