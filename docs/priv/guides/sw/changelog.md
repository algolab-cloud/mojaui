# Mabadiliko

Kilichobadilika, kwa ufupi. Hakuna kilichotolewa bado, kwa hiyo haya yote ni kazi ya kuelekea toleo la kwanza.

"Nakili tena" inataja vijenzi ambavyo faili yake imebadilika. `mix moja_ui.update` inavileta. Angalia [Kusasisha](/docs/updating).

## Yanayokuja katika toleo la kwanza

Vijenzi {{components}}, sehemu tayari {{blocks}} na wijeti {{widgets}}.

### Go na htmx

- Vijenzi vyote vipo kwa seva ya Go pia, kwa templ na htmx badala ya LiveView. Vinaonekana na kufanya kazi vivyo hivyo. Chagua Go kwenye ukurasa wa kijenzi kuona msimbo na sehemu zake. Angalia [Go na htmx](/docs/go)

### Kichaguzi cha emoji

- [emoji_picker](/components/emoji_picker) ni mpya: tafuta emoji zote kwa Kiingereza au Kiswahili, pitia makundi, chagua rangi ya ngozi, au ongeza picha zako. Iweke kwenye ujumbe, itunze kwenye fomu, au onyesha mitikio yenye idadi zake

### Kikata picha

- [image_cropper](/components/image_cropper) ni mpya: sogeza, kuza, nyoosha, zungusha na geuza picha nyuma ya fremu ya duara au mraba. Sehemu hiyo tu inapakiwa. Au tunza picha yote na uhifadhi namba tu, ambazo `cropped_image` inazionyesha

### Ubao wa kupangia

- [scheduler](/components/scheduler) ni mpya: watu, vyumba au magari kwenye safu na muda kwa upana. Buruta kazi kutoka kwenye orodha hadi kwenye safu, ihamishe, irefushe, au chora mpya, kwa kipanya, kidole au vitufe. Inajua saa za kazi, likizo na safu imejaa kiasi gani, na seva ina neno la mwisho

### Kihariri cha maandishi

- [rich_text](/components/rich_text) ni mpya: vichwa, orodha, kazi, viungo, picha na jedwali, kwa upau wa zana unaouchagua au unaoelea juu ya ulichochagua. Andika `/` kupata sehemu na `@` kupata watu. Thamani ni hati ambayo seva inaikagua, si HTML, na `rich_text_content` inaionyesha bila JavaScript.

### Miongozo

- Miongozo hii ni mipya. Kila hatua ilijaribiwa ndani ya programu mpya ya Phoenix.
- `mix moja_ui.init` inafanya kazi ndani ya programu ya web ya umbrella. Kabla, ilichagua folda na moduli isiyo sahihi.
- Kwa kitegemezi cha njia (path), `init` inachapisha kiungo ambacho esbuild inakihitaji, folda iwe na jina lolote.
- Ukurasa una rangi moja kutoka juu hadi chini katika programu ambayo bado ina daisyUI. Kama ulisakinisha kabla, nakili kanuni ya `html:root` kutoka `moja_ui.css` ya kifurushi.

### Sehemu tayari

- Vipande vya skrini vilivyokamilika: kumi na viwili vya kuingia na kujisajili, pau kumi na tano za pembeni, dashibodi mbili, na kurasa za mipangilio, ujumbe na hatua za kwanza za akaunti mpya. Angalia [Sehemu tayari](/docs/blocks).

### Mwendo zaidi, na chaguo zaidi

