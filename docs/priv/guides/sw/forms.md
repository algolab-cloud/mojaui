# Fomu

Fomu ndani ya MojaUI ni fomu ya Phoenix. Phoenix ina `<.form>`, `to_form/2`, params na ukaguzi. MojaUI ina vidhibiti, na inaunganisha kila kimoja na lebo yake, maelezo yake na kosa lake.

Jaribu hii: acha uga mmoja tupu, au itume kama ilivyo.

<!-- example: form/signup -->

Msimbo wake ndio faili inayoendeshwa na ukurasa huu. Ya pili, yenye mipangilio, iko kwenye [ukurasa wa form](/components/form).

## Kwa changeset

Fomu nyingi katika programu ya Phoenix zinasimama juu ya changeset ya Ecto. Hii ni moja nzima:

```elixir
defmodule MyAppWeb.OrderLive.New do
  use MyAppWeb, :live_view

  alias MyApp.Repo
  alias MyApp.Sales.Order

  @new %Order{status: "pending"}

  def mount(_params, _session, socket),
    do: {:ok, assign(socket, form: to_form(Order.changeset(@new, %{})))}

  def handle_event("validate", %{"order" => params}, socket) do
    changeset = Order.changeset(@new, params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"order" => params}, socket) do
    case Repo.insert(Order.changeset(@new, params)) do
      {:ok, order} ->
        {:noreply,
         socket
         |> put_flash(:info, "Saved #{order.number}")
         |> push_navigate(to: ~p"/orders")}

      {:error, changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.form for={@form} id="order-form" phx-change="validate" phx-submit="save" class="grid gap-6">
        <.field :let={c} field={@form[:number]} label="Order number">
          <.input {c} />
        </.field>
        <.field :let={c} field={@form[:customer]} label="Customer">
          <.input {c} autocomplete="name" />
        </.field>
        <.field :let={c} field={@form[:amount]} label="Amount" description="Whole shillings.">
          <.input {c} type="number" min="0" />
        </.field>
        <.field :let={c} field={@form[:placed_on]} label="Date">
          <.input {c} type="date" />
        </.field>
        <.field :let={c} field={@form[:status]} label="Status">
          <.select {c} label="Status" options={[{"Pending", "pending"}, {"Paid", "paid"}]} />
        </.field>
        <.button type="submit" phx-disable-with="Saving">Save</.button>
      </.form>
    </Layouts.app>
    """
  end
end
```

## Umbo

Tumia fomu moja ya Phoenix na uweke kila kidhibiti ndani ya `<.field>`:

- `<.form for={@form}>` inabeba `phx-change` kwa ukaguzi na `phx-submit` kwa tukio la kuhifadhi.
- `<.field :let={c} field={@form[:email]} label="Barua pepe">` inachora lebo, maelezo na kosa, kisha inatoa `c`.
- Sambaza `c` kwenye kidhibiti (`<.input {c} type="email" />`). Inabeba `id`, `name`, `value`, `aria-describedby` na `aria-invalid`.
- Vidhibiti ambavyo si input ya kawaida vinapokea map hiyohiyo: textarea, checkbox, radio group, switch, slider, native select na input iliyo ndani ya input group.
- Ndani ya LiveComponent, ongeza `phx-target={@myself}` kwenye fomu.

Radio group inahitaji pia lebo ya kundi lake. `<.field>` inachora lebo hiyo kwa id inayotokana na id ya kidhibiti, kwa hiyo mfano unapitisha `aria-labelledby={"#{c.id}-label"}`.

## Ukaguzi mtumiaji anapoandika

Bila Ecto, weka ukaguzi katika function moja. Katika `phx-change`, jenga fomu upya kwa `to_form(params, as: "signup", errors: errors(params))`; fomu ikitumwa, endesha ukaguzi uleule tena. Seva inabaki kuwa chanzo cha kweli: thamani ndani ya kidhibiti inatoka kila mara kwenye assign ya fomu.

