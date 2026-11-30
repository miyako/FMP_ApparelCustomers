// VisitsRefresh — rebuilds the visit list from the current filter controls
// and re-selects $keepID (see CustomersRefresh for the listbox caveat).

#DECLARE($keepID : Variant)

Form.visitRows:=VisitsListRows(Form.fDateFrom; Form.fDateTo; VisitsDropdownValue(Form.fWeather); VisitsDropdownValue(Form.fCategory); VisitsDropdownValue(Form.fStaff); NzText(Form.fText))

var $pos : Integer
var $i : Integer
For ($i; 0; Form.visitRows.length-1)
	If (Form.visitRows[$i].ID=$keepID)
		$pos:=$i+1
	End if
End for

If ($pos>0)
	LISTBOX SELECT ROW(*; "lbVisits"; $pos; lk replace selection)
	Form.selectedRow:=Form.visitRows[$pos-1]
	VisitsLoadDetail($keepID)
Else
	Form.selectedRow:=Null
End if
