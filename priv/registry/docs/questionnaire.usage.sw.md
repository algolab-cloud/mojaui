## Matumizi

Seva inamiliki hatua: `on_step` inaomba nyingine na `on_submit` inapokea majibu yote.

```heex
<.questionnaire id="setup" for={@form} step={@step} on_change="change" on_step="step" on_submit="save">
  <:question field={:role} title="Unafanya kazi gani?" options={[{"Usanifu", "design"}]} required />
  <:question field={:notes} type="text" title="Kuna kingine?" />
</.questionnaire>
```

## Muundo

```text
questionnaire
└── question (field, title, description, type, options)
```

## Kukagua majibu

Kagua jibu la sasa `on_step` inapofika. Kumzuia mtu, baki kwenye hatua na uweke kosa kwenye fomu.
