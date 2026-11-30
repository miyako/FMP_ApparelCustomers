// btnClear — resets the filter controls and shows every record.

If (FORM Event.code=On Clicked)
	Form.fDateFrom:=Null
	Form.fDateTo:=Null
	Form.fWeather.index:=0
	Form.fCategory.index:=0
	Form.fStaff.index:=0
	Form.fText:=""
	VisitsRefresh(Null)
End if
