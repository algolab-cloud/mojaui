## Usage

```heex
<.combobox id="fruit" name="fruit" label="Tunda" options={[{"Embe", "mango"}]} />
```

Kwa `on_search` seva inatafuta; `multiple` inachukua orodha. `clearable` huongeza kitufe cha kuondoa chaguo.

## Maumbo mawili

Chaguo-msingi ni kitufe kinachofungua utafutaji. `variant="input"` huweka sehemu ya maandishi kwenye ukurasa; ukiwa na `multiple`, chaguo huwa vibandiko ndani yake.

```heex
<.combobox
  id="towns"
  name="towns"
  variant="input"
  multiple
  label="Miji"
  options={[{"Arusha", "arusha"}, {"Mwanza", "mwanza"}]}
/>
```

## Composition

```text
combobox
├─ :leading
└─ :item
```

Slot ya `:item` huchora chaguo na hupewa ulichotoa kwa chaguo hilo, kwa hiyo chaguo linaweza kuwa ramani yenye picha au mstari wa pili. Matokeo ya utafutaji wa seva huonyesha jina lake tu.

## Ufikikaji

Ipe `label`. Mishale inapita kwenye chaguo na `Enter` inachagua.

## Combobox au select

Tumia `select` kwa orodha fupi na `combobox` watu wanapohitaji kutafuta.
