## Matumizi

Ipe jina la faili, aina ya MIME, au vyote viwili.

```heex
<div class="flex items-center gap-3">
  <.file_type name="lease.pdf" />
  <span>lease.pdf</span>
</div>
```

## Mionekano

```heex
<div class="flex items-center gap-3">
  <.file_type name="rent.xlsx" variant="tile" />
  <.file_type name="roof.jpg" variant="solid" size="lg" />
  <.file_type name="photos.zip" variant="label" />
</div>
```

## Kando ya jina au peke yake

Kando ya jina la faili ikoni haisemi chochote kwa kisoma skrini. Ikiwa peke yake, ipe `label`.

```heex
<.file_type type="image/png" label="Picha" />
```

## Inasoma jina, si faili

Aina inatoka kwenye kiendelezi cha jina, kisha kwenye aina ya MIME. Vyote vinaweza kuwa na makosa, kwa hiyo usiitumie kuamua faili gani inaweza kupakiwa.
