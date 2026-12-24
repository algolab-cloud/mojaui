# Zana za AI

Wasaidizi wa kuandika msimbo wanafanya vizuri na MojaUI kwa sababu rahisi: vijenzi viko kwenye repo yako, ambako zana inaweza kuvisoma. Mistari michache inaboresha zaidi.

## Iambie kanuni

Weka hii kwenye faili inayosomwa na zana yako, kama `AGENTS.md` au `CLAUDE.md`, na ubadilishe majina:

```text
## User interface

- Use the MojaUI components in lib/my_app_web/components/ui. Read the
  @moduledoc of a component before you use it: it has a sample and the keys.
- See what exists with `mix moja_ui.list`, and add with
  `mix moja_ui.add <name> --yes`. Never copy a component by hand.
- Do not edit a file in components/ui unless you are asked to. Pass `class`,
  or write a component of our own around it.
- Colours are tokens: bg-primary, text-muted-foreground, border-border. No
  bg-blue-500 and no hex values. New tokens go in assets/css/app.css.
- Sides are start and end: ms-4, ps-2, text-start. Not ml-4, pl-2, text-left.
- Every control in a form stands inside <.field>, which gives it the label
  and the error: <.field :let={c} field={@form[:email]} label="Email">
  <.input {c} type="email" /></.field>
- The parts of dialog, sheet, popover and tabs take `for` with the id of the
  whole: <.dialog_content for="confirm">.
- Never write a <ui-...> element.
- In tests, set a select or a date picker with MojaUI.Test.change_value/4,
  because form/3 does not see it.
- When you are done: mix compile --warnings-as-errors, mix moja_ui.lint,
  mix moja_ui.doctor, mix test.
```

Kanuni kuhusu `for` ni ya thamani. Wasaidizi wanajua toleo la React la vijenzi hivi, ambako sehemu zinatafutana zenyewe.

## Kurasa inazoweza kusoma

- `/llms.txt` inaorodhesha kila mwongozo na kijenzi cha tovuti hii kwa mstari mmoja kuhusu kila kimoja.
- Kila ukurasa unapatikana kama Markdown: ongeza `.md` kwenye anwani yake, kwa mfano `/docs/forms.md`.
- `/r/registry.json` ina vijenzi pamoja na daraja, ukubwa na mahitaji yake.

## Iache compiler isaidie

Vijenzi vinatangaza sifa zake, kwa hiyo `mix compile --warnings-as-errors` inapata sifa isiyokuwepo, thamani isiyoruhusiwa na inayohitajika iliyokosekana. Hii inanasa mengi ambayo msaidizi anayabuni. Mwache aiendeshe amri mwenyewe.

`mix moja_ui.lint --format json` inatoa makosa ya muundo kama data: orodha moja yenye faili, mstari, kanuni na ujumbe.

## Uliza vizuri

Taja vijenzi unavyotaka: "`data_table` ya ankara yenye `toolbar` ya hali, na vichujio kwenye URL". Onyesha skrini ndani ya programu yako iliyo sahihi tayari, na useme "kama hii".

Kisha angalia matokeo kama ungeangalia ya mtu yeyote: kwenye simu, kwenye giza, kwa kibodi.