Jozi za makosa kama `{"can't be blank", []}` na `{"should be at least %{count} character(s)", [count: 8]}` zinatafsiriwa wakati wa kuchora kutoka kwenye domeni ya `errors` ya Gettext ya programu yako. Maandishi ya kawaida yamekwisha kutafsiriwa na yanaonyeshwa kama yalivyo, kwa hiyo ujumbe wa programu yako utengenezwe kwa `dgettext` yako kabla ya kufika kwenye `<.field>`.

Ujumbe wa Ecto wenye namba unasema "character(s)". Ili usome "1 character" na "8 characters", jaza `msgstr[0]` na `msgstr[1]` za ujumbe huo ndani ya `priv/gettext/en/LC_MESSAGES/errors.po`; Phoenix inaziacha tupu.

## `used_input?` na `_unused_*`

Fomu isianze ikiwa nyekundu kabla mtu hajaigusa. Vidhibiti vya MojaUI na `<.field>` vinatumia `Phoenix.Component.used_input?/1`: kosa la uga linaonyeshwa baada tu ya params kusema kuwa uga huo umetumika. LiveView inatuma alama za `_unused_<name>` kwa input ambazo badiliko la sasa halikuzigusa.

Fomu inapotumwa, kivinjari kinaziacha alama hizo. Kutuma ni kitendo juu ya fomu nzima, kwa hiyo kila kosa linalobaki linaonyeshwa. Mfano wa juu unaziondoa alama hata hivyo, kwa sababu test inaweza kuzituma.

Hakikisha kila kidhibiti kinaweza kutuma thamani. Checkbox na switch za ndiyo au hapana zinachora input iliyofichwa ya `"false"`. Ipe radio group chaguo sahihi la mwanzo au thamani nyingine ya makusudi; kivinjari hakitumi radio group isiyo na chaguo. Vivyo hivyo kwa select isiyochaguliwa kitu: jina lake halimo kwenye params, kwa hiyo kosa lake linabaki limefichwa. Fomu ya changeset ya juu inaanza na `status: "pending"` kwa sababu hii. Chaguo tupu, `{"Choose one", ""}`, linafaa pia, kwa sababu linatuma `""`.

## Baada ya muunganisho kukatika

Muunganisho ukirudi, LiveView inatuma fomu kwa process mpya kupitia `phx-change`, kwa hiyo hakuna kilichoandikwa kinachopotea. Haiwezi kusoma vidhibiti vya daraja C, ambavyo vinatuma thamani zao tena vyenyewe muda mfupi baadaye. Mambo mawili yanafuata:

- Fomu yenye vidhibiti vya daraja C pekee ingetuma tukio lake la kwanza bila jina la fomu ndani ya params. Weka `phx-auto-recover="ignore"` juu yake, kama `date_range_filter` inavyofanya.
- Fomu ambayo haijaguswa inatumwa pia. Onyesha kosa kwa uga uliotumika tu, la sivyo fomu ya dialog iliyofungwa inageuka nyekundu yenyewe.

## Kupima

Vidhibiti asilia vinaonekana kwa `Phoenix.LiveViewTest.form/3`, kwa hiyo test ya kijenzi inaweza kubadilisha na kutuma fomu halisi. Weka funguo za `_unused_*` ndani ya `render_change` pale test inapohusu hasa uga ambao haujaguswa.

Wijeti (daraja C) kama select, combobox na date picker ni custom elements zilizounganishwa na fomu: ndani ya kivinjari zinajiunga na `phx-change` na kutuma bila hook. **`form/3` ya LiveViewTest haizioni.** Tuma params zake kwa `render_change/2`, au tumia `MojaUI.Test.change_value/4` pale inapofaa kwa kidhibiti. Test ya kivinjari bado inahitajika kwa kipengee halisi, kibodi yake na input yake iliyofichwa.

Endesha test za fomu katika lugha zote mbili. Lebo na maelezo yako yanatoka kwenye domeni yako ya Gettext, na makosa ya kawaida kwenye domeni ya `errors`, kwa hiyo moja inaweza kutafsiriwa huku nyingine haijatafsiriwa.
