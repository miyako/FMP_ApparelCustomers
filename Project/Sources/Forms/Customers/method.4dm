// 顧客管理 form method — list-detail screen.

If (FORM Event.code=On Load)
	SeedData
	Form.search:=""
	Form.customerRows:=CustomersListRows("")
	Form.selectedRow:=Null
	Form.d:=New object("id"; Null; "customerNo"; Null; "name"; ""; "nameKana"; ""; "postalCode"; ""; "address"; ""; "birthDate"; Null; "notes"; "")
	Form.isMale:=False
	Form.isFemale:=False
	Form.visitRows:=New collection()
	If (Form.customerRows.length>0)
		Form.selectedRow:=Form.customerRows[0]
		CustomersLoadDetail(Form.customerRows[0].ID)
	End if
End if
