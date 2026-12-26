# Mabadiliko

Kilichobadilika, kwa ufupi. Hakuna kilichotolewa bado, kwa hiyo haya yote ni kazi ya kuelekea toleo la kwanza.

"Nakili tena" inataja vijenzi ambavyo faili yake imebadilika. `mix moja_ui.update` inavileta. Angalia [Kusasisha](/docs/updating).

## Yanayokuja katika toleo la kwanza

Vijenzi {{components}}, sehemu tayari {{blocks}} na wijeti {{widgets}}.

### Miongozo

- Miongozo hii ni mipya. Kila hatua ilijaribiwa ndani ya programu mpya ya Phoenix.
- `mix moja_ui.init` inafanya kazi ndani ya programu ya web ya umbrella. Kabla, ilichagua folda na moduli isiyo sahihi.
- Kwa kitegemezi cha njia (path), `init` inachapisha kiungo ambacho esbuild inakihitaji, folda iwe na jina lolote.
- Ukurasa una rangi moja kutoka juu hadi chini katika programu ambayo bado ina daisyUI. Kama ulisakinisha kabla, nakili kanuni ya `html:root` kutoka `moja_ui.css` ya kifurushi.

### Sehemu tayari

- Vipande vya skrini vilivyokamilika: kumi na viwili vya kuingia na kujisajili, pau kumi na tano za pembeni, dashibodi mbili, na kurasa za mipangilio, ujumbe na hatua za kwanza za akaunti mpya. Angalia [Sehemu tayari](/docs/blocks).

### Mapya kwa fomu

- [password_input](/components/password_input) inaonyesha na kuficha kinachoandikwa, na inaonya kuhusu Caps Lock.
- [tags_input](/components/tags_input), [rating](/components/rating), [time_input](/components/time_input), [date_input](/components/date_input) na [phone_input](/components/phone_input).
- [file_upload](/components/file_upload), kuzunguka upakiaji wa LiveView yenyewe.
- `select` na `combobox` zinapokea chaguo lenye thamani tupu, kama "Zote".
- Mwezi na mwaka wa kalenda vinaweza kuwa orodha mbili, kwa tarehe ya miaka mingi iliyopita.

### Mapya kwa mpangilio na muundo

- [stepper](/components/stepper), [timeline](/components/timeline), [tree](/components/tree) na [audio_player](/components/audio_player).

### Yaliyoboreshwa

- Ukurasa unapakia msimbo wa wijeti unapokuwa nayo tu, kama programu yako inagawa faili yake. Angalia [JavaScript na hooks](/docs/javascript).
- Hakuna kinachosogea ukurasa unapopakia: menyu, tabs, kalenda na orodha ya amri zinabaki mahali pake.
- Kingo za checkbox, radio na switch zinaonekana kwa urahisi zaidi, angalau 3:1 dhidi ya ukurasa.
- Baada ya muunganisho kukatika, kalenda zinaonyesha siku iliyoshikwa na seva.

- Beji, vichujio na mitikio vina pembe za mviringo kidogo zinazofuata mandhari yako. Kabla, beji zilikuwa na ncha za duara daima. Kama ulisakinisha kabla, chukua faili zilizotajwa hapa chini, na nakili mstari wa `--radius-sm` kutoka `moja_ui.css` ya kifurushi kwenda yako. Ukitaka beji moja ibaki duara, ipe `class="rounded-full"`.
- Chaguo ambalo seva yako imelikataa linarudi kwenye thamani ya seva. Angalia [JavaScript na hooks](/docs/javascript).

### Majina yaliyobadilika

- `pagination_link` inapokea `current`. Ilikuwa `is_active`.
- `data_list_item` inapokea `current`. Ilikuwa `active`.

Nakili tena: icon, select, calendar, chart, sidebar, pagination, data_list, table, toolbar, date_range_filter, bar_list, time_chart, segmented, badge, bubble, filter_chip, tags_input, dashboard_simple, dashboard_full, date_picker, dropdown_menu, context_menu, menubar, tooltip, checkbox, radio_group, switch.

## 0.1.0-alpha.1

Toleo la ndani, halikuchapishwa kamwe. Lilikuwa na kisakinishi chenye `init`, `add`, `list`, `diff`, `update` na `doctor`, mandhari, maandishi ya Kiingereza na Kiswahili, na vijenzi sita vya kwanza: button, input, select, dropdown_menu, dialog na tooltip.
