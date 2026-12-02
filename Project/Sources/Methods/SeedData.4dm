// SeedData — seeds the FileMaker sample data (app0130 「アパレル顧客管理」) verbatim.
// Source of truth: fm/アパレル顧客管理.fmp12 dumped with fmp2json (fmp.json).
// Idempotent: runs only when the database is empty.
//
// Port decisions (see README):
// - 購入.顧客外部キー holds the related customer's UUID with every hex letter
//   [A-F] stripped (digits only). The mapping is re-derived here from each
//   customer's fmUUID (FmUUIDDigits) instead of being hardcoded, and every
//   purchase must resolve — a seed failure means the mapping rule broke.
// - 価格 "9800円" (レインコート) is normalised to 9800 (numeric price field).
// - 購入.写真 (container) is seeded empty: fmptools does not extract pictures.
// - Text values are kept verbatim, including trailing spaces and the
//   full-width space in "SLIM CHINO PANTS　" / "RIBBON　HAT ".

var $customers : cs.CustomersSelection
var $purchases : cs.PurchasesSelection

$customers:=ds.Customers.all()
$purchases:=ds.Purchases.all()

If (($customers.length>0) || ($purchases.length>0))
	return
End if

// --- customers: fmUUID, customerNo, name, nameKana, birthDate, postalCode, address, staff, notes, sex ---
var $customerRows : Collection
$customerRows:=New collection()
$customerRows.push(New object("fmUUID"; "CBF9579B-CB11-43BD-813A-CE65A5238713"; "customerNo"; 10001; "name"; "河野 純太"; "nameKana"; "こうの じゅんた"; "birthDate"; "1973-01-20"; "postalCode"; "202-0002"; "address"; "東京都西東京市ひばりヶ丘北8-2-9"; "staff"; "鈴木"; "notes"; "好きなスタイル：カジュアル"; "sex"; "男性"))
$customerRows.push(New object("fmUUID"; "FB229C78-1DFC-4098-B534-D14B8D99005C"; "customerNo"; 10002; "name"; "川西 智子"; "nameKana"; "かわにし ともこ"; "birthDate"; "1993-02-15"; "postalCode"; "343-0814"; "address"; "埼玉県越谷市東柳田町9-11-5"; "staff"; "佐々木"; "sex"; "女性"))
$customerRows.push(New object("fmUUID"; "30D793B9-3F62-4786-A93E-BF0A316E3C56"; "customerNo"; 10003; "name"; "佐藤 恵之介"; "nameKana"; "さとう けいのすけ"; "birthDate"; "1988-09-29"; "postalCode"; "185-0013"; "address"; "東京都国分寺市西恋ヶ窪6-11-5"; "staff"; "斉藤"; "sex"; "男性"))
$customerRows.push(New object("fmUUID"; "C4537C5E-6426-41B9-B189-B59144CEBF0D"; "customerNo"; 10004; "name"; "白石 るり"; "nameKana"; "しらいし るり"; "birthDate"; "1996-11-18"; "postalCode"; "156-0055"; "address"; "東京都世田谷区船橋5-15-2"; "staff"; "鈴木"; "sex"; "女性"))
$customerRows.push(New object("fmUUID"; "39B4699B-671C-44F9-9059-CB5301BDD613"; "customerNo"; 10005; "name"; "大谷 克昭"; "nameKana"; "おおや かつあき"; "birthDate"; "1977-05-19"; "postalCode"; "207-0016"; "address"; "東京都東大和市仲原3-7-7"; "staff"; "田中"; "sex"; "男性"))

