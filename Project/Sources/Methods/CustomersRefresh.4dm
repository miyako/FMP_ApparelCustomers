// CustomersRefresh — rebuilds the customer list (keeping the current search
// text) and re-selects $keepID, falling back to the first row. Reassigning
// the list box collection drops the highlight (listbox.md), so the row is
// re-selected with LISTBOX SELECT ROW.

#DECLARE($keepID : Variant)

var $rows : Collection
$rows:=CustomersListRows(NzText(Form.search))
Form.customerRows:=$rows

var $pos : Integer
var $i : Integer
For ($i; 0; $rows.length-1)
	If ($rows[$i].ID=$keepID)
		$pos:=$i+1  // list box rows are 1-based
	End if
End for

If ($pos>0)
	LISTBOX SELECT ROW(*; "lbCustomers"; $pos; lk replace selection)
	Form.selectedRow:=$rows[$pos-1]
	CustomersLoadDetail($keepID)
Else
	If ($rows.length>0)
		LISTBOX SELECT ROW(*; "lbCustomers"; 1; lk replace selection)
		Form.selectedRow:=$rows[0]
		CustomersLoadDetail($rows[0].ID)
	Else
		Form.selectedRow:=Null
		Form.d:=New object("id"; Null; "customerNo"; Null; "name"; ""; "nameKana"; ""; "postalCode"; ""; "address"; ""; "birthDate"; Null; "notes"; "")
		Form.isMale:=False
		Form.isFemale:=False
		Form.visitRows:=New collection()
	End if
End if
