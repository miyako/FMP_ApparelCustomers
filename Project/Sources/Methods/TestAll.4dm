// TestAll — headless verification of the ported schema, seed data and
// business logic against the fmp2json dump (fmp.json).
// Run: tool4d --startup-method=TestAll --skip-onstartup --project=... --data=<abs path>
// Gate on the PASS/FAIL marker, never on the exit code (4dcli "Exit Behavior").
// LOG EVENT(Into system standard outputs; ...) is the stdout channel.

var $failures : Integer
var $log : Text

// 1. seed
SeedData

var $customers : cs.CustomersSelection
var $purchases : cs.PurchasesSelection
$customers:=ds.Customers.all()
$purchases:=ds.Purchases.all()

If ($customers.length=5)
	$log:=$log+"customers=5 OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL customers length "+String($customers.length)+" (expected 5)\n"
End if

If ($purchases.length=15)
	$log:=$log+"purchases=15 OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL purchases length "+String($purchases.length)+" (expected 15)\n"
End if

// 2. idempotency — seeding again must not duplicate
SeedData
$customers:=ds.Customers.all()
$purchases:=ds.Purchases.all()
If (($customers.length=5) && ($purchases.length=15))
	$log:=$log+"seed idempotent OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL seed not idempotent ("+String($customers.length)+"/"+String($purchases.length)+")\n"
End if

// 3. every purchase resolves its customer — the relation was NOT silently dropped
var $orphanCount : Integer
var $p : cs.PurchasesEntity
For each ($p; $purchases)
	If ($p.customer=Null)
		$orphanCount:=$orphanCount+1
	End if
End for each
If ($orphanCount=0)
	$log:=$log+"all 15 purchases resolve customer OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL "+String($orphanCount)+" purchases have customer=Null (relation dropped?)\n"
End if

// 4. the digit-stripped-UUID FK rule holds for every row
var $ruleBreaks : Integer
For each ($p; $purchases)
	If (FmUUIDDigits($p.customer.fmUUID)#$p.fmCustomerKey)
		$ruleBreaks:=$ruleBreaks+1
	End if
End for each
If ($ruleBreaks=0)
	$log:=$log+"fmCustomerKey = digits(fmUUID) OK (15/15)\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL fmCustomerKey rule broken for "+String($ruleBreaks)+" rows\n"
End if

// 5. 河野 純太 (10001) — the screenshot case: 3 visits, newest 2023-07-12
var $kono : cs.CustomersEntity
$kono:=ds.Customers.query("customerNo = :1"; 10001).first()
If ($kono=Null)
	$failures:=$failures+1
	$log:=$log+"FAIL customer 10001 not found\n"
Else
	If ($kono.name="河野 純太")
		$log:=$log+"10001 name OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 10001 name "+$kono.name+"\n"
	End if
	var $latest : Variant
	$latest:=$kono.latestVisit
	If ($latest=Date("2023-07-12"))
		$log:=$log+"10001 latestVisit=2023-07-12 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 10001 latestVisit "+String($latest)+" (expected 2023-07-12)\n"
	End if
	If ($kono.visitsDesc.length=3)
		$log:=$log+"10001 visits=3 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 10001 visits "+String($kono.visitsDesc.length)+"\n"
	End if
	// newest first, matching the screenshot: 07/12 STRIPE SOCKS, 06/18 REGULAR COLLAR SHIRTS, 06/03 SLIM CHINO PANTS
	If ($kono.visitsDesc[0].productName="STRIPE SOCKS")
		$log:=$log+"10001 newest visit STRIPE SOCKS OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 10001 newest visit "+$kono.visitsDesc[0].productName+"\n"
	End if
	If ($kono.visitsDesc[2].productName="SLIM CHINO PANTS　")
		$log:=$log+"10001 oldest visit SLIM CHINO PANTS<full-width space> OK (verbatim)\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 10001 oldest visit ["+$kono.visitsDesc[2].productName+"]\n"
	End if
	If ($kono.notes="好きなスタイル：カジュアル")
		$log:=$log+"10001 notes OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 10001 notes ["+$kono.notes+"]\n"
	End if
End if

// 6. verbatim text — full-width space and trailing space preserved
If (ds.Purchases.query("productName = :1"; "RIBBON　HAT ").length=1)
	$log:=$log+"RIBBON　HAT<space> verbatim OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL RIBBON　HAT<space> not found verbatim\n"
End if

// 7. price normalisation — the "9800円" dump row
var $raincoat : cs.PurchasesEntity
$raincoat:=ds.Purchases.query("productName = :1"; "レインコート").first()
If ($raincoat=Null)
	$failures:=$failures+1
	$log:=$log+"FAIL レインコート not found\n"
Else
	If ($raincoat.price=9800)
		$log:=$log+"レインコート price 9800 OK (was \"9800円\")\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL レインコート price "+String($raincoat.price)+"\n"
	End if
End if
var $jacket : cs.PurchasesEntity
$jacket:=ds.Purchases.query("productName = :1"; "STRETCH JACKET").first()
If ($jacket.priceText="29,000")
	$log:=$log+"priceText 29,000 OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL priceText ["+$jacket.priceText+"] (expected 29,000)\n"
End if

// 8. fixed-value sets survived the port
var $categories : Collection
$categories:=ds.Purchases.all().extract("category").distinct()
If (($categories.length=4) && ($categories.indexOf("トップス")>=0) && ($categories.indexOf("ボトムス")>=0) && ($categories.indexOf("アウター")>=0) && ($categories.indexOf("その他")>=0))
	$log:=$log+"categories OK ("+$categories.join("/ ")+")\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL categories "+$categories.join("/ ")+"\n"
End if
var $weathers : Collection
$weathers:=ds.Purchases.all().extract("weather").distinct()
If (($weathers.length=3) && ($weathers.indexOf("晴れ")>=0) && ($weathers.indexOf("曇り")>=0) && ($weathers.indexOf("雨")>=0))
	$log:=$log+"weathers OK ("+$weathers.join("/ ")+")\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL weathers "+$weathers.join("/ ")+"\n"
End if

// 9. dates parsed correctly (not 00/00/00 placeholders)
If ($kono.birthDate=Date("1973-01-20"))
	$log:=$log+"birthDate OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL birthDate "+String($kono.birthDate)+"\n"
End if

// 10. each customer has exactly 3 purchases in the sample
var $c : cs.CustomersEntity
var $badCounts : Integer
For each ($c; $customers)
	If ($c.visits.length#3)
		$badCounts:=$badCounts+1
		$log:=$log+"  customer "+String($c.customerNo)+" has "+String($c.visits.length)+" visits\n"
	End if
End for each
If ($badCounts=0)
	$log:=$log+"every customer has 3 purchases OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL "+String($badCounts)+" customers with unexpected visit count\n"
End if

If ($failures=0)
	$log:=$log+"PASS all tests\n"
Else
	$log:=$log+"FAIL "+String($failures)+" test(s)\n"
End if

LOG EVENT(Into system standard outputs; $log)
