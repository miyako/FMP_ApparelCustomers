// CustomersDelete — drops the selected customer. The catalog relation is
// integrity="reject", so a customer with visit records cannot be dropped:
// report that instead of a silent failure.

If (Form.d.id=Null)
	return
End if

var $e : cs.CustomersEntity
$e:=ds.Customers.get(Form.d.id)
If ($e=Null)
	return
End if

CONFIRM("この顧客を削除しますか？"; "削除")
If (OK#1)
	return
End if

var $status : Object
$status:=$e.drop()
If ($status.success)
	CustomersRefresh(Null)
Else
	ALERT("削除できませんでした: "+$status.statusText)
End if
