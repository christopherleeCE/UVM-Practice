$testsToDo = 1..12
# $testsToDo = 12
$tests   = $testsToDo | ForEach-Object {"gold$_"}
$results = [ordered]@{}
$report = ""
$failed = $false

foreach ($test in $tests){
    $results[$test] = .\make.ps1 -asm_filename $test
    
    $tmp = "[E, W, S] = [$($results[$test].Errors), $($results[$test].Warnings), $($results[$test].Suppressed)]"
    $report += "$($test): $($tmp)`n"
    Write-Host $tmp -ForegroundColor Cyan

    if(($results[$test].Errors -ne 0) -or ($results[$test].Warnings -ne 0)){
        $failed = $true
        Write-Host "Error or Warning found, press enter to continue..." -ForegroundColor Red -NoNewLine
        Read-Host

    }

    if($test -ne $tests[-1]){ #if last test, different dialog
        Write-Host "$test done: running next test..." -ForegroundColor Blue -NoNewLine
    }else{
        Write-Host "$test done: End of tests..." -ForegroundColor Blue
    }
}

Write-Host "Summary Report..." -ForegroundColor Magenta
if($failed){
    Write-Host $report -ForegroundColor Red
}else{
    Write-Host $report -ForegroundColor Green
}

