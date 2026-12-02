// VisitsLoadDetail — fills the 来店記録 detail pane from a purchase entity.

#DECLARE($id : Integer)

var $e : cs.PurchasesEntity
$e:=ds.Purchases.get($id)

If ($e=Null)
	VisitsNew
	return
End if

Form.isNew:=False
OBJECT SET ENABLED(*; "drpDCustomer"; False)

Form.d:=New object("id"; $e.ID; "visitDate"; $e.visitDate; "productName"; $e.productName; "size"; $e.size; "color"; $e.color; "price"; $e.price; "memo"; NzText($e.memo); "notes"; NzText($e.notes))
Form.dPhoto:=$e.photo
VisitsSetDropdown(Form.dWeather; $e.weather)
VisitsSetDropdown(Form.dCategory; $e.category)
VisitsSetDropdown(Form.dStaff; $e.staff)
VisitsSetDropdown(Form.dCustomer; $e.customerLabel)
