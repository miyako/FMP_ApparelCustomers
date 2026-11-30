// VisitsSave — creates or updates the visit record shown in the detail pane.

var $d : Object
$d:=Form.d
If ($d=Null)
	return
End if

If (Length(NzText($d.productName))=0)
	ALERT("商品名を入力してください。")
	return
End if
If ($d.visitDate=Null)
	ALERT("来店日を入力してください。")
	return
End if
If (Form.dCustomer.index<0)
	ALERT("顧客を選択してください。")
	return
End if

var $e : cs.PurchasesEntity
var $status : Object

If ($d.id=Null)
	$e:=ds.Purchases.new()
Else
	$e:=ds.Purchases.get($d.id)
	If ($e=Null)
		ALERT("記録が見つかりません。")
		return
	End if
End if

$e.customerID:=Form.customerIDs[Form.dCustomer.index]
$e.visitDate:=$d.visitDate
$e.productName:=NzText($d.productName)
If (Form.dWeather.index>=0)
	$e.weather:=Form.dWeather.values[Form.dWeather.index]
End if
If (Form.dCategory.index>=0)
	$e.category:=Form.dCategory.values[Form.dCategory.index]
End if
If (Form.dStaff.index>=0)
	$e.staff:=Form.dStaff.values[Form.dStaff.index]
End if
$e.size:=NzText($d.size)
$e.color:=NzText($d.color)
$e.price:=$d.price
$e.memo:=NzText($d.memo)
$e.notes:=NzText($d.notes)
$e.photo:=Form.dPhoto

$status:=$e.save()
If ($status.success)
	VisitsRefresh($e.ID)
Else
	ALERT("保存できませんでした: "+$status.statusText)
End if
