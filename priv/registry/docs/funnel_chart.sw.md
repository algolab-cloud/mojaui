Faneli ya hatua, kila moja ikipungua kuelekea inayofuata, inayochorwa kwenye seva kwa SVG.

HTML tu, hakuna JavaScript. Kila hatua ni kipande kinachopungua kutoka sehemu yake ya hatua ya kwanza hadi ya hatua inayofuata, kinachochorwa kwa maumbo `layers` yaliyoingiliana, hafifu nje na imara ndani. Kila hatua inaonyesha thamani yake, sehemu yake ya hatua ya kwanza na jina lake.

```heex
<.funnel_chart
  id="collection-funnel"
  label="Kutoka bili zilizotolewa hadi kulipwa"
  stages={[
    %{label: "Zilizotolewa", value: 120},
    %{label: "Zilizofunguliwa", value: 96},
    %{label: "Zilizolipwa", value: 90, color: "chart-3"}
  ]}
/>
```

Hatua ni ramani yenye `:label` na `:value`, na hiari `:display_value` na `:color` (`"chart-1"` hadi `"chart-5"`). Faneli husomwa kama sehemu ya hatua ya kwanza, kwa hiyo hatua ya kwanza ya sifuri au orodha tupu haichori chochote: onyesha hali tupu badala yake.

Mchoro ni picha moja kwa kisoma-skrini (`label`, ambayo chaguo-msingi ni "Chati ya faneli"), na jedwali lililofichwa linaorodhesha kila hatua na thamani na sehemu yake, kwa hiyo hakuna kinachotegemea umbo.

## Nafasi nyembamba

Namba haikatwi kamwe. Seva hukokotoa upana ambao hatua zinahitaji kwa thamani na jina refu zaidi. Hatua zikiwa nyembamba mno, kwa mfano kwenye simu, maandishi hutoka kwenye mchoro na kukaa kwenye orodha chini yake. Orodha huongeza urefu, kwa hiyo `class` huweka urefu wa mchoro peke yake.

## Sifa

- `funnel_chart`: `id` (lazima), `stages` (lazima), `layers` (3 kawaida), `gap` (4 kawaida), `label`, `animate` (inajichora inapoonekana mara ya kwanza), `class`, `rest`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Hakuna chochote hapa kinachopata kitovu.
