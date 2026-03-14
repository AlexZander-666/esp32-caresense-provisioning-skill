param(
    [Parameter(Mandatory = $true)]
    [string]$CareSenseRoot,
    [Parameter(Mandatory = $true)]
    [string]$Port,
    [Parameter(Mandatory = $true)]
    [string]$Ssid,
    [Parameter(Mandatory = $true)]
    [string]$Password,
    [Parameter(Mandatory = $true)]
    [string]$TargetIp,
    [int]$TargetPort = 5005,
    [Parameter(Mandatory = $true)]
    [int]$NodeId,
    [int]$TdmSlot,
    [int]$TdmTotal,
    [int]$EdgeTier = 0,
    [switch]$DryRun,
    [switch]$Execute
)

. "$PSScriptRoot/common.ps1"

if ($DryRun -and $Execute) {
    throw "Use either -DryRun or -Execute, not both."
}

$params = @{
    CareSenseRoot = $CareSenseRoot
    Port = $Port
    Ssid = $Ssid
    Password = $Password
    TargetIp = $TargetIp
    TargetPort = $TargetPort
    NodeId = $NodeId
    EdgeTier = $EdgeTier
}

if ($PSBoundParameters.ContainsKey("TdmSlot")) {
    $params.TdmSlot = $TdmSlot
    $params.TdmTotal = $TdmTotal
}

$commandParts = Get-ProvisionCommandParts @params
Invoke-OrPrintCommand -CommandParts $commandParts -Execute:$Execute
