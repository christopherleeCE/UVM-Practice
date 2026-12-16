#Call from 'Modules' directory using ../Scripts/simulate_sv.ps1

param(
    [switch]$help,
    [string]$filename,
    [string]$asm_filename,
    [int]$time = 100000000
)

$timer = [System.Diagnostics.Stopwatch]::StartNew()

$vsimArgs = ""
$vlogArgs = ""

if($asm_filename -ne ""){
    $vsimArgs += "+FILE=$asm_filename "
    $vlogArgs += "+define+GOLD_FILE=\x22${asm_filename}.vh\x22" #\x22 gets interpreted by the tlc as quotes, this is just a way to get excape quotes inside the ps string
}else{
    Write-Host "Enter asm_filename" -ForegroundColor Red
    exit 1
}


if ($Help) {
    # You can put your usage message here
    Write-Output "
    -help:              shows this dialog
    -time <INTEGER>     sets the runtime of the questia simulation to be <INTEGER> micro seconds, default is 2us
    -filename          required, give the filename of the top file, excluding the .sv, for example... ..\simulate_sv.ps1 top_verichip4
    -asm_filename           required, give the filename of asm file, again no file extension
    "
    exit 0
}

# if(($filename -eq "") -or ($asm_filename -eq "")){
#     Write-Host "Error: pleas give filename like seen in -help" -ForegroundColor Red
#     exit 1
# }

#suppress +acc warning
$do = @"
vlog -suppress vlog-13233 *.sv $vlogArgs;
vsim -suppress vopt-10908 -voptargs=+acc work.$filename $vsimArgs;
run ${time}us; quit -f
"@

vsim -c -l sim.log -do $do

Write-Host "`n`ngrep 'bad'" -ForegroundColor Magenta -NoNewline
Select-String -Path sim.log -Pattern "bad" | Out-String | Write-Host -ForegroundColor Red
Write-Host "`n`ngrep 'error'" -ForegroundColor Magenta -NoNewline
Select-String -Path sim.log -Pattern "error" | Out-String | Write-Host -ForegroundColor Cyan
Write-Host "grep 'warning'" -ForegroundColor Magenta -NoNewline
Select-String -Path sim.log -Pattern "warning" | Out-String | Write-Host -ForegroundColor Cyan

# ---- count errors / warnings / suppressed from the log ----
$log = Get-Content sim.log -Raw

$errCount  = 0
$warnCount = 0
$suppCount = 0
foreach ($m in [regex]::Matches($log, 'Errors:\s*(\d+),\s*Warnings:\s*(\d+)(?:,\s*Suppressed Warnings:\s*(\d+))?')) {
    $errCount  += [int]$m.Groups[1].Value
    $warnCount += [int]$m.Groups[2].Value
    if ($m.Groups[3].Success) { $suppCount += [int]$m.Groups[3].Value }
}

$timer.Stop()
Write-Host ("Total runtime: {0}" -f $timer.Elapsed)

# the ONLY thing that goes to the output stream -> this is the return value
[pscustomobject]@{
    Errors     = $errCount
    Warnings   = $warnCount
    Suppressed = $suppCount
}