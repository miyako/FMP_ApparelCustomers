Class extends Entity

// customerLabel — 顧客番号 + 氏名 for the 来店履歴 list (Null-safe: the
// relation is silently dropped if the catalog importer rejects it, which is
// what TestAll guards against).

Function get customerLabel() : Text
	If (This.customer=Null)
		return "?"
	End if
	return String(This.customer.customerNo)+" "+This.customer.name

// priceText — 価格 with a thousands separator for display, e.g. 29,800.
// (asserted in TestAll so the format string cannot silently regress)

Function get priceText() : Text
	return String(This.price; "###,###")
