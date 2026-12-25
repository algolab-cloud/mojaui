## Usage

```heex
<.carousel id="photos" label="Picha" class="mx-12 max-w-xs">
  <.carousel_content>
    <.carousel_item :for={n <- 1..3}>{n}</.carousel_item>
  </.carousel_content>
  <.carousel_previous />
  <.carousel_next />
</.carousel>
```

Vitufe viko nje ya carousel, kwa hiyo acha nafasi kwa `mx-12`.

## Composition

```text
carousel
├─ carousel_content
│  └─ carousel_item
├─ carousel_play
├─ carousel_previous
└─ carousel_next
```

## Chaguo

```heex
<.carousel id="photos" label="Picha" loop per_view={2} class="md:[--per-view:3]">…</.carousel>
<.carousel id="photos" label="Picha" value={@slide} align="center" on_change="moved">…</.carousel>
<.carousel id="photos" label="Picha" autoplay={5000}>…<.carousel_play /></.carousel>
```

## Ufikikaji

Ipe carousel jina kwa `label`. Husogea yenyewe kwa `autoplay` tu; hapo weka `carousel_play` ndani, ili kila mtu aweze kuisimamisha.

## Carousel au scroll area

Carousel husimama kwenye slaidi nzima. `scroll_area` husogea kwa uhuru.
