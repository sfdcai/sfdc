<#
.SYNOPSIS
    Keeps Windows awake, like Zhorn sfdc.
.EXAMPLE
    .\sfdc.ps1
    .\sfdc.ps1 -Minutes 90
    .\sfdc.ps1 -Seconds 30 -KeepDisplayOn
#>
[CmdletBinding()]
param(
    [int]$Seconds = 59,
    [double]$Minutes = 0,
    [switch]$KeepDisplayOn
)

$sig = @'
[DllImport("kernel32.dll", SetLastError = true)]
public static extern uint SetThreadExecutionState(uint esFlags);
'@
$power = Add-Type -MemberDefinition $sig -Name Power -Namespace sfdc -PassThru

# Decimal literals: PS 5.1 parses 0x80000000 as a negative Int32, which won't cast to UInt32
$ES_CONTINUOUS       = [uint32]2147483648
$ES_SYSTEM_REQUIRED  = [uint32]1
$ES_DISPLAY_REQUIRED = [uint32]2

$flags = $ES_CONTINUOUS -bor $ES_SYSTEM_REQUIRED
if ($KeepDisplayOn) { $flags = $flags -bor $ES_DISPLAY_REQUIRED }

$shell = New-Object -ComObject WScript.Shell
$deadline = if ($Minutes -gt 0) { (Get-Date).AddMinutes($Minutes) } else { [datetime]::MaxValue }

Write-Host "sfdc active (F15 every ${Seconds}s). Press Ctrl+C to stop." -ForegroundColor Green
if ($Minutes -gt 0) { Write-Host "Will stop at $($deadline.ToString('HH:mm:ss'))" -ForegroundColor Green }

try {
    while ((Get-Date) -lt $deadline) {
        [void]$power::SetThreadExecutionState($flags)
        # F15 is unmapped in practice, so it registers as activity without side effects
        $shell.SendKeys('{F15}')
        Start-Sleep -Seconds $Seconds
    }
}
finally {
    [void]$power::SetThreadExecutionState($ES_CONTINUOUS)
    Write-Host "`nsfdc stopped - normal sleep settings restored." -ForegroundColor Yellow
}
