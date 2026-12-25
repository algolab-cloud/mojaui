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

## Urefu wa kupumzika

```heex
<.drawer id="places" snap_points={[0.4, 0.7, 1]} on_snap_change="height">
  <.drawer_trigger for="places">Onyesha mahali</.drawer_trigger>
  <.drawer_content for="places" size="full" handle="button">…</.drawer_content>
</.drawer>
```

## Ufikikaji

Kuvuta si njia pekee: Escape na `drawer_close` pia huifunga, na kwa `handle="button"` urefu hubadilishwa kwa kubonyeza au kwa vitufe vya mishale.

## Drawer au dialog

Drawer inafaa simu na kidole gumba. Dialog inafaa skrini pana. `desktop="dialog"` hukupa zote mbili kwa msimbo mmoja, na hutunza kilichoandikwa upana wa dirisha ukibadilika.