- Alama ya [tabs](/components/tabs) inateleza hadi kichupo unachochagua. [accordion](/components/accordion) na [collapsible](/components/collapsible) hufunguka kwa ulaini katika vivinjari vinavyoweza.
- [animated_number](/components/animated_number) ni mpya: tarakimu zinazozunguka hadi thamani mpya. Vivyo hivyo [copy_button](/components/copy_button) na [hold_button](/components/hold_button), kinachoomba kushikiliwa kabla ya kufuta. [stat](/components/stat) inaweza kuitumia.
- Menyu, orodha, popover na dialog nazo hufuata `--motion`, na [kitengeneza mandhari](/themes) kina chaguo la mwendo.
- [switch](/components/switch) ina ukubwa mkubwa na aikoni, [progress](/components/progress) ina ukubwa na rangi, [skeleton](/components/skeleton) ina wimbi, na [accordion](/components/accordion) inaweza kuwa visanduku tofauti.
- [alert](/components/alert) inaweza kufungwa, na [rating](/components/rating) inaweza kuwa mioyo.

### Mwendo, na utulivu kama kawaida

- [button](/components/button) hupungua kidogo kinapobonyezwa, na kwa `state` maneno yake husema Inahifadhi, kisha Imekamilika.
- Alama ya [checkbox](/components/checkbox) huchorwa, na [toast](/components/sonner) hupishana kwa ulaini.
- Kigeu kimoja, `--motion`, hupunguza, huongeza kasi au husimamisha mwendo wote. Mpangilio wa mtu wa kupunguza mwendo hufuatwa. Angalia [Mandhari](/docs/theming).
- Mwonekano wa kawaida sasa ni Tulivu: mistari hafifu, karibu hakuna kivuli na pembe laini. Mwonekano wa awali ni Kawaida kwenye [kitengeneza mandhari](/themes). Programu yako inabaki na mwonekano wake; kwa huu mpya, endesha `mix moja_ui.theme a1vtHo3ljI`.
- Kama ulisakinisha kabla, nakili mstari wa `--motion` na sehemu ya "Motion" kutoka `moja_ui.css` ya kifurushi.

### Kadi, majedwali na rangi za hali

- [card](/components/card) ina nyuso: mstari, rangi tulivu, na fremu yenye paneli zilizoinuka.
- [icon_tile](/components/icon_tile) inaipa ikoni ukubwa na uso uleule kila mahali.
- [badge](/components/badge) na [alert](/components/alert) zina `success`, `warning` na `info`.
- [data_table](/components/data_table) inafungua maelezo chini ya safu, inaonyesha jumla, inaacha kichwa na safu wima moja vionekane, na ina fremu, milia na safu fupi.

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
- Vitufe vya mishale, Page Up na Page Down vinaacha fokasi ndani ya kalenda vinapobadilisha mwezi. Kabla, Chrome iliipoteza mara nyingi. Jenga upya faili yako ya JavaScript.

- Beji, vichujio na mitikio vina pembe za mviringo kidogo zinazofuata mandhari yako. Kabla, beji zilikuwa na ncha za duara daima. Kama ulisakinisha kabla, chukua faili zilizotajwa hapa chini, na nakili mstari wa `--radius-sm` kutoka `moja_ui.css` ya kifurushi kwenda yako. Ukitaka beji moja ibaki duara, ipe `class="rounded-full"`.
- Chaguo ambalo seva yako imelikataa linarudi kwenye thamani ya seva. Angalia [JavaScript na hooks](/docs/javascript).

### Majina yaliyobadilika

- `pagination_link` inapokea `current`. Ilikuwa `is_active`.
- `data_list_item` inapokea `current`. Ilikuwa `active`.

Nakili tena: icon, select, calendar, chart, sidebar, pagination, data_list, table, toolbar, date_range_filter, bar_list, time_chart, segmented, card, alert, data_table, badge, bubble, filter_chip, tags_input, dashboard_simple, dashboard_full, date_picker, dropdown_menu, context_menu, menubar, tooltip, checkbox, radio_group, switch.

## 0.1.0-alpha.1

Toleo la ndani, halikuchapishwa kamwe. Lilikuwa na kisakinishi chenye `init`, `add`, `list`, `diff`, `update` na `doctor`, mandhari, maandishi ya Kiingereza na Kiswahili, na vijenzi sita vya kwanza: button, input, select, dropdown_menu, dialog na tooltip.
