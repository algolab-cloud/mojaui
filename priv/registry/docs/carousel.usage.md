## Usage

```heex
<.carousel id="photos" label="Photos" class="mx-12 max-w-xs">
  <.carousel_content>
    <.carousel_item :for={n <- 1..3}>{n}</.carousel_item>
  </.carousel_content>
  <.carousel_previous />
  <.carousel_next />
</.carousel>
```

The buttons sit outside the carousel, so leave room with `mx-12`.

## Composition

```text
carousel
├─ carousel_content
│  └─ carousel_item
├─ carousel_play
├─ carousel_previous
└─ carousel_next
```

## Options

```heex
<.carousel id="photos" label="Photos" loop per_view={2} class="md:[--per-view:3]">…</.carousel>
<.carousel id="photos" label="Photos" value={@slide} align="center" on_change="moved">…</.carousel>
<.carousel id="photos" label="Photos" autoplay={5000}>…<.carousel_play /></.carousel>
```

## Accessibility

Name the carousel with `label`. It moves on its own only with `autoplay`; then put a `carousel_play` inside, so that everyone can stop it.

## Carousel or scroll area

A carousel stops on whole slides. A `scroll_area` scrolls freely.
