# Vivinjari vinavyotumika

| Kivinjari | Kuanzia toleo | Lilitolewa |
|---|---|---|
| Chrome na Edge | 114 | Mei 2023 |
| Safari, kwenye Mac na iPhone | 17 | Septemba 2023 |
| Firefox | 125 | Aprili 2024 |

`mix moja_ui.doctor` inachapisha orodha hiyohiyo.

## Kwa nini hivi

Menyu, orodha na tooltip zinakaa juu ya kila kitu kingine kwenye ukurasa. mojaui inaiachia kazi hiyo Popover API ya kivinjari, badala ya script inayohesabu tabaka. Uga kama select na date picker unashiriki kwenye fomu kupitia `ElementInternals`. Firefox ilikuwa ya mwisho kupata Popover API, katika toleo la 125.

## Katika kivinjari cha zamani

HTML na rangi zinahitaji kivinjari kinachoijua Tailwind 4, inayoanzia Chrome 111, Safari 16.4 na Firefox 128. Katika kivinjari kilicho kati ya orodha hizo mbili, kurasa zinaonekana vizuri lakini menyu na dialog huenda zisifunguke. Kwa watu wenye kivinjari kama hicho tumia [native_select](/components/native_select) badala ya select, na viungo vya kawaida badala ya menyu.

Firefox ndiyo hali ambayo Tailwind inadai zaidi yetu. Kama unahudumia matoleo ya 125 hadi 127, angalia kurasa zako humo.

## Bila JavaScript

LiveView inahitaji JavaScript, na vivyo hivyo menyu, dialog na wijeti nyingine. Vijenzi visivyo na JavaScript ni HTML ya kawaida: accordion inafunguka, native select na checkbox vinatumika, na kadi na majedwali yanasomeka. Hiyo inatosha kwa ukurasa wa controller ambao watu wanausoma tu.

## Kwenye simu

Vijenzi vinatosha upana wa 390 px, na vingi vinafanya kazi chini ya hapo. Majedwali yanakuwa kadi, na upau wa pembeni unakuwa sheet inayoteleza ndani. Orodha na menyu zinaweza kusogezwa kwa kidole.

## Tunapimia nini

Chromium, WebKit na Firefox, katika matoleo yanayokuja na Playwright. Haya ni ya karibuni. Matoleo ya zamani zaidi kwenye jedwali yanatokana na mahitaji ya msimbo, na si sehemu ya kila mzunguko wa test.
