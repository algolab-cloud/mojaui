## Matumizi

```heex
<.marker variant="separator">
  <.marker_content>Leo</.marker_content>
</.marker>
```

Kazi ikiendelea, acha maandishi yang'ae, kisha yabadilishe kazi ikiisha:

```heex
<.marker role="status">
  <.marker_content shimmer={@working}>
    {if @working, do: "Inasoma ankara 12…", else: "Ankara 12 zimesomwa"}
  </.marker_content>
</.marker>
```

## Muundo

```text
marker
├── marker_icon
└── marker_content
```

## Ufikikaji

Mstari unaobadilika wenyewe unahitaji `role="status"`, ili kisoma-skrini kisikie maandishi mapya. Aikoni imefichwa kwake na mng'ao hausemi chochote, kwa hiyo andika kinachotokea kwa maneno. Mng'ao huacha kusogea mtumiaji akiomba mwendo mdogo.
