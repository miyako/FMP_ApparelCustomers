// FmUUIDDigits — reproduces the FileMaker FK rule observed in app0130:
// 購入.顧客外部キー = the related customer's UUID with every hex letter
// [A-F] (and the dashes) stripped, digits only. E.g.
// "CBF9579B-CB11-43BD-813A-CE65A5238713" → "95791143813655238713".

#DECLARE($uuid : Text) -> $digits : Text

var $i : Integer
var $ch : Text
$digits:=""
For ($i; 1; Length($uuid))
	$ch:=Substring($uuid; $i; 1)
	If (($ch>="0") & ($ch<="9"))
		$digits:=$digits+$ch
	End if
End for
