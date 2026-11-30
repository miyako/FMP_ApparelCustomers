// CustomersListRows — the 顧客管理 customer list rows, sorted by 顧客番号.
// $search matches ふりがな / 氏名 (contains) and, when purely numeric, 顧客番号.

#DECLARE($search : Text) -> $rows : Collection

var $sel : cs.CustomersSelection
var $num : Real

If (Length($search)=0)
	$sel:=ds.Customers.all().orderBy("customerNo asc")
Else
	$num:=Num($search)
	If (String($num)=$search)  // purely numeric → also match the customer number
		$sel:=ds.Customers.query("nameKana = :s or name = :s or customerNo = :n"; New object("s"; "@"+$search+"@"; "n"; $num))
	Else
		$sel:=ds.Customers.query("nameKana = :s or name = :s"; New object("s"; "@"+$search+"@"))
	End if
	$sel:=$sel.orderBy("customerNo asc")
End if

$rows:=New collection()
var $e : cs.CustomersEntity
For each ($e; $sel)
	$rows.push($e.listRow)
End for each
