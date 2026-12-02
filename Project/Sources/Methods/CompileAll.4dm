// CompileAll — compiled-mode type check for the whole project.
// tool4d-lsp-stdio validate/check-syntax are interpreter-grade and pass code
// that only the compiler rejects (4dlsp SKILL.md "Compiled-mode errors the
// LSP does not catch"); Compile project runs the real type checker headless.
// Gate on the COMPILE OK / COMPILE FAILED marker, never on the exit code.
//
// Driver: the FULL 4D binary (tool4d aborts the method on the compiler's
// intercepted MESSAGE dialog even with MESSAGES OFF):
//   4D --project <proj> --startup-method=CompileAll --data <data> --skip-onstartup
// Takes a few minutes; poll /tmp/app0130/compile-status.json for the result.
// QUIT 4D does not close the app in this context — the driver must kill the
// 4D process after reading the status file (it holds the data file open).

MESSAGES OFF  // Compile project shows a progress dialog; tool4d intercepts it and aborts the method

var $status : Object
$status:=Compile project()

// Write the raw status first: even if the error shape differs from what we
// parse below, the CLI driver still gets the verdict.
var $outFile : 4D.File
$outFile:=File("/tmp/app0130/compile-status.json")
$outFile.setText(JSON Stringify($status; *))

var $log : Text
If ($status.success)
	$log:="COMPILE OK\n"
Else
	$log:="COMPILE FAILED\n"
	var $errs : Collection
	$errs:=$status.errors
	If ($errs#Null)
		var $err : Object
		For each ($err; $errs)
			// The error objects' property set varies (no .file for project
			// methods); dump each object verbatim instead of field access.
			$log:=$log+JSON Stringify($err)+"\n"
		End for each
	End if
End if

LOG EVENT(Into system standard outputs; $log)

// When driven by the full 4D binary (--startup-method), close the app.
If (Application info().mode=1)  // 1 = 4D desktop (not tool4d)
	QUIT 4D
End if
