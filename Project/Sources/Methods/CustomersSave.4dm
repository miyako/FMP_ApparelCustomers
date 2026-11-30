// CustomersSave — creates or updates the customer shown in the detail pane.

var $d : Object
$d:=Form.d
If ($d=Null)
	return
End if

If (Length(NzText($d.name))=0)
	ALERT("氏名を入力してください。")
	return
End if

var $e : cs.CustomersEntity
var $status : Object

If ($d.id=Null)
	$e:=ds.Customers.new()
	var $max : Variant
	$max:=ds.Customers.all().max("customerNo")
	If ($max=Null)
		$max:=10000
	End if
	$e.customerNo:=$max+1
Else
	$e:=ds.Customers.get($d.id)
	If ($e=Null)
		ALERT("顧客が見つかりません。")
		return
	End if
End if

$e.name:=NzText($d.name)
$e.nameKana:=NzText($d.nameKana)
$e.postalCode:=NzText($d.postalCode)
$e.address:=NzText($d.address)
$e.birthDate:=$d.birthDate
$e.notes:=NzText($d.notes)
If (Form.isMale=True)
	$e.sex:="男性"
Else
	If (Form.isFemale=True)
		$e.sex:="女性"
	End if
End if

$status:=$e.save()
If ($status.success)
	CustomersRefresh($e.ID)
Else
	ALERT("保存できませんでした: "+$status.statusText)
End if
