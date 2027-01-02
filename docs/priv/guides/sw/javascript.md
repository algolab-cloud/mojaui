# JavaScript na hooks

Vijenzi vingi havitumi JavaScript kabisa. Ukurasa huu unahusu vilivyobaki: script zinatoka wapi, seva na kivinjari vinazungumzaje, na jinsi ya kujiunga kwa hook yako.

## Inatoka wapi

- **Hook ndani ya faili ya kijenzi.** Baadhi ya vijenzi, kama toast na carousel, vinabeba hook yao, kama colocated hook ya LiveView. Phoenix inaikusanya programu yako inapokusanywa.
- **Wijeti.** Dialog, menyu, select na nyingine kama hizo zinachukua tabia yao kutoka UI SDK, seti ya custom elements za menyu, dialog, orodha na kalenda. Iko ndani ya kifurushi `moja_ui`, ikiwa imejengwa tayari, kwa hiyo hakuna cha kusakinisha kutoka npm.

`mix moja_ui.add` inatunza orodha ya wijeti ndani ya `assets/js/moja_ui.js`:

```js
// UI SDK widgets used by mojaui components. Managed by mix moja_ui.add.
import "moja_ui/dialog"
import "moja_ui/select"
```

Huandiki kamwe `<ui-dialog>` mwenyewe. Vijenzi vinafanya hivyo.

## Matukio kutoka kwenye wijeti

`on_change` na `on_open_change` zinapokea jina la tukio, au amri ya `JS`. Seva inapokea id ya kijenzi na hali yake mpya:

```heex
<.select id="role" name="role" label="Role" value={@role}
  options={[{"Owner", "owner"}, {"Viewer", "viewer"}]} on_change="role" />
```

```elixir
def handle_event("role", %{"id" => "role", "value" => role}, socket),
  do: {:noreply, assign(socket, role: role)}
```

Kwa dialog, menyu au popover ni `%{"id" => id, "open" => true}` au `false`.

Kinachowekwa na seva hakirudishwi kwake. Ukiweka `role` mpya, select inaionyesha na hakuna tukio linalofuata, kwa hiyo hakuna mzunguko.

### Seva ikikataa

`handle_event/3` yako inaweza kukataa chaguo: acha assign ilivyo, na wijeti inairudia. Inafanya hivyo ikishaona kwamba seva yako inashika thamani, yaani baada ya chaguo la kwanza ulilokubali. Ili kukataa hata lile la kwanza kabisa, ongeza `data-moja-controlled`:

```heex
<.toggle_group id="day" value={@day} on_change="day" label="Day" data-moja-controlled>
```

Kama seva yako inashughulikia tukio bila kushika thamani, usiiongeze: chaguo la mtu linabaki. Ijaribu chini ya [toggle_group](/components/toggle_group).

## Fungua na funga bila seva

`MojaUI.JS` inafanya kazi ndani ya `phx-click` yoyote:

```heex
<.button phx-click={MojaUI.JS.open("#confirm")}>Remove</.button>
<.button phx-click={JS.push("archive") |> MojaUI.JS.close("#confirm")}>Archive</.button>
```

Kuna `open`, `close`, `toggle` na `set_value`. Zinabadilisha wijeti ndani ya kivinjari tu, na seva haiambiwi. Kama seva inashika `open` kwenye assign, badilisha assign hiyo badala yake.

## Sema kitu kutoka kwenye seva

Ukiwa na `<.toaster id="toaster" flash={@flash} />` kwenye layout yako, kutoka kijenzi `sonner`:

```elixir
{:noreply, MojaUI.Toast.push(socket, "Removed", variant: "success")}
```

`put_flash/3` inaonekana kama toast pia.

## Hook yako kuzunguka wijeti

Wijeti inauambia ukurasa kinachotokea kwa matukio mawili yanayopanda juu, `moja:change` na `moja:open-change`. Yasikilize kwenye kipengee chochote kinachoizunguka:

```heex
<div id="watch" phx-hook=".Watch">
  <.dialog id="details">
    <.dialog_trigger for="details">Open</.dialog_trigger>
    <.dialog_content for="details">
      <.dialog_title for="details">Details</.dialog_title>
    </.dialog_content>
  </.dialog>
</div>

<script :type={Phoenix.LiveView.ColocatedHook} name=".Watch">
  export default {
    mounted() {
      this.el.addEventListener("moja:open-change", (e) => {
        this.pushEvent("changed", {id: e.detail.id, open: e.detail.open})
      })
    }
  }
</script>
```

`e.detail` ina `id` pamoja na `value` au `open`. Usisikilize matukio ya vipengee vya `ui-` vilivyo ndani. Ni vya UI SDK na vinaweza kubadilika nayo.

## Kiasi kinachotumwa

`mix moja_ui.list` inaonyesha ukubwa wa kila wijeti. Zinashiriki kiini kimoja, kwa hiyo kadhaa pamoja zina uzito mdogo kuliko jumla yao. Wijeti zote 19 katika faili moja ni takriban kB 173 baada ya gzip. Kihariri cha maandishi, [rich_text](/components/rich_text), kinaongeza kB 160 zake, kwa hiyo gawa faili ukikitumia. Majina ya emoji, kwa [emoji_picker](/components/emoji_picker), ni takriban kB 33 kwa lugha moja.

Kama kurasa chache tu zinahitaji wijeti, iache esbuild igawe faili. Ndani ya `config/config.exs`, ongeza alama mbili kwenye hoja za programu yako:

```text
js/app.js --bundle --splitting --format=esm --target=es2022 ...
```

Na ipakie kama module ndani ya `root.html.heex`:

```heex
<script type="module" phx-track-static src={~p"/assets/js/app.js"}>
</script>
```

Sasa ukurasa unaleta msimbo wa wijeti unapokuwa nayo. Kuuleta mapema, ukurasa ukiwa umetulia:

```js
requestIdleCallback(() => window.__mojaUI.preload("dialog"))
```

Upakuaji unaoshindwa unajaribiwa mara tatu zaidi. Kisha window inapata tukio la `moja:load-error`, lenye jina la wijeti ndani ya `e.detail.name`.

## Vizuri kujua

- Acha `window.liveSocket = liveSocket` ndani ya `app.js`. Bila hiyo wijeti zinafunguka na kufungwa, lakini seva haisikii chochote. Konsoli inasema hivyo.
- Kwenye ukurasa wa LiveView wijeti zinaanza view inapounganishwa. Hadi hapo zinaonyesha hali yake ya kufungwa, kwa ukubwa sahihi, kwa hiyo hakuna kinachosogea.
- Kwenye ukurasa uliotengenezwa na controller zinafanya kazi pia, kwa kuwa `app.js` iko hapo pia. Matukio ya seva tu, kama `on_change`, hayana wa kuyapokea.
