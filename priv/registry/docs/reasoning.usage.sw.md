## Matumizi

```heex
<.collapsible :let={trigger} id="thought" open={@open} on_open_change="open">
  <.collapsible_trigger {trigger}>
    <.marker_content shimmer={@thinking}>
      {if @thinking, do: "Anafikiri…", else: "Alifikiri kwa sekunde 4"}
    </.marker_content>
  </.collapsible_trigger>
  <.collapsible_content class="space-y-3 text-muted-foreground">
    <p :for={{text, i} <- Enum.with_index(@thoughts)} :key={i}>{text}</p>
  </.collapsible_content>
</.collapsible>
```

Seva hushika `open`: kweli kufikiri kunapoanza, si kweli jibu linapoanza. Mtu akiifungua au kuifunga, `on_open_change` husikia, na kuanzia hapo ni uamuzi wake.

Kwenye mazungumzo ya zamani, `trace_step` iliyokunjwa inatosha.

## Muundo

```text
collapsible
├── collapsible_trigger
└── collapsible_content
```

## Ufikikaji

Mawazo hayatangazwi yanapokuja. Anayeyataka hufungua kitufe na kusoma.
