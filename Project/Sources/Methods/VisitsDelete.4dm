// VisitsDelete — drops the selected visit record.

If (Form.d.id=Null)
	return
End if

var $e : cs.PurchasesEntity
$e:=ds.Purchases.get(Form.d.id)
If ($e=Null)
	return
End if

CONFIRM("この来店記録を削除しますか？"; "削除")
If (OK#1)
	return
End if

var $status : Object
$status:=$e.drop()
If ($status.success)
	VisitsRefresh(Null)
Else
	ALERT("削除できませんでした: "+$status.statusText)
End if
