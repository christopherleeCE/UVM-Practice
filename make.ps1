param(
    [string]$asm_filename
)

Remove-Item *_d.txt -ErrorAction SilentlyContinue
Remove-Item *_i.txt -ErrorAction SilentlyContinue
Remove-Item *_l.txt -ErrorAction SilentlyContinue

$wslOut = (wsl bash -c "./assembler $asm_filename.s") -replace '\s', ''
if($wslOut -ne ""){
    Write-Host "Error: check assembler output" -ForegroundColor Red
    Write-Host $wslOut
    exit 1
}

# simulate_sv.ps1 returns an object with Errors / Warnings / Suppressed, pass it straight up
$result = .\simulate_sv.ps1 -filename top_cpu -asm_filename $asm_filename
return $result
