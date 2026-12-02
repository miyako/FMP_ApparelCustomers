// 来店履歴 form method — filterable visit history with a detail pane.

If (FORM Event.code=On Load)
	SeedData

	// filter controls (index 0 = "(指定なし)")
	Form.fWeather:=New object("values"; New collection("(指定なし)"; "晴れ"; "曇り"; "雨"); "index"; 0)
	Form.fCategory:=New object("values"; New collection("(指定なし)"; "トップス"; "ボトムス"; "アウター"; "その他"); "index"; 0)
	Form.fStaff:=New object("values"; New collection("(指定なし)"; "鈴木"; "佐々木"; "斉藤"; "田中"); "index"; 0)
	Form.fDateFrom:=Null
	Form.fDateTo:=Null
	Form.fText:=""

	// detail dropdowns
	Form.dWeather:=New object("values"; New collection("晴れ"; "曇り"; "雨"); "index"; -1)
	Form.dCategory:=New object("values"; New collection("トップス"; "ボトムス"; "アウター"; "その他"); "index"; -1)
	Form.dStaff:=New object("values"; ds.Purchases.all().extract("staff").distinct().sort(); "index"; -1)

	// customer dropdown: labels + parallel ID list
	var $labels : Collection
	$labels:=New collection()
	Form.customerIDs:=New collection()
	var $c : cs.CustomersEntity
	For each ($c; ds.Customers.all().orderBy("customerNo asc"))
		$labels.push(String($c.customerNo)+" "+$c.name)
		Form.customerIDs.push($c.ID)
	End for each
	Form.dCustomer:=New object("values"; $labels; "index"; -1)

	Form.d:=New object("id"; Null; "visitDate"; Null; "productName"; ""; "size"; ""; "color"; ""; "price"; Null; "memo"; ""; "notes"; "")
	Form.dPhoto:=Null
	Form.selectedRow:=Null

	// the 顧客 popup is disabled unless a new record is unsaved
	Form.isNew:=False
	OBJECT SET ENABLED(*; "drpDCustomer"; False)

	Form.visitRows:=VisitsListRows(Null; Null; ""; ""; ""; "")
End if
