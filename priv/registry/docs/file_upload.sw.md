Eneo la kuangushia na kitufe cha upakiaji wa LiveView, na faili zilizochaguliwa zimeorodheshwa chini yake.

HTML na hook yetu (`.FileUpload`), bila UI SDK. Inaonyesha `allow_upload` ya LiveView yako: faili, saizi, maendeleo, kukataliwa na picha ndogo. Upakiaji ni wa LiveView, kwa hiyo iweke ndani ya fomu yenye `phx-change`, kisha sitisha na utumie faili kama kawaida.

```heex
<form id="docs-form" phx-change="validate" phx-submit="save">
  <.file_upload id="docs" upload={@uploads.docs} on_cancel="cancel" />
</form>
```

Idadi ya faili na zinazokubaliwa zinatoka kwa `allow_upload` (`max_entries`, `accept`, `max_file_size`). Faili kubwa mno, ya aina isiyoruhusiwa au iliyozidi idadi huorodheshwa pamoja na sababu. Faili iliyoshindikana kupakiwa ina kitufe cha kujaribu tena. Kama kivinjari hakina tena faili hiyo, kichagua faili hufunguka. `compact` huonyesha kitufe na orodha tu. Baada ya kuunganishwa upya orodha huwa tupu; kama faili zilikuwa zimeorodheshwa, ujumbe unasema muunganisho ulipotea na zichaguliwe tena.

Ukiweka `animate` faili iliyochaguliwa inapanda kwenye orodha, na aikoni ya eneo inainuka faili ikishikiliwa juu yake. `icon` ni aikoni nyingine ya eneo hilo.

## Sifa

- `id`: kitambulisho; ni lazima.
- `upload`: upakiaji kutoka `allow_upload`; ni lazima.
- `on_cancel`: jina la tukio au `JS`, hutumwa na `phx-value-ref`; ni lazima.
- `target`: `phx-target` ya `on_cancel`.
- `label`: maandishi ya kitufe.
- `description`: mstari unaoeleza kinachoruhusiwa.
- `compact`: kitufe na orodha, bila eneo la kuangushia.
- `preview`: picha ndogo ya faili ya picha; ikiwa kivinjari hakiwezi kuionyesha, aikoni huonekana badala yake.
- `icon`: aikoni ya eneo la kudondoshea.
- `animate`: faili iliyochaguliwa inapanda kwenye orodha, na eneo linajibu faili ikishikiliwa juu yake.
- `disabled`: imezimwa.
- `errors`: ujumbe wako mwenyewe wa hitilafu.
- `error_text`: kitendakazi kinachogeuza hitilafu ya upakiaji kuwa maandishi.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine za HTML.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. `Tab` hufikia ingizo la faili, kisha vitufe vya kila faili. `Enter` au `Space` kwenye ingizo hufungua kichagua faili. Faili ikiondolewa, kitovu huhamia kwenye kitufe cha faili inayofuata au kurudi kwenye ingizo.
