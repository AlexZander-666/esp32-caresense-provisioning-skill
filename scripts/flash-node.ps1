param(
    [Parameter(Mandatory = $true)]
    [string]$CareSenseRoot,
    [Parameter(Mandatory = $true)]
    [string]$Port,
    [int]$Baud = 460800,
    [switch]$DryRun,
    [switch]$Execute
)

. "$PSScriptRoot/common.ps1"

if ($DryRun -and $Execute) {
    throw "Use either -DryRun or -Execute, not both."
}

$commandParts = Get-FlashCommandParts -CareSenseRoot $CareSenseRoot -Port $Port -Baud $Baud
Invoke-OrPrintCommand -CommandParts $commandParts -Execute:$Execute
