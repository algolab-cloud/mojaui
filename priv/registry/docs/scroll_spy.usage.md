## Usage

Each item is a label and the `id` of its section.

```heex
<.scroll_spy id="contents" title="On this page" items={[{"Rent", "rent"}, {"Repairs", "repairs"}]} />

<section id="rent" class="scroll-mt-24">
  <h2>Rent</h2>
</section>
<section id="repairs" class="scroll-mt-24">
  <h2>Repairs</h2>
</section>
```

## In a box that scrolls

Give `root` the selector of the box, and an `offset` that fits it. Without `root` the list follows the page.

```heex
<.scroll_spy id="rules" root="#rules-text" offset={24} label="House rules" items={[{"Guests", "guests"}]} />

<div id="rules-text" tabindex="0" role="region" aria-label="The text" class="h-64 overflow-y-auto">
  <section id="guests">
    <h2>Guests</h2>
  </section>
</div>
```

## A header that stays

A fixed header covers the heading that a link goes to. Give the sections a scroll margin, such as `scroll-mt-24`, and keep `offset` at least that large.
