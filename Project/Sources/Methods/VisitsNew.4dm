// VisitsNew — clears the detail pane for a new visit record (defaults to
// today and no selections). The 顧客 popup is enabled only while the new record is
// unsaved; browsing an existing record disables it.

Form.isNew:=True
OBJECT SET ENABLED(*; "drpDCustomer"; True)

Form.d:=New object("id"; Null; "visitDate"; Current date; "productName"; ""; "size"; ""; "color"; ""; "price"; Null; "memo"; ""; "notes"; "")
Form.dPhoto:=Null
Form.dWeather.index:=-1
Form.dCategory.index:=-1
Form.dStaff.index:=-1
Form.dCustomer.index:=-1
