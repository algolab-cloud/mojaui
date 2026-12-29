Ikoni ya aina ya faili, inayotambuliwa kwa jina la faili au aina yake ya MIME.

Ni markup tu, bila JavaScript.

```heex
<.file_type name="lease.pdf" />
<.file_type type="image/png" variant="tile" />
```

Aina zimepangwa katika familia (PDF, hati, lahajedwali, picha, na kadhalika), na kila familia ina mchoro na rangi ya mandhari. Michoro ni yetu wenyewe na inaonyesha kilichomo kwenye faili, si programu iliyoitengeneza. Kiambishi cha mwisho kinaangaliwa kwanza, kisha aina ya MIME. Faili lisilojulikana linapata ukurasa wa kawaida wenye kiambishi chake.

`variant` ni `page` (karatasi), `tile` (mraba laini), `solid` (mraba uliojazwa), `label` (mraba wenye kiambishi) au `plain` (mchoro peke yake). Kuanzia ukubwa wa `lg`, ukurasa unaonyesha kiambishi pia; `extension` inakiwasha au kukizima.

## Kwa maandishi yako

`family/2` inatoa familia, `family_name/1` jina lake katika lugha ya ukurasa ("Lahajedwali"), na `extension/1` kiambishi:

```heex
<td>{family_name(family(file.name))}</td>
```

Ikoni haisemi chochote kwa kisoma skrini, kwa kuwa jina la faili huwa kando yake. Pale inaposimama peke yake, ipe `label`.

## Sifa

- `name`: jina la faili: `lease.pdf`. Njia nzima inafanya kazi pia.
- `type`: aina yake ya MIME, kwa faili ambalo jina lake halisemi ni nini.
- `family`: familia yenyewe, ukiijua.
- `variant`: karatasi, mraba laini au uliojazwa, mraba wenye kiambishi, au bila kitu nyuma.
- `size`: ukurasa una urefu wa pikseli 20, 24, 40, 56 au 80, mraba 20, 24, 40, 48 au 64.
- `tone`: rangi ya familia, kijivu, au rangi ya maandishi yanayoizunguka.
- `extension`: huandika kiambishi kwenye ukurasa. Kawaida ni `true` kuanzia ukubwa wa `lg`.
- `label`: jina la kisoma skrini, pale jina la faili lisipokuwa kando yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
