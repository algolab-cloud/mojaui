Mfululizo mfupi wa maswali, yanayoulizwa hatua moja kwa wakati.

HTML pamoja na hook iliyowekwa pamoja (`phx-hook=".Questionnaire"`),
hakuna UI SDK.

```heex
<.questionnaire
  id="setup"
  for={@form}
  step={@step}
  on_change="change"
  on_step="step"
  on_submit="save"
>
  <:question
    field={:role}
    title="Unafanya kazi gani?"
    options={[{"Ubunifu", "design"}, {"Ujenzi", "build"}]}
    required
  />
  <:question field={:tools} type="multiple" title="Zana zipi?" options={@tools} />
  <:question field={:notes} type="text" title="Kuna lingine?" />
</.questionnaire>
```

**Majibu ni sehemu za fomu.** Kijenzi ni `<form>` moja. Kila swali hubaki
kwenye ukurasa, na yasiyo kwenye skrini huwa `hidden`, kwa hiyo kila tukio
hubeba majibu yote. Swali la `single` hutuma maandishi, `multiple` hutuma orodha,
na `text` hutuma maandishi. Swali lisilo na jibu hutuma `""` (`[""]` kwa
`multiple`).

**Seva inashikilia hatua.** `step` huanza na 1, na kijenzi hakiibadilishi
chenyewe:

- `on_change` ni `phx-change` ya fomu. Hifadhi majibu.
- `on_step` huomba hatua nyingine: `%{"step" => "2"}`. Kitufe cha kuendelea hutuma majibu pamoja nayo, kwa hiyo kagua jibu la sasa hapo na ubaki kwenye hatua hiyo likiwa na kosa. Kurudi na kuruka havitumi majibu, na kuruka huongeza `"skip" => "role"`, sehemu ya kufuta.
- `on_submit` ni kuwasilisha kwa hatua ya mwisho, pamoja na majibu yote.

Muunganisho ukikatika, LiveView hurudisha fomu kupitia `on_step`, ikiwa na majibu
na hatua ambayo mtu alikuwa. Hifadhi majibu yakiwepo, kisha weka hatua; hakuna
msimbo mwingine unaohitajika. Yahifadhi kama yalivyokuja, usiyachanganye na ya
zamani: ufunguo wa `_unused_` uliobaki huficha kosa.

Swali la `required` halina kitufe cha kuruka. Seva huamua maana ya jibu
linalokosekana: ipe fomu kosa la sehemu hiyo, na swali litalionyesha.

Baada ya hatua, hook huhamisha kitovu hadi kwenye swali jipya, ili kisoma skrini
kisome namba, kichwa na maelezo yake.

## Sifa

- `id`: Id ya fomu. Id za sehemu zake hutokana nayo.
- `for`: Fomu inayoshikilia majibu, kutoka `to_form/2`.
- `step`: Swali lililo kwenye skrini, kuanzia 1. Ni la seva.
- `on_change`: `phx-change` ya fomu: jibu limebadilika.
- `on_step`: Jina la tukio la kuendelea, kurudi na kuruka, na la kurejesha fomu baada ya kuunganishwa tena. Hupokea `step`, hatua iliyoombwa.
- `on_submit`: `phx-submit` ya hatua ya mwisho.
- `target`: `phx-target` ya matukio hayo matatu.
- `progress`: umbali uliofikiwa: `text` (kwa maneno) au `bar` (kwa maneno na upau).
- `animate`: kila swali linapanda mahali pake.
- `submit_label`: Kitufe cha hatua ya mwisho. Kawaida ni neno lililotafsiriwa la "Submit".
- `class`: Huunganishwa baada ya madarasa ya msingi.
- `rest`: Huwekwa kwenye `<form>`.
- `question`: Hatua moja: `field`, `title`, `description`, `type` (`single`, `multiple` au `text`), `options`, `placeholder` na `required`.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Tab`, `Shift+Tab` | Husogea kati ya majibu ya swali na vitufe |
| `ArrowDown`, `ArrowUp` | Husogea hadi jibu lingine na kulichagua, katika swali la `single` |
| `Space` | Huchagua jibu lenye kitovu, au huliondoa katika swali la `multiple` |
| `Enter` | Kwenye chaguo, huenda swali linalofuata, au huwasilisha la mwisho. Katika swali la `text`, huanza mstari mpya |
