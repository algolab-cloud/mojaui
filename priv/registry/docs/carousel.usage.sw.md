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
├─ carousel_previous
└─ carousel_next
```

## Ufikikaji

Ipe carousel jina kwa `label`. Haisogei yenyewe.

## Carousel au scroll area

Carousel husimama kwenye slaidi nzima. `scroll_area` husogea kwa uhuru.
