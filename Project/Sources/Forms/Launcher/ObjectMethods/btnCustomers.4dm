// btnCustomers — opens the 顧客管理 browser as a second non-blocking window
// in the hub's process (4dstartup "Hub Start Screen": no Accept action on
// hub tiles, the hub stays open).

If (FORM Event.code=On Clicked)
	OpenAppWindow("Customers"; "顧客管理")
End if
