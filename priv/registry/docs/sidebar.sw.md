Menyu ya pembeni ya programu inayojikunja kuwa safu ya aikoni au kutoka nje ya ukurasa, na inayokuwa paneli kwenye simu.

Daraja B: alama na hook iliyo ndani ya faili (`.Sidebar`), pamoja na `sheet` kwa simu.

```heex
<.sidebar_provider>
  <.sidebar id="app-sidebar" open={@sidebar_open} collapsible="icon" :let={sb}>
    <.sidebar_header>…</.sidebar_header>
    <.sidebar_content>
      <.sidebar_group>
        <.sidebar_group_label>Jukwaa</.sidebar_group_label>
        <.sidebar_menu>
          <.sidebar_menu_item>
            <.sidebar_menu_button navigate="/calls" current>
              <.icon name="phone" /><span>Simu</span>
            </.sidebar_menu_button>
            <.sidebar_menu_badge>3</.sidebar_menu_badge>
          </.sidebar_menu_item>
        </.sidebar_menu>
      </.sidebar_group>
    </.sidebar_content>
    <.sidebar_footer>…</.sidebar_footer>
    <.sidebar_rail />
  </.sidebar>
  <.sidebar_inset>
    <header><.sidebar_trigger for="app-sidebar" /></header>
    …
  </.sidebar_inset>
</.sidebar_provider>
```

Sehemu ni zile za shadcn, kila moja ni kipengele chake, zikiwa na madarasa yake.

## Kompyuta na simu

Kuanzia kipimo cha `md` (768 px), menyu iko kando ya ukurasa na hujikunja: nje ya ukurasa (`collapsible="offcanvas"`, kwa kawaida) au kuwa safu ya aikoni (`collapsible="icon"`). Chini ya kipimo hicho, menyu imefichwa na `sidebar_trigger` hufungua maudhui yale yale ndani ya `sheet` kutoka upande wa menyu. Kiungo kikibonyezwa ndani ya paneli, paneli hujifunga.

Kwa hiyo menyu huonyesha maudhui yake mara mbili: mara moja kando ya ukurasa na mara moja ndani ya paneli. Slot yake inapokea `%{mobile: boolean, suffix: "" | "-mobile"}` (`:let={sb}`). Kitu chochote ndani chenye `id` (`dropdown_menu`, `sidebar_menu_button` yenye `tooltip`) kiongeze `sb.suffix` kwenye `id` yake, ili nakala mbili zisishiriki `id`: `id={"user-menu" <> sb.suffix}`.

## Wazi, imekunjwa na kuki

- `open` ni hali ya seva: `true` wazi, `false` imekunjwa. Seva ikiibadilisha, menyu hufuata bila tukio kurudi.
- Mtumiaji huikunja au kuifungua kwa `sidebar_trigger`, `sidebar_rail`, `Ctrl + B` au `⌘ + B`, au `MojaUI.JS.toggle("#app-sidebar")`. Hilo hutuma `on_open_change` na `%{"id" => "app-sidebar", "open" => false}`, na huhifadhi hali kwenye kuki `sidebar_state` kwa wiki moja, kama shadcn.
- Hook inapoanza (ukurasa ukipakiwa, au uabiri wa moja kwa moja), kuki iliyohifadhiwa hushinda `open`. Kwa hiyo hali hubaki baada ya kupakia upya na baada ya uabiri, hata kama seva haifuatilii hali hiyo.
- Kuonyesha hali iliyohifadhiwa tangu mchoro wa kwanza, soma kuki kwenye session kupitia plug, kisha uipitishe kama `open`:

```elixir
# router.ex, kwenye pipeline ya :browser baada ya :fetch_session
plug :sidebar_state
defp sidebar_state(conn, _opts),
  do: put_session(conn, "sidebar_state", conn.req_cookies["sidebar_state"])

# LiveView
def mount(_params, session, socket),
  do: {:ok, assign(socket, :sidebar_open, Sidebar.sidebar_open?(session))}
```

## Sifa

- `class`: madarasa ya ziada, yanayoshinda yale ya msingi.
- `rest`: sifa nyingine kwenye kipengele.
- `inner_block`: maudhui.

### sidebar_provider

- `style`: inaongezwa baada ya vigeu vya upana, kwa hiyo inaweza kuvibadilisha.
- `inner_block`: `sidebar` moja na `sidebar_inset` moja.

