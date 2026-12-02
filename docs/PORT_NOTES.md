# Port notes — アパレル顧客管理 (app0130) → 4D 21.2

Source: Claris FileMaker sample app app0130 「アパレル顧客管理」 by 株式会社スプラッシュ.
The `.fmp12` was dumped with `fmp2json` (see `fmp.json` at the repo root); the
dump contains tables/columns/records only — no layouts, scripts or value
lists — so the UI was reconstructed from the original screenshots
(`docs/ref/ss-0130-1.jpg`, `ss-0130-2.jpg`) and the app feature list.

## Tables

| FileMaker | 4D | Rows seeded |
|---|---|---|
| 顧客 | Customers | 5 |
| 購入 | Purchases | 15 |
| blank | — (not ported) | scratch table in the original, empty |

## Field mapping

### Customers (顧客)

| FileMaker | 4D field | Type | Decision |
|---|---|---|---|
| 主キー | fmUUID | text | kept verbatim for provenance; 4D longint PK `ID` added |
| 作成情報タイムスタンプ / 作成者 / 修正情報タイムスタンプ / 修正者 | — | | audit fields dropped |
| 顧客番号 | customerNo | longint | 10001–10005 in the sample |
| 氏名 | name | text | not null |
| 氏名ふりがな | nameKana | text | |
| 生年月日 | birthDate | date | |
| 郵便番号 | postalCode | alpha(10) | e.g. `202-0002` |
| 住所 | address | text | |
| 担当者_顧客 | staff | alpha(50) | 鈴木 / 佐々木 / 斉藤 / 田中 |
| 備考 | notes | text | |
| 性別 | sex | alpha(10) | 男性 / 女性 (radio buttons, `radioGroup: "gender"`) |
| 最新来店日 | computed `latestVisit` | date | **unstored calculation** — absent from every dumped record; rebuilt as `max(visits.visitDate)` in `CustomersEntity.4dm` |

### Purchases (購入)

| FileMaker | 4D field | Type | Decision |
|---|---|---|---|
| 主キー | fmUUID | text | as above |
| audit fields | — | | dropped |
| 顧客外部キー | customerID (FK) + fmCustomerKey | longint + text | see below |
| 来店日 | visitDate | date | not null |
| 天気 | weather | alpha(10) | 晴れ / 曇り / 雨 |
| 担当者_来店 | staff | alpha(50) | |
| メモ | memo | text | |
| 商品名 | productName | text | not null; **verbatim** incl. trailing spaces |
| カテゴリ | category | alpha(20) | トップス / ボトムス / アウター / その他 |
| サイズ | size | alpha(20) | 32 / S / M / L / XL / FREE / 26cm~28cm / なし |
| カラー | color | alpha(20) | |
| 写真 | photo | picture | seeded empty; container pictures are not extractable via fmp2json (the dump holds internal refs like `0A`) |
| 価格 | price | longint | one dump row holds `"9800円"` → normalised to 9800 (`Num` stops at the first non-numeric character) |
| 備考 | notes | text | |

## The 顧客外部キー encoding (key finding)

`購入.顧客外部キー` does not store the related customer's UUID. It stores the
UUID **with every hex letter `[A-F]` (and the dashes) stripped** — digits only:

```
顧客.主キー            CBF9579B-CB11-43BD-813A-CE65A5238713
購入.顧客外部キー      95791143813655238713
```

Verified programmatically for all 15 rows: `FmUUIDDigits(customer.fmUUID) =
purchase.fmCustomerKey` holds exactly, and each customer has exactly 3
purchases. The mapping is re-derived at seed time (`FmUUIDDigits.4dm`) instead
of being hardcoded, and `SeedData` throws if any key fails to resolve.
`TestAll` re-asserts the rule, so a future schema change that silently breaks
the relation (longint endpoints are mandatory — text endpoints are dropped by
the 21.2 importer) is caught by the headless gate.

## UI reconstruction

The original layouts are unrecoverable from the `.fmp12` (not a ZIP container
internally), so the two screens visible in the screenshots were rebuilt to
match, and the 来店履歴 screen (not shown in any screenshot) was designed from
the feature list: 来店履歴の記録/管理, 購入品登録, 写真登録 (1つまで),
絞り込み検索.

Startup pattern follows the 4dstartup skill: `onStartup` hops to worker 1 and
opens the Launcher hub; tiles open child browsers as second non-blocking
windows with reuse-by-title; 戻る uses the `cancel` standard action.

## Verified on 4D 21.2 LTS (build 100695)

- `xmllint --dtdvalid schemas/4dcatalog/base.dtd` — catalog OK
- `boon formsSchema.json` — all 3 forms OK (after fixing `multiline: "wordwrap"`
  → `"yes"`; the schema only allows `yes`/`no`/`automatic`)
