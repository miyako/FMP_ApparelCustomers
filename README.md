# FMP_ApparelCustomers

「アパレル顧客管理」— a 4D 21.2 port of the Claris FileMaker sample app
[app0130](https://content.claris.com/jpapps/0130) (original by 株式会社スプラッシュ).

Original FileMaker sample © Claris International Inc. / 株式会社スプラッシュ.
This repository contains a re-implementation as a 4D project, not the original
FileMaker file (the source `.fmp12` is not distributed; see `.gitignore`).
FileMaker and Claris are trademarks of Claris International Inc.

## What it does

- **Launcher** — hub screen with 顧客管理 / 来店履歴 tiles (stays open; children
  open as second non-blocking windows).
- **顧客管理 (Customers)** — searchable customer list (顧客番号 / ふりがな / 氏名),
  detail pane (氏名, ふりがな, 〒, 住所, 生年月日, 性別, 備考) and the related
  visit list (来店日 / 購入品 / 接客担当者, newest first) — mirroring the
  original screen 2. 新規 / 保存 / 削除 included.
- **来店履歴 (Visits)** — filterable purchase history (来店日 range, 天気,
  カテゴリ, 担当者, free text over 商品名/顧客名) with a detail pane including
  the purchase photo (1 per record, as in the original) and 新規記録 / 保存 / 削除.

## Requirements

- 4D 21.2 LTS (developed and tested on build 100695, macOS arm64)

## Running

Open `Project/FMP_ApparelCustomers.4DProject` with 4D. On startup the sample
data (5 customers, 15 purchase records, from the original sample) is seeded
automatically if the database is empty.

## Structure

```
Project/Sources/
  catalog.4DCatalog        Customers + Purchases, relation customer/visits
  DatabaseMethods/onStartup.4dm
  Methods/                 Start, SeedData, TestAll, per-screen logic, 4dcli assets
  Classes/                 CustomersEntity (computed latestVisit), PurchasesEntity
  Forms/Launcher|Customers|Visits/
docs/
  ref/                     original app screenshots (OCR reference)
  shots/                   runtime captures of this port (4D 21.2)
  PORT_NOTES.md            port decisions, per field/table
fmp.json                   fmp2json dump of the original .fmp12 (source of truth)
fm/                        original .fmp12 (gitignored, not distributed)
tools/                     vendored helper binaries (see skills repo)
```

## Field mapping highlights

| FileMaker | 4D | Note |
|---|---|---|
| 顧客.主キー (UUID) | `Customers.fmUUID` (text) | kept verbatim for provenance; PK is a longint `ID` |
| 購入.顧客外部キー | `Purchases.customerID` (longint FK) | the original column stores the related UUID **with every hex letter stripped**; resolved at seed time, original token kept in `fmCustomerKey` |
| 顧客.最新来店日 | `CustomersEntity.latestVisit` | unstored calculation, rebuilt as a computed attribute |
| 購入.価格 "9800円" | `Purchases.price` (longint) | normalised to 9800 |
| 購入.写真 (container) | `Purchases.photo` (picture) | seeded empty — container pictures are not extractable via fmp2json |
| 監査フィールド (作成/修正…) | — | dropped |

Text values are seeded **verbatim**, including trailing spaces and the
full-width space in `SLIM CHINO PANTS　` / `RIBBON　HAT ` — asserted by tests.
See `docs/PORT_NOTES.md` for the full table.

## Tests

Headless (tool4d, no UI):

```sh
"/Applications/4D 21.2 LTS (100695)/tool4d.app/Contents/MacOS/tool4d" \
  --project "$PWD/Project/FMP_ApparelCustomers.4DProject" \
  --startup-method=TestAll \
  --data /tmp/app0130-test/Test.4DD --create-data --skip-onstartup
```

Gate on the `PASS all tests` marker (never the exit code). The suite asserts
row counts, seed idempotency, FK integrity (every purchase resolves its
customer — the relation was not silently dropped), the digit-stripped-UUID
rule on all 15 rows, the computed `latestVisit`, verbatim text, price
normalisation and the fixed-value sets (天気/カテゴリ).

UI captures (`docs/shots/`) were taken with the full 4D 21.2 app via the
`dialog_screenshot` chain from the [4dcli skill](https://github.com/miyako/skills).

## Tooling

`tools/` holds binaries from [miyako/skills](https://github.com/miyako/skills)
v0.1.0 (fmptools, boon, xmllint, tool4d-lsp-stdio) used for schema validation
(`base.dtd`), form schema validation (`formsSchema.json`) and project-wide
syntax checks.
