Class extends Entity

// latestVisit — the FileMaker 顧客.最新来店日 unstored calculation, rebuilt
// here from the related purchases (fmptools drops unstored calculations).

Function get latestVisit() : Date
	var $max : Date
	var $v : cs.PurchasesEntity
	For each ($v; This.visits)
		If ($max=Null) | ($v.visitDate>$max)
			$max:=$v.visitDate
		End if
	End for each
	return $max

// visitsDesc — the visit rows as the 顧客管理 screen shows them: newest first.

Function get visitsDesc() : cs.PurchasesSelection
	return This.visits.orderBy("visitDate desc, productName asc")

// listRow — one row of the 顧客管理 customer list (顧客番号 + ふりがな + 氏名).

Function get listRow() : Object
	return New object("ID"; This.ID; "customerNo"; This.customerNo; "nameKana"; This.nameKana; "name"; This.name)
