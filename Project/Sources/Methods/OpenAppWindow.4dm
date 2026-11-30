// OpenAppWindow — opens a browser form as a second non-blocking window in the
// hub's process, or brings the existing window of the same title to the front
// (4dstartup skill, "Hub Start Screen").

#DECLARE($formName : Text; $title : Text)

var $window; $left; $top; $right; $bottom : Integer

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
var $i : Integer
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)=$title)
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return
	End if
End for

$window:=Open form window($formName; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG($formName; New object; *)
