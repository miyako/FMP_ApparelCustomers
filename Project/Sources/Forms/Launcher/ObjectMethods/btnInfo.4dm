// btnInfo — sample data summary.

If (FORM Event.code=On Clicked)
	ALERT("顧客: "+String(ds.Customers.all().length)+" 件\n来店履歴: "+String(ds.Purchases.all().length)+" 件\n\nデータは FileMaker サンプル (app0130) から移植しました。")
End if