// --- purchases: fmUUID, fmCustomerKey, visitDate, weather, staff, memo, productName, category, size, color, price, notes ---
var $purchaseRows : Collection
$purchaseRows:=New collection()
$purchaseRows.push(New object("fmUUID"; "37A99622-2E18-44F1-9D40-6B1C254097DC"; "fmCustomerKey"; "95791143813655238713"; "visitDate"; "2023-06-03"; "weather"; "曇り"; "staff"; "鈴木"; "productName"; "SLIM CHINO PANTS　"; "category"; "ボトムス"; "size"; "32"; "color"; "BEIGE"; "price"; "17000"))
$purchaseRows.push(New object("fmUUID"; "8578EDDD-E67A-4813-A25B-101A9A48BA35"; "fmCustomerKey"; "229781409853414899005"; "visitDate"; "2023-06-17"; "weather"; "晴れ"; "staff"; "田中"; "productName"; "STRETCH JACKET"; "category"; "アウター"; "size"; "S"; "color"; "PINK"; "price"; "29000"))
$purchaseRows.push(New object("fmUUID"; "DC712244-DD79-4E5B-8E0D-A70959717948"; "fmCustomerKey"; "3079393624786930316356"; "visitDate"; "2023-06-24"; "weather"; "晴れ"; "staff"; "斉藤"; "productName"; "FAKE DOWN VEST "; "category"; "アウター"; "size"; "XL"; "color"; "BLACK"; "price"; "29000"; "notes"; "予約商品"))
$purchaseRows.push(New object("fmUUID"; "140FDD6F-214A-4AB2-B421-EAE29C4653DF"; "fmCustomerKey"; "95791143813655238713"; "visitDate"; "2023-06-18"; "weather"; "晴れ"; "staff"; "佐々木"; "productName"; "REGULAR COLLAR SHIRTS"; "category"; "トップス"; "size"; "M"; "color"; "WHITE"; "price"; "11000"))
$purchaseRows.push(New object("fmUUID"; "635391C0-F033-4448-B69B-4875169F9988"; "fmCustomerKey"; "229781409853414899005"; "visitDate"; "2023-07-02"; "weather"; "曇り"; "staff"; "佐々木"; "memo"; "ご夫婦でご来店"; "productName"; "KNIT CARDIGAN"; "category"; "トップス"; "size"; "M"; "color"; "BEIGE"; "price"; "12800"; "notes"; "BLACKも検討中"))
$purchaseRows.push(New object("fmUUID"; "D4B7D9D3-478A-4BB4-9635-AA7A49E3510B"; "fmCustomerKey"; "39469967144990595301613"; "visitDate"; "2023-07-18"; "weather"; "晴れ"; "staff"; "田中"; "memo"; "来週日曜日にご来店予定"; "productName"; "COTTON TEE LONG"; "category"; "トップス"; "size"; "XL"; "color"; "PURPLE"; "price"; "5800"; "notes"; "昨年はBLACKを買っていただいた"))
$purchaseRows.push(New object("fmUUID"; "550D028B-3AF8-4156-A260-7281BDE894CD"; "fmCustomerKey"; "95791143813655238713"; "visitDate"; "2023-07-12"; "weather"; "曇り"; "staff"; "鈴木"; "productName"; "STRIPE SOCKS"; "category"; "その他"; "size"; "26cm~28cm"; "color"; "ORANGE"; "price"; "990"))
$purchaseRows.push(New object("fmUUID"; "6F00EA10-32F7-4671-A7B1-045C1B5E9A14"; "fmCustomerKey"; "3079393624786930316356"; "visitDate"; "2023-06-24"; "weather"; "晴れ"; "staff"; "斉藤"; "productName"; "NYLON BACKPACK"; "category"; "その他"; "size"; "なし"; "color"; "BLACK"; "price"; "29800"))
$purchaseRows.push(New object("fmUUID"; "CE757876-AC8C-4B93-ADC4-87B85854A6EB"; "fmCustomerKey"; "39469967144990595301613"; "visitDate"; "2023-06-18"; "weather"; "晴れ"; "staff"; "斉藤"; "productName"; "LINEN JACKET"; "category"; "アウター"; "size"; "XL"; "color"; "BROWN"; "price"; "21000"))
$purchaseRows.push(New object("fmUUID"; "05089672-80D3-45E0-A79B-6E2CB492FCE0"; "fmCustomerKey"; "453756426419189591440"; "visitDate"; "2023-06-21"; "weather"; "雨"; "staff"; "鈴木"; "productName"; "FLOWER PRINT SKIRT"; "category"; "ボトムス"; "size"; "FREE"; "color"; "BLACK"; "price"; "13000"))
$purchaseRows.push(New object("fmUUID"; "2F8FC3F3-EF38-4026-BF6A-64454C55E8F0"; "fmCustomerKey"; "453756426419189591440"; "visitDate"; "2023-07-01"; "weather"; "曇り"; "staff"; "佐々木"; "productName"; "NYLON COAT"; "category"; "アウター"; "size"; "M"; "color"; "BEIGE"; "price"; "39800"; "notes"; "SALE商品"))
$purchaseRows.push(New object("fmUUID"; "3D9811D9-91EC-4698-ACA0-23788F4C546B"; "fmCustomerKey"; "3079393624786930316356"; "visitDate"; "2023-06-24"; "weather"; "晴れ"; "staff"; "斉藤"; "productName"; "STRIPE SOCKS"; "category"; "その他"; "size"; "26cm~28cm"; "color"; "BLACK"; "price"; "990"))
$purchaseRows.push(New object("fmUUID"; "4B26F5DC-23A4-4F38-841A-15C284CF1CB3"; "fmCustomerKey"; "229781409853414899005"; "visitDate"; "2023-06-17"; "weather"; "晴れ"; "staff"; "田中"; "productName"; "FRILL COLLAR BLOUSE"; "category"; "トップス"; "size"; "S"; "color"; "BLUE"; "price"; "19800"))
$purchaseRows.push(New object("fmUUID"; "F5EF9D89-352C-4892-9ADB-19EBCE67C267"; "fmCustomerKey"; "453756426419189591440"; "visitDate"; "2023-07-01"; "weather"; "曇り"; "staff"; "佐々木"; "productName"; "RIBBON　HAT "; "category"; "その他"; "size"; "FREE"; "color"; "BEIGE"; "price"; "7500"; "notes"; "SALE商品"))
$purchaseRows.push(New object("fmUUID"; "D3255DC3-7304-49EF-B888-6B6ACF61E278"; "fmCustomerKey"; "39469967144990595301613"; "visitDate"; "2023-07-24"; "weather"; "晴れ"; "staff"; "斉藤"; "productName"; "レインコート"; "category"; "アウター"; "size"; "L"; "color"; "Blue"; "price"; "9800円"))

