Safu ya viungo vya tovuti, iliyopangwa katika paneli zinazofunguka kutoka kwa vitufe.

Kimejengwa juu ya menyu ya urambazaji ya UI SDK (`import "moja_ui/navigation_menu"`). Viungo vinabaki hai na seva inaweza kuhamisha ukurasa wa sasa (`current`) bila paneli kufungwa, isipokuwa ukitumia `viewport`.

```heex
<.navigation_menu id="site-nav" label="Kuu">
  <.navigation_menu_list for="site-nav">
    <.navigation_menu_item for="site-nav" value="guides">
      <.navigation_menu_trigger for="site-nav" value="guides">Miongozo</.navigation_menu_trigger>
      <.navigation_menu_content for="site-nav" value="guides">
        <ul class="grid w-[400px] gap-2">
          <li>
            <.navigation_menu_link for="site-nav" navigate="/docs/start">
              Kuanza
            </.navigation_menu_link>
          </li>
        </ul>
      </.navigation_menu_content>
    </.navigation_menu_item>
    <.navigation_menu_item for="site-nav" value="docs">
      <.navigation_menu_link for="site-nav" navigate="/docs" class={navigation_menu_trigger_style()}>
        Nyaraka
      </.navigation_menu_link>
    </.navigation_menu_item>
  </.navigation_menu_list>
</.navigation_menu>
```

Huu ni mfumo wa urambazaji wa kufichua, si menyu ya vitendo: vitufe huonyesha makundi ya viungo vya kawaida, kwa hiyo `navigate`, `patch` na `href` hufanya kazi kama kwenye `Phoenix.Component.link/1`. Kwa orodha ya vitendo tumia `dropdown_menu`.

Kila sehemu inapokea `for`, yaani `id` ya `navigation_menu` yake. Vijenzi vya kazi havishirikiani muktadha, na UI SDK inahitaji `id` thabiti kutoka kwa seva kwenye kila sehemu, kwa hiyo kila sehemu inatengeneza `id` yake kutoka kwake: `site-nav-list`, `site-nav-item-guides`, `site-nav-trigger-guides`, `site-nav-trigger-guides-button`, `site-nav-content-guides`. Kipengee, kichocheo chake na maudhui yake hushiriki `value` moja, ambayo pia inaingia kwenye `id` hizo, kwa hiyo tumia herufi, tarakimu, `-` na `_` tu (kingine chochote kinakuwa `-`). Kipengee ambacho ni kiungo tu kinahitaji `value` pia, kwa ajili ya `id` yake. `id` ya kiungo hutoka mahali kinapoelekea (`site-nav-link-docs-start`); toa `id` viungo viwili vinapoelekea mahali pamoja.

## Mahali panapofunguka

Kwa kawaida kila paneli ni kisanduku chake, kwenye safu ya juu kabisa, kimewekwa kando ya kichocheo chake: chini yake, ukingo wake wa mwanzo ukilingana na wa kichocheo, umbali wa px 6 (`side_offset`), kikigeukia juu pasipo nafasi. Kinabaki mahali seva ilipokiweka, kwa hiyo viungo vilivyomo vinaweza kusasishwa paneli ikiwa wazi: hilo ndilo `current` linalohitaji.

`viewport` hutoa kisanduku cha pamoja cha shadcn badala yake: kisanduku kimoja chini ya upau ambamo paneli iliyo wazi huonyeshwa, kinachokua au kupungua hadi ukubwa wa paneli inayofuata mtumiaji anaposogea kwenye upau. UI SDK hufanya hivyo kwa kuhamishia alama za paneli iliyo wazi ndani ya kisanduku hicho, jambo ambalo sasisho la LiveView lingelirudisha nyuma, kwa hiyo kwa `viewport` menyu haisasishwi baada ya kupandishwa (`phx-update="ignore"`, kama `dropdown_menu`). Seva bado huweka `value`. Ili kubadilisha kinachoonyeshwa kwenye paneli, kama kiungo kipi ni `current`, mpe `remount` kitu kinachobadilika nacho (`remount={@live_action}`): menyu hupandishwa tena, ikiwa imefungwa, na kitovu kilichokuwa juu yake kinapotea. Badilisha kitu hicho menyu ikiwa imefungwa tu na paneli yake ya mwisho imemaliza kutoweka (sekunde chache baada ya kufungwa): menyu inayopandishwa tena paneli ikiwa wazi au inatoweka inaweza kubaki ikionyesha paneli ya zamani. Mfano wa viewport husubiri kufungwa.

