## Matumizi

Kila kipengee ni lebo na `id` ya sehemu yake.

```heex
<.scroll_spy id="contents" title="Kwenye ukurasa huu" items={[{"Kodi", "rent"}, {"Matengenezo", "repairs"}]} />

<section id="rent" class="scroll-mt-24">
  <h2>Kodi</h2>
</section>
<section id="repairs" class="scroll-mt-24">
  <h2>Matengenezo</h2>
</section>
```

## Ndani ya kisanduku kinachosogea

Ipe `root` selector ya kisanduku, na `offset` inayokifaa. Bila `root` orodha inafuata ukurasa.

```heex
<.scroll_spy id="rules" root="#rules-text" offset={24} label="Sheria za nyumba" items={[{"Wageni", "guests"}]} />

<div id="rules-text" tabindex="0" role="region" aria-label="Maandishi" class="h-64 overflow-y-auto">
  <section id="guests">
    <h2>Wageni</h2>
  </section>
</div>
```

## Kichwa kinachobaki

Kichwa cha ukurasa kinachobaki juu kinafunika kichwa cha sehemu ambayo kiungo kinaielekea. Zipe sehemu nafasi ya kusogea, kama `scroll-mt-24`, na `offset` iwe angalau kubwa hivyo.
