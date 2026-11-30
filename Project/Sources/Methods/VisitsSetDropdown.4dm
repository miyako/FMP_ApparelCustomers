// VisitsSetDropdown — selects $value in an object-based dropdown (index is
// 0-based; -1 = no selection). currentValue is display-only (dropdown.md).

#DECLARE($dropdown : Object; $value : Variant)

If ($value=Null)
	$dropdown.index:=-1
Else
	$dropdown.index:=$dropdown.values.indexOf($value)
End if
