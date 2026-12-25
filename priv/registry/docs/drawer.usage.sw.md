## Usage

```heex
<.drawer id="goal">
  <.drawer_trigger for="goal" variant="outline">Weka lengo</.drawer_trigger>
  <.drawer_content for="goal">
    <.drawer_header>
      <.drawer_title for="goal">Lengo la siku</.drawer_title>
      <.drawer_description for="goal">Simu ngapi kwa siku?</.drawer_description>
    </.drawer_header>
  </.drawer_content>
</.drawer>
```

## Composition

```text
drawer
├─ drawer_trigger
└─ drawer_content
   ├─ drawer_header
   │  ├─ drawer_title
   │  └─ drawer_description
   └─ drawer_footer
      └─ drawer_close
```

## Ufikikaji

Kuburuta si njia pekee ya kufunga: Escape na `drawer_close` pia hufanya kazi.

## Drawer au dialog

Drawer inafaa simu na kidole gumba. Dialog inafaa skrini pana.
