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
├─ carousel_previous
└─ carousel_next
```

## Accessibility

Name the carousel with `label`. It does not move on its own.

## Carousel or scroll area

A carousel stops on whole slides. A `scroll_area` scrolls freely.