`navigation_menu_indicator` ni ya hiari: mshale mdogo chini ya kichocheo kilicho wazi (au chini ya kiungo cha sasa cha ngazi ya juu paneli zote zikiwa zimefungwa).

## Paneli iliyo wazi

- Mtumiaji hufungua paneli kwa kuacha kielekezi juu ya kichocheo chake, au kwa `Enter`, `Space` au mguso, na kuifunga kwa `Escape`, kubofya nje, kuhamisha kitovu nje ya menyu, au kwa kufuata kiungo chake chochote. `open_on_hover={false}` hufanya ifunguke kwa kubofya tu.
- Seva ndiyo inayomiliki `value`, yaani `value` ya kipengee chenye paneli iliyo wazi (`nil`: paneli zote zimefungwa). Ikibadilisha, paneli hufunguka au hufungwa bila tukio lolote kurudi.
- Mtumiaji akifungua au kufunga paneli, `on_change` inapokea `%{"id" => "site-nav", "value" => "guides"}`, na `value` ni `nil` kila kitu kikifungwa, ili hali ya seva ifuate. Bila `on_change` seva haiambiwi.
- Kuunganishwa tena kunapandisha LiveView upya, na kivinjari kinabaki na kilicho wazi; `value` ya seva huchukua nafasi kwenye badiliko linalofuata.
- `MojaUI.JS.open/1` na `MojaUI.JS.close/1` ni za vijenzi vyenye hali ya `open` na hazifanyi kitu hapa: tumia `value`.

## Ukurasa wa sasa

`current` kwenye `navigation_menu_link` huweka alama kwenye kiungo cha ukurasa unaoonyeshwa: kinapata `aria-current="page"` na mtindo wa rangi ya msisitizo. Kiweke kutoka kwenye njia (`current={@live_action == :start}`); kinafuata `patch` au `navigate` bila paneli kufungwa. Kufuata kiungo hufunga menyu.

## Viungo vinavyosogea

`hover` kwenye `navigation_menu_link` ni ya kiungo chenye kichwa na maandishi ndani ya paneli: `lift` hukiinua kidogo, na `nudge` husogeza mshale ambao ni ikoni yake ya mwisho. Kitovu cha kibodi hufanya vivyo hivyo.

## Sifa

### navigation_menu

