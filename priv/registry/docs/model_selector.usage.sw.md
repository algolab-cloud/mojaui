## Matumizi

```heex
<.dropdown_menu id="model">
  <.dropdown_menu_trigger>
    <.button variant="ghost" size="sm">Ya wastani</.button>
  </.dropdown_menu_trigger>
  <.dropdown_menu_content>
    <.dropdown_menu_radio_group name="model" value={@model} on_change="model">
      <.dropdown_menu_radio_item value="quick">Ya haraka</.dropdown_menu_radio_item>
      <.dropdown_menu_radio_item value="balanced">Ya wastani</.dropdown_menu_radio_item>
    </.dropdown_menu_radio_group>
  </.dropdown_menu_content>
</.dropdown_menu>
```

Sema kwa maneno machache kila modeli inafaa nini. Kagua kwenye seva kwamba mtu anaruhusiwa kutumia aliyoichagua.

## Muundo

```text
prompt_input
└── dropdown_menu (ndani ya slot tools)
    ├── dropdown_menu_trigger
    └── dropdown_menu_content
        └── dropdown_menu_radio_group
            └── dropdown_menu_radio_item
```

## Ufikikaji

Kitufe huonyesha kilichochaguliwa; jina lake liseme pia ni chaguo la nini, kama "Modeli: Ya wastani".
