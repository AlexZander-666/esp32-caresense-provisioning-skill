Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Assert-PathExists {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,
        [Parameter(Mandatory = $true)]
        [string]$Message
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        throw $Message
    }
}

function Normalize-CommandPath {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    return ($Path -replace "\\", "/")
}

function Quote-Arg {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Value
    )

    if ($Value -match '[\s"]') {
        return '"' + ($Value -replace '"', '\"') + '"'
    }

    return $Value
}

function Join-Command {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Parts
    )

    return (($Parts | ForEach-Object { Quote-Arg $_ }) -join " ")
}

function Get-CareSensePaths {
    param(
        [Parameter(Mandatory = $true)]
        [string]$CareSenseRoot
    )

    $root = (Resolve-Path $CareSenseRoot).Path
    $firmwareRoot = Join-Path $root "firmware/esp32-csi-node"
    $buildRoot = Join-Path $firmwareRoot "build"
    $provisionScript = Join-Path $firmwareRoot "provision.py"
    $flashArgs = Join-Path $buildRoot "flash_args"

    Assert-PathExists -Path $firmwareRoot -Message "CareSense firmware root not found: $firmwareRoot"
    Assert-PathExists -Path $provisionScript -Message "Provision script not found: $provisionScript"

    return @{
        Root = $root
        FirmwareRoot = $firmwareRoot
        BuildRoot = $buildRoot
        ProvisionScript = $provisionScript
        FlashArgs = $flashArgs
    }
}

function Get-RepoRelativeDisplayPath {
    param(
        [Parameter(Mandatory = $true)]
        [string]$BaseRoot,
        [Parameter(Mandatory = $true)]
        [string]$TargetPath
    )

    $baseUri = [System.Uri]((Resolve-Path $BaseRoot).Path.TrimEnd('\') + '\')
    $targetUri = [System.Uri](Resolve-Path $TargetPath).Path
    $relative = $baseUri.MakeRelativeUri($targetUri).ToString()
    return $relative
}

function Invoke-OrPrintCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$CommandParts,
        [switch]$Execute
    )

    $commandText = Join-Command -Parts $CommandParts
    Write-Output $commandText

    if ($Execute) {
        $exe = $CommandParts[0]
        $args = @()
        if ($CommandParts.Length -gt 1) {
            $args = $CommandParts[1..($CommandParts.Length - 1)]
        }
        & $exe @args
    }
}

function Get-FlashCommandParts {
    param(
        [Parameter(Mandatory = $true)]
        [string]$CareSenseRoot,
        [Parameter(Mandatory = $true)]
        [string]$Port,
        [int]$Baud = 460800
    )

    $paths = Get-CareSensePaths -CareSenseRoot $CareSenseRoot
    Assert-PathExists -Path $paths.FlashArgs -Message "flash_args not found: $($paths.FlashArgs)"

    $lines = Get-Content -LiteralPath $paths.FlashArgs | Where-Object { $_.Trim() -ne "" }
    if ($lines.Count -lt 2) {
        throw "flash_args is incomplete: $($paths.FlashArgs)"
    }

    $flagParts = $lines[0].Trim().Split(' ', [System.StringSplitOptions]::RemoveEmptyEntries)
    $commandParts = @(
        "py", "-m", "esptool",
        "--chip", "esp32s3",
        "--port", $Port,
        "--baud", "$Baud",
        "write_flash"
    ) + $flagParts

    foreach ($line in $lines[1..($lines.Count - 1)]) {
        $pieces = $line.Trim().Split(' ', [System.StringSplitOptions]::RemoveEmptyEntries)
        if ($pieces.Count -ne 2) {
            throw "Unexpected flash_args line: $line"
        }

        $offset = $pieces[0]
        $binPath = Join-Path $paths.BuildRoot $pieces[1]
        Assert-PathExists -Path $binPath -Message "Missing flash binary: $binPath"

        $displayPath = Get-RepoRelativeDisplayPath -BaseRoot $paths.Root -TargetPath $binPath
        $commandParts += @($offset, (Normalize-CommandPath -Path $displayPath))
    }

    return $commandParts
}

function Get-ProvisionCommandParts {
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
        [Parameter(Mandatory = $true)]
        [int]$TargetPort,
        [Parameter(Mandatory = $true)]
        [int]$NodeId,
        [int]$TdmSlot,
        [int]$TdmTotal,
        [int]$EdgeTier = 0
    )

    $paths = Get-CareSensePaths -CareSenseRoot $CareSenseRoot
    $displayProvision = Get-RepoRelativeDisplayPath -BaseRoot $paths.Root -TargetPath $paths.ProvisionScript

    $commandParts = @(
        "py",
        (Normalize-CommandPath -Path $displayProvision),
        "--port", $Port,
        "--ssid", $Ssid,
        "--password", $Password,
        "--target-ip", $TargetIp,
        "--target-port", "$TargetPort",
        "--node-id", "$NodeId"
    )

    $hasTdmSlot = $PSBoundParameters.ContainsKey("TdmSlot")
    $hasTdmTotal = $PSBoundParameters.ContainsKey("TdmTotal")
    if ($hasTdmSlot -ne $hasTdmTotal) {
        throw "TdmSlot and TdmTotal must be provided together."
    }

    if ($hasTdmSlot) {
        $commandParts += @("--tdm-slot", "$TdmSlot", "--tdm-total", "$TdmTotal")
    }

    $commandParts += @("--edge-tier", "$EdgeTier")
    return $commandParts
}
