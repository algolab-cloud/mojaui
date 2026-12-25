## Matumizi

```heex
<.form for={@form} id="profile" phx-change="validate" phx-submit="save">
  <.field :let={c} field={@form[:name]} label="Jina">
    <.input {c} />
  </.field>
  <.button type="submit">Hifadhi</.button>
</.form>
```

Hakuna kijenzi cha fomu: tumia `Phoenix.Component.form/1` pamoja na `field` na vidhibiti.

## Ufikikaji

Kila kidhibiti kinahitaji lebo, na makosa yanaonekana baada ya kidhibiti kutumika.
