# ╔═══════════════════════════════════════════════════════════════════════════════╗
# ║                                 SYSTEM SERVICES STATUS                        ║
# ╚═══════════════════════════════════════════════════════════════════════════════╝

chcp 65001 > $null
$Host.UI.RawUI.WindowTitle = "System Services Status Check"
$Host.UI.RawUI.ForegroundColor = "Green"
$Host.UI.RawUI.BackgroundColor = "Black"
Clear-Host

Write-Host ""
Write-Host "╔═══════════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                                 SYSTEM SERVICES STATUS                        ║" -ForegroundColor Green
Write-Host "╚═══════════════════════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

$services = @('DPS','PcaSvc','Sysmain','Eventlog','Dnscache','DusmSvc','CDPSvc','Diagtrack')

foreach ($s in $services) {
    try {
        $svc = Get-Service -Name $s -ErrorAction Stop
        if ($svc.Status -eq 'Running') {
            $wmi = Get-CimInstance Win32_Service -Filter "Name='$s'"
            if ($wmi.ProcessId -ne 0) {
                $proc = Get-Process -Id $wmi.ProcessId -ErrorAction SilentlyContinue
                if ($proc) {
                    $start = $proc.StartTime.ToString('dd.MM.yyyy HH:mm:ss')
                    Write-Host ("[Good] {0,-12}  │  running   │  Started at: {1}" -f $s, $start) -ForegroundColor Green
                } else {
                    Write-Host ("[WARNING] {0,-12}  │  running   │  No start time found" -f $s) -ForegroundColor Yellow
                }
            } else {
                Write-Host ("[WARNING] {0,-12}  │  running   │  No PID found" -f $s) -ForegroundColor Yellow
            }
        } else {
            Write-Host ("[Severe] {0,-12}  │  not running" -f $s) -ForegroundColor Red
        }
    } catch {
        Write-Host ("[ERROR] Service {0} could not be retrieved" -f $s) -ForegroundColor Red
    }
    Write-Host "───────────────────────────────────────────────────────────────────────────────"
}

Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════════════════════════"
Write-Host "Service check completed." -ForegroundColor Cyan
Write-Host ""

try {
    $exp = Get-Process -Name explorer -ErrorAction Stop
    $startExp = $exp.StartTime.ToString('dd.MM.yyyy HH:mm:ss')
    Write-Host ("Explorer.exe started at: {0}" -f $startExp) -ForegroundColor Magenta
} catch {
    Write-Host "Explorer.exe not found." -ForegroundColor Red
}

Write-Host ""
pause
