// VisitsListRows — the 来店履歴 list rows for the current filter values,
// newest visit first (matching the 顧客管理 visit sub-list ordering).
// $from/$to may be Null (no date bounds); "" means "no filter" for the rest.

#DECLARE($from : Variant; $to : Variant; $weather : Text; $category : Text; $staff : Text; $text : Text) -> $rows : Collection

var $conds : Collection
$conds:=New collection()
var $params : Object
$params:=New object

If ($from#Null)
	$conds.push("visitDate >= :dFrom")
	$params.dFrom:=$from
End if
If ($to#Null)
	$conds.push("visitDate <= :dTo")
	$params.dTo:=$to
End if
If (Length($weather)>0)
	$conds.push("weather = :w")
	$params.w:=$weather
End if
If (Length($category)>0)
	$conds.push("category = :c")
	$params.c:=$category
End if
If (Length($staff)>0)
	$conds.push("staff = :s")
	$params.s:=$staff
End if
If (Length($text)>0)
	$conds.push("(productName = :t or customer.name = :t)")
	$params.t:="@"+$text+"@"
End if

var $sel : cs.PurchasesSelection
If ($conds.length=0)
	$sel:=ds.Purchases.all()
Else
	$sel:=ds.Purchases.query($conds.join(" and "); $params)
End if
$sel:=$sel.orderBy("visitDate desc, productName asc")

$rows:=New collection()
var $e : cs.PurchasesEntity
For each ($e; $sel)
	$rows.push(New object("ID"; $e.ID; "dateText"; String($e.visitDate; "yyyy/MM/dd"); "customerLabel"; $e.customerLabel; "productName"; $e.productName; "category"; $e.category; "size"; $e.size; "color"; $e.color; "priceText"; $e.priceText; "staff"; $e.staff))
End for each