// --- insert customers, building fmCustomerKey → ID from the digit-stripped UUID ---
var $keyMap : Object
$keyMap:=New object

var $row : Object
var $e : cs.CustomersEntity
var $status : Object
var $i : Integer

For ($i; 0; $customerRows.length-1)
	$row:=$customerRows[$i]
	$e:=ds.Customers.new()
	$e.fmUUID:=$row.fmUUID
	$e.customerNo:=$row.customerNo
	$e.name:=$row.name
	$e.nameKana:=$row.nameKana
	$e.birthDate:=Date($row.birthDate)
	$e.postalCode:=$row.postalCode
	$e.address:=$row.address
	$e.staff:=$row.staff
	If ($row.notes#Null)
		$e.notes:=$row.notes
	End if
	$e.sex:=$row.sex
	$status:=$e.save()
	If ($status.success)
		$keyMap[FmUUIDDigits($row.fmUUID)]:=$e.ID
	Else
		throw(1001; "SeedData: customer save failed: "+$status.statusText)
	End if
End for

// --- insert purchases ---
var $p : cs.PurchasesEntity
var $customerID : Variant

For ($i; 0; $purchaseRows.length-1)
	$row:=$purchaseRows[$i]
	$customerID:=$keyMap[$row.fmCustomerKey]
	If ($customerID=Null)
		throw(1002; "SeedData: fmCustomerKey did not resolve to a customer: "+$row.fmCustomerKey)
	End if
	$p:=ds.Purchases.new()
	$p.fmUUID:=$row.fmUUID
	$p.fmCustomerKey:=$row.fmCustomerKey
	$p.customerID:=$customerID
	$p.visitDate:=Date($row.visitDate)
	$p.weather:=$row.weather
	$p.staff:=$row.staff
	If ($row.memo#Null)
		$p.memo:=$row.memo
	End if
	$p.productName:=$row.productName
	$p.category:=$row.category
	$p.size:=$row.size
	$p.color:=$row.color
	$p.price:=Num($row.price)  // "9800円" → 9800 (Num stops at the first non-numeric character)
	If ($row.notes#Null)
		$p.notes:=$row.notes
	End if
	$status:=$p.save()
	If (Not($status.success))
		throw(1003; "SeedData: purchase save failed: "+$status.statusText)
	End if
End for
