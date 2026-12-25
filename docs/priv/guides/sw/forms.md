# Fomu

MojaUI hainakili maktaba ya fomu wala maktaba ya schemas kwenye programu yako. Fomu ni ya programu mwenyeji: Phoenix inamiliki `<.form>`, `to_form/2`, params na ukaguzi; MojaUI inamiliki vidhibiti na jinsi vinavyopewa lebo na kutangazwa.

Mifano miwili kwenye [ukurasa wa marejeo wa form](/components/form) ni LiveComponents kamili. Chagua **Tazama msimbo** chini ya kila mfano: ndio msimbo unaoendesha ukurasa, wenye majina ya programu yako.

## Umbo

Tumia fomu moja ya Phoenix na uweke kila kidhibiti ndani ya `<.field>`:

- `<.form for={@form}>` hubeba `phx-change` kwa ukaguzi na `phx-submit` kwa tukio la kuhifadhi.
- `<.field :let={c} field={@form[:email]} label="Barua pepe">` huchora lebo, maelezo na kosa, kisha hutoa `c`.
- Sambaza `c` kwenye kidhibiti (`<.input {c} type="email" />`). Hubeba `id`, `name`, `value`, `aria-describedby` na `aria-invalid`.
- Vidhibiti ambavyo si input ya kawaida hupokea ramani iyo hiyo: textarea, checkbox, radio group, switch, slider, native select na input iliyo ndani ya input group.
- Ndani ya LiveComponent, weka `phx-target={@myself}` kwenye fomu.

Radio group pia inahitaji lebo ya kundi lake. `<.field>` huchora lebo hiyo kwa id inayotokana na id ya kidhibiti, kwa hiyo mfano hupitisha `aria-labelledby={"#{c.id}-label"}`.

## Ukaguzi mtumiaji anapoandika

Weka ukaguzi katika function moja ya component ya programu mwenyeji. Katika `phx-change`, jenga fomu upya kwa `to_form(params, as: "signup", errors: errors(params))`; submit ikifanyika, endesha ukaguzi ule ule tena. Server ndio chanzo cha kweli: thamani kwenye kidhibiti hutoka kila mara kwenye form assign.

Jozi za makosa kama `{"can't be blank", []}` na `{"should be at least %{count} character(s)", [count: 8]}` hutafsiriwa wakati wa kuchora kutoka kwenye domeni ya `errors` ya Gettext ya programu mwenyeji. Maandishi ya kawaida tayari yametafsiriwa na yanaonyeshwa kama yalivyo, kwa hiyo ujumbe maalum wa programu unapaswa kutengenezwa kwa `dgettext` ya programu kabla ya kufikia `<.field>`.

Ujumbe wa Ecto wenye namba husema "character(s)". Ili Kiingereza kisome "1 character" na "8 characters", jaza `msgstr[0]` na `msgstr[1]` za ujumbe huo kwenye `priv/gettext/en/LC_MESSAGES/errors.po`; Phoenix huziacha tupu.

## `used_input?` na `_unused_*`

Fomu haipaswi kuanza nyekundu kabla mtu hajagusa kitu. Vidhibiti vya MojaUI na `<.field>` hutumia `Phoenix.Component.used_input?/1`: kosa la uga linaonyeshwa tu baada ya params kuonyesha kuwa uga huo umetumika. LiveView hutuma alama za `_unused_<name>` kwa inputs ambazo mabadiliko ya sasa hayakuzigusa.

Submit ikifanyika, ondoa funguo hizo za alama kabla ya ukaguzi (`Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)`), kama mifano inavyofanya. Submit ni hatua ya mtumiaji kwa fomu nzima, kwa hiyo kila kosa linalobaki linaruhusiwa kuonekana.

Hakikisha kila kidhibiti kina thamani inayoweza kutumwa. Checkbox na switch za boolean huchora hidden input ya `"false"`. Radio group iwe na chaguo sahihi la mwanzo au thamani nyingine ya makusudi; kivinjari hakitumi radio group isiyo na radio iliyochaguliwa.

## Baada ya muunganisho kukatika

Muunganisho ukirudi, LiveView hutuma fomu kwa process mpya kupitia `phx-change`, ili maandishi yasipotee. Haiwezi kusoma vidhibiti vya daraja C; hivyo hutuma thamani zao tena vyenyewe muda mfupi baadaye. Kwa hiyo:

- Fomu yenye vidhibiti vya daraja C pekee ingetuma tukio lake la kwanza bila jina la fomu kwenye params. Weka `phx-auto-recover="ignore"` juu yake, kama `date_range_filter` inavyofanya.
- Fomu ambayo haijaguswa hutumwa pia. Onyesha kosa kwa uga uliotumika tu, la sivyo fomu ya dialog iliyofungwa inageuka nyekundu yenyewe.

## Kupima

Vidhibiti asilia huonekana na `Phoenix.LiveViewTest.form/3`, kwa hiyo test ya component inaweza kubadilisha na kusubmit fomu halisi. Jumuisha funguo za `_unused_*` katika payload ya `render_change` test inapohusu hasa uga ambao haujaguswa.

Vidhibiti vya daraja C kama select, combobox na date picker ni custom elements zinazohusishwa na fomu: kivinjani hujiunga na `phx-change` na submit bila hook. **`form/3` ya LiveViewTest hauvioni.** Tuma params zake kwa `render_change/2`, au tumia `MojaUI.Test.change_value/4` pale helper inapofaa kwa kidhibiti. Test ya kivinjari bado inahitajika kwa element halisi, matumizi ya kibodi na hidden input yake.

Endesha test za fomu katika lugha zote mbili. Lebo, placeholders, maelezo na maandishi ya mafanikio hutoka kwenye domeni ya `examples` au ya programu, ilhali jozi za kawaida za makosa hutoka kwenye domeni ya `errors`; hizo ni seti za tafsiri zinazojitegemea.