- `tool4d-lsp-stdio check-syntax` — 0 diagnostics project-wide
- headless `TestAll` — PASS (counts, idempotency, FK integrity, digit rule,
  computed attribute, verbatim text, price normalisation, value sets)
- runtime captures of all three forms in `docs/shots/` (data visible after
  `On Load`, visit list correctly sorted newest-first)
- `rightMargin`/`bottomMargin` are 20 on the two browser forms (0 on the
  Launcher, whose full-bleed background rectangle must reach the window
  edge). With auto-sized forms and 0 margins the edge buttons *were* the
  form boundary — the 新規 row and 戻る touched the window edge. Windows
  verified to open at exactly the new form size (1000×656 / 1100×670)
- single-line inputs carry an explicit `"multiline": "no"` (search, NO,
  氏名, ふりがな, 〒, 生年月日; Visits filter row and 購入品/サイズ/カラー/
  単価/来店日); only the free-text fields (住所, 備考, メモ) keep
  `"multiline": "yes"`
- both 新規 buttons are `"focusable": false` (clicking them does not claim
  focus) and call `GOTO OBJECT(*; …)` after creating the record, so
  keyboard focus lands on the first field of the input form (氏名 / 顧客)
- the 来店履歴 detail 顧客 popup is toggled with
  `OBJECT SET ENABLED(*; "drpDCustomer"; …)`: enabled only while a new
  record is unsaved (`VisitsNew`), disabled on load and whenever an
  existing record is loaded (`VisitsLoadDetail`); re-enabled state is not
  needed after 保存 because `VisitsRefresh` → `VisitsLoadDetail` re-locks.
  The popup is the only way to attach a customer to a new 来店記録, so it
  must stay usable in the new-record state
- the Visits filter rows originally sat on the same y-band as the page
  title `txtHeader` and rendered on top of it; rows shifted down 32 px
  (date/dropdown row → top 46, 検索 row → top 76, listbox → top 116) and
  a geometric overlap scan of the form now reports zero non-groupBox
  overlaps
- **compile gate** (`CompileAll.4dm`): `tool4d-lsp-stdio check-syntax` /
  `validate` are interpreter-grade and pass code that only the compiler
  rejects — the 4dlsp skill documents this, and it bit for real: the IDE's
  構文チェック flagged 5 compiled-mode type errors (Boolean `CONFIRM(...)`
  compared `#1`; `throw("text")` without the required Integer errorCode)
  that check-syntax reported as 0 diagnostics. `Compile project` is the
  headless equivalent of the compiler: drive it with the full 4D binary
  (`--startup-method=CompileAll`), poll the status JSON it writes, kill the
  process afterwards (`QUIT 4D` hangs there and the instance keeps the data
  file locked). tool4d cannot drive it — the compiler's progress MESSAGE
  gets intercepted and aborts the method even under `MESSAGES OFF`. The
  gate was validated with a negative control (reintroduced broken `throw`
  → `success: false` with the same タイプが一致しません the IDE reported).
  Also: `CONFIRM` is a procedure — read `OK` after it (pitfalls.md 482);
  `throw` requires `throw(errorCode; description)` or `throw(errorObj)`
- **写真 (photos)**: the original .fmp12 does contain images — 3 of 15
  購入 records carry container refs (`0A\ue000`, `08\ue000`, `0C\ue000`)
  and the file embeds three 478×640 JPEGs. fmp2json exports only the
  placeholder refs (documented limitation), so the port's 写真 field
  seeds empty. Recovering the payloads requires decoding FileMaker's
  chunked blob storage: 4096-byte blocks, each holding up to four
  1000-byte sub-chunks prefixed `07 <idx> 03 e8`, with the MAIN image
  stream, an XOR-obfuscated FNAM stream and metadata atoms (DPI_/SIZE/
  ilst) interleaved; the per-chunk stream identity is not yet decoded,
  so wiring the images in is deferred (candidate 4dfmp12 enhancement)
- **`colorScheme: "light"` pinned on every form** (4dform skill, app 0140
  round): this Mac runs Dark mode, and without the pin the button labels
  rendered white-on-white — pixel histogram of the first Launcher capture
  showed 0.0 % dark pixels in all four button regions; after the pin the
  same regions measure 2.5–4.1 % dark and OCR reads every label cleanly.

## Dirty data preserved on purpose

- `"SLIM CHINO PANTS　"` — trailing full-width space (U+3000)
- `"FAKE DOWN VEST "` / `"RIBBON　HAT "` — trailing space / full-width space inside
- `"9800円"` — the only non-numeric price (normalised; documented above)
- カラー `Blue` on the レインコート row (lowercase mixed with uppercase elsewhere)