- `id`: `id` ya menyu. Kila sehemu inaipokea kama `for` na kutengeneza `id` yake kutoka kwake.
- `value`: `value` ya kipengee chenye paneli iliyo wazi (neno au atomu). Seva ndiyo inayoimiliki; ikibadilisha, paneli hufunguka au hufungwa na hakuna tukio linalorudi. `nil`: zote zimefungwa.
- `on_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akifungua au kufunga paneli: `%{"id" => id, "value" => value}`, na `value` ni `nil` kila kitu kikifungwa.
- `target`: `phx-target` ya `on_change`.
- `label`: jina la urambazaji kwa teknolojia saidizi (`aria-label`). Chaguo-msingi ni neno lililotafsiriwa la "Kuu". Toa jina kwa kila menyu iliyo kwenye ukurasa.
- `viewport`: `false`: kila paneli ni kisanduku chake chini ya kichocheo chake, na inabaki mahali pake, kwa hiyo seva inaweza kuendelea kuisasisha. `true`: paneli hufunguka kwenye kisanduku kimoja cha pamoja kinachobadilisha ukubwa (chaguo-msingi la shadcn); angalia "Mahali panapofunguka".
- `remount`: kwa `viewport` tu. Kitu chochote kinachobadilika na kinachoonyeshwa kwenye paneli, kama njia ya sasa. Thamani mpya hupandisha menyu tena; ibadilishe menyu ikiwa imefungwa. `nil`: kamwe.
- `open_on_hover`: kama kuacha kielekezi juu ya kichocheo kunafungua paneli yake. `false`: kubofya tu.
- `delay`: milisekunde kielekezi kinazokaa juu ya kichocheo kabla paneli yake haijafunguka. Ya UI SDK yenyewe: 50.
- `close_delay`: milisekunde kabla paneli haijafungwa kielekezi kinapoondoka. Ya UI SDK yenyewe: 50.
- `class`: madarasa ya ziada kwenye kipengele cha urambazaji (`relative flex …`).
- `rest`: sifa nyingine kwenye kifuniko, ambacho ni `display: contents`.
- `inner_block`: `navigation_menu_list`, na hiari `navigation_menu_indicator`.

### navigation_menu_list

- `for`: `id` ya `navigation_menu` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: sehemu za `navigation_menu_item`.

### navigation_menu_item

- `for`: `id` ya `navigation_menu` ambayo sehemu hii ni yake.
- `value`: hutaja kipengee, kwa ajili ya `value` na `on_change` na kwa `id` za sehemu zake. Kichocheo na maudhui yake hushiriki. Kipengee ambacho ni kiungo tu kinahitaji pia.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichocheo na maudhui yake, au kiungo kimoja.

### navigation_menu_trigger

- `for`: `id` ya `navigation_menu` ambayo sehemu hii ni yake.
- `value`: `value` ya `navigation_menu_item` ambayo kichocheo hiki kinafungua.
- `disabled`: kichocheo hakiwezi kufungua paneli yake.
- `class`: madarasa ya ziada kwenye kitufe cha kichocheo.
- `rest`: sifa nyingine kwenye kitufe cha kichocheo.
- `inner_block`: maandishi ya kitufe. Kishale kinafuata.

### navigation_menu_content

- `for`: `id` ya `navigation_menu` ambayo sehemu hii ni yake.
- `value`: `value` ya `navigation_menu_item` ambayo paneli hii ni yake.
- `side_offset`: pikseli kati ya kichocheo na paneli (`mt-1.5` ya shadcn). Bila kisanduku cha pamoja tu: pengo la kisanduku cha pamoja pia ni px 6.
- `class`: madarasa yanayounganishwa na ya paneli; yako hushinda (`w-96`).
- `rest`: sifa nyingine.
- `inner_block`: viungo, kwa kawaida ndani ya `ul`.

### navigation_menu_link

- `for`: `id` ya `navigation_menu` ambayo sehemu hii ni yake.
- `id`: chaguo-msingi ni `"<for>-link-<kinakoelekea>"`. Toa `id` kwa kila kiungo cha ziada kinachoelekea mahali pamoja.
- `current`: kama kiungo ni cha ukurasa unaoonyeshwa: `aria-current="page"` na mtindo wa rangi ya msisitizo. Seva ndiyo inayokimiliki.
- `navigate`: kama kwenye `Phoenix.Component.link/1`.
- `patch`: kama kwenye `Phoenix.Component.link/1`.
- `href`: kama kwenye `Phoenix.Component.link/1`.
- `hover`: mwendo chini ya kielekezi: `none`, `lift` au `nudge`.
- `close_on_select`: kama kufuata kiungo kunafunga menyu. Ya UI SDK yenyewe: ndiyo.
- `class`: madarasa ya ziada kwenye `<a>`. Kiungo cha ngazi ya juu kinatoa `navigation_menu_trigger_style()`.
- `rest`: sifa nyingine kwenye `<a>`.
- `inner_block`: maudhui ya kiungo.

### navigation_menu_indicator

- `for`: `id` ya `navigation_menu` ambayo sehemu hii ni yake.
- `follow_hover`: hufuata kichocheo kilicho chini ya kielekezi.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

## Kibodi

Mtindo: Disclosure Navigation Menu

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Husogea kwenye vichocheo na viungo vya ngazi ya juu kwa mpangilio; kutoka kwenye kichocheo kilicho wazi, ndani ya paneli yake; kupita kiungo cha mwisho cha paneli, kwenye kipengee kinachofuata |
| `Shift + Tab` | Hurudi nyuma; kutoka kiungo cha kwanza cha paneli, kwenye kichocheo chake |
| `Enter`, `Space` | Kwenye kichocheo: hufungua au hufunga paneli yake na kuacha kitovu kwenye kichocheo |
| `ArrowRight`, `ArrowLeft` | Huhamishia kitovu kwenye kipengee cha ngazi ya juu kinachofuata au kilichotangulia. Hufuata `dir`: kwenye maandishi ya kulia-kwenda-kushoto `ArrowLeft` huenda kwenye kipengee kinachofuata |
| `ArrowDown` | Kwenye kichocheo: hufungua paneli yake na kuhamishia kitovu kwenye kiungo chake cha kwanza |
| `ArrowDown`, `ArrowUp` | Ndani ya paneli, husogea kati ya viungo vyake |
| `Home`, `End` | Huenda kwenye kipengee cha kwanza au cha mwisho cha ngazi ya juu, au kiungo cha kwanza au cha mwisho cha paneli |
| `Escape` | Hufunga paneli na kurudisha kitovu kwenye kichocheo chake |