### sidebar

- `id`: `id` ya menyu. `sidebar_trigger` huipokea kama `for`; paneli ya simu ni `<id>-mobile`.
- `side`: ukingo ilipo. `start` na `end` hufuata mwelekeo wa ukurasa.
- `variant`: `sidebar`, `floating` au `inset`.
- `collapsible`: jinsi inavyojikunja: nje ya ukurasa, kuwa safu ya aikoni, au haijikunji kamwe (bila hook, bila paneli).
- `open`: wazi au imekunjwa. Seva ndiyo inayoimiliki; ikibadilisha, hakuna tukio linalorudi.
- `on_open_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akiikunja au kuifungua: `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` ya `on_open_change`.
- `cookie`: kuki inayohifadhi hali, au `false` kutohifadhi.
- `shortcut`: herufi inayoikunja na kuifungua pamoja na `Ctrl` au `⌘`, au `false` kwa hakuna.
- `label`: kichwa cha paneli ya simu kwa teknolojia saidizi. Kwa kawaida ni "Menyu ya pembeni".
- `class`: madarasa ya ziada kwenye chombo (`className` ya shadcn).
- `rest`: sifa nyingine kwenye chombo.
- `inner_block`: sehemu za menyu. Huonyeshwa mara mbili; hupokea `%{mobile: boolean, suffix: string}`.

### sidebar_trigger

- `for`: `id` ya `sidebar` inayoifungua na kuifunga.
- `label`: jina lake kwa teknolojia saidizi. Kwa kawaida ni "Fungua au funga menyu ya pembeni".

### sidebar_rail

- `label`: jina lake na `title`. Kwa kawaida ni "Fungua au funga menyu ya pembeni".

### sidebar_menu_button

- `id`: inahitajika pamoja na `tooltip`. Ongeza `suffix` ya slot.
- `current`: kipengele cha ukurasa unaoonyeshwa (`isActive` ya shadcn): mandharinyuma ya msisitizo, na `aria-current="page"` kwenye kiungo.
- `variant`: `default` au `outline`.
- `size`: `default` ni 32 px kwenda juu, `sm` 28 px, `lg` 48 px (mistari miwili, picha ya mtu).
- `tooltip`: maandishi yanayoonekana kando ya kitufe kwenye safu ya aikoni tu. Inahitaji `id`.
- `navigate`: huonyesha kiungo kinachohamia LiveView mpya.
- `patch`: huonyesha kiungo kinachosasisha LiveView ya sasa.
- `href`: huonyesha kiungo cha kawaida.
- `rest`: sifa nyingine kwenye kitufe au kiungo.
- `inner_block`: aikoni na `<span>` yenye maandishi; `span` ya mwisho hufupishwa.

### sidebar_group_action

- `label`: jina lake kwa teknolojia saidizi.
- `inner_block`: kwa kawaida aikoni moja.

### sidebar_menu_action

- `label`: jina lake kwa teknolojia saidizi.
- `show_on_hover`: imefichwa hadi kipengele kiguswe na kipanya au kipate kitovu (kuanzia `md`).
- `inner_block`: kwa kawaida aikoni moja.

### sidebar_menu_badge

- `inner_block`: idadi, kama `3`.

### sidebar_menu_skeleton

- `show_icon`: huonyesha kishika-nafasi cha aikoni pia.
- `width`: upana wa mstari wa maandishi. shadcn huchagua 50 hadi 90 % bila mpangilio; upana usiobadilika hautikisiki kila sasisho.

### sidebar_menu_sub_button

- `current`: ukurasa unaoonyeshwa: `aria-current="page"`.
- `size`: `sm` au `md`.
- `navigate`: huonyesha kiungo kinachohamia LiveView mpya.
- `patch`: huonyesha kiungo kinachosasisha LiveView ya sasa.
- `href`: huonyesha kiungo cha kawaida.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |
| `Ctrl + B`, `⌘ + B` | Hukunja au kufungua menyu; kwenye simu, hufungua au kufunga paneli |
| `Tab` | Hupita kwenye viungo na vitufe vya menyu. Menyu iliyokunjwa nje ya ukurasa hurukwa |
| `Escape` | Hufunga paneli kwenye simu na kurudisha kitovu kwenye kitufe cha kufungua |
