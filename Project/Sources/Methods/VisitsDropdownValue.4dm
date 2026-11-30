// VisitsDropdownValue — the effective filter value of an object-based
// dropdown: "" when no item is selected (index 0 is the "(指定なし)" entry).

#DECLARE($dropdown : Object) -> $value : Text

If ($dropdown.index<=0)
	$value:=""
Else
	$value:=$dropdown.values[$dropdown.index]
End if
