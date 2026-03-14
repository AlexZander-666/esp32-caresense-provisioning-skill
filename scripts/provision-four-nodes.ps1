param(
    [Parameter(Mandatory = $true)]
    [string]$CareSenseRoot,
    [Parameter(Mandatory = $true)]
    [string[]]$Ports,
    [Parameter(Mandatory = $true)]
    [string]$Ssid,
    [Parameter(Mandatory = $true)]
    [string]$Password,
    [Parameter(Mandatory = $true)]
    [string]$TargetIp,
    [int]$TargetPort = 5005,
    [int]$EdgeTier = 0,
    [switch]$DryRun,
    [switch]$Execute
)

. "$PSScriptRoot/common.ps1"

if ($DryRun -and $Execute) {
    throw "Use either -DryRun or -Execute, not both."
}

$expandedPorts = @()
foreach ($entry in $Ports) {
    $expandedPorts += ($entry -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
}

if ($expandedPorts.Count -ne 4) {
    throw "Provide exactly four ports for the four-node rollout."
}

$nodeSpecs = @(
    @{ NodeId = 1; TdmSlot = 0; Label = "N1-left-front" },
    @{ NodeId = 2; TdmSlot = 1; Label = "N2-right-front" },
    @{ NodeId = 3; TdmSlot = 2; Label = "N3-left-rear" },
    @{ NodeId = 4; TdmSlot = 3; Label = "N4-right-rear" }
)

for ($i = 0; $i -lt $nodeSpecs.Count; $i++) {
    $spec = $nodeSpecs[$i]
    Write-Output ("# {0} on {1}" -f $spec.Label, $expandedPorts[$i])
    $commandParts = Get-ProvisionCommandParts `
        -CareSenseRoot $CareSenseRoot `
        -Port $expandedPorts[$i] `
        -Ssid $Ssid `
        -Password $Password `
        -TargetIp $TargetIp `
        -TargetPort $TargetPort `
        -NodeId $spec.NodeId `
        -TdmSlot $spec.TdmSlot `
        -TdmTotal 4 `
        -EdgeTier $EdgeTier
    Invoke-OrPrintCommand -CommandParts $commandParts -Execute:$Execute
    if ($i -lt ($nodeSpecs.Count - 1)) {
        Write-Output ""
    }
}
