// CustomersLoadDetail — fills the 顧客管理 detail pane (Form.d, the gender
// radios and the visit list) from the customer entity.

#DECLARE($id : Integer)

var $e : cs.CustomersEntity
$e:=ds.Customers.get($id)

If ($e=Null)
	Form.d:=New object("id"; Null; "customerNo"; Null; "name"; ""; "nameKana"; ""; "postalCode"; ""; "address"; ""; "birthDate"; Null; "notes"; "")
	Form.isMale:=False
	Form.isFemale:=False
	Form.visitRows:=New collection()
	return
End if

Form.d:=New object("id"; $e.ID; "customerNo"; $e.customerNo; "name"; $e.name; "nameKana"; $e.nameKana; "postalCode"; $e.postalCode; "address"; $e.address; "birthDate"; $e.birthDate; "notes"; NzText($e.notes))
Form.isMale:=($e.sex="男性")
Form.isFemale:=($e.sex="女性")

var $rows : Collection
$rows:=New collection()
var $v : cs.PurchasesEntity
For each ($v; $e.visitsDesc)
	$rows.push(New object("dateText"; String($v.visitDate; "yyyy/MM/dd"); "productName"; $v.productName; "staff"; $v.staff))
End for each
Form.visitRows:=$rows
