## Usage

```heex
<.dropdown_menu id="model">
  <.dropdown_menu_trigger>
    <.button variant="ghost" size="sm">Balanced</.button>
  </.dropdown_menu_trigger>
  <.dropdown_menu_content>
    <.dropdown_menu_radio_group name="model" value={@model} on_change="model">
      <.dropdown_menu_radio_item value="quick">Quick</.dropdown_menu_radio_item>
      <.dropdown_menu_radio_item value="balanced">Balanced</.dropdown_menu_radio_item>
    </.dropdown_menu_radio_group>
  </.dropdown_menu_content>
</.dropdown_menu>
```

Say in a few words what each model is good for. Check on the server that the person may use the one that was chosen.

## Composition

```text
prompt_input
└── dropdown_menu (in the slot tools)
    ├── dropdown_menu_trigger
    └── dropdown_menu_content
        └── dropdown_menu_radio_group
            └── dropdown_menu_radio_item
```

## Accessibility

The button shows the choice; let its name also say what is chosen, such as "Model: Balanced".
