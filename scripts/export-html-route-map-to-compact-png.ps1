param(
    [Parameter(Mandatory = $true)]
    [string]$HtmlPath,

    [Parameter(Mandatory = $false)]
    [string]$OutputPath,

    [Parameter(Mandatory = $false)]
    [int]$ViewportWidth = 1600,

    [Parameter(Mandatory = $false)]
    [int]$ViewportHeight = 1900,

    [Parameter(Mandatory = $false)]
    [int]$Threshold = 10,

    [Parameter(Mandatory = $false)]
    [int]$PadX = 28,

    [Parameter(Mandatory = $false)]
    [int]$PadTop = 22,

    [Parameter(Mandatory = $false)]
    [int]$PadBottom = 34
)

$ErrorActionPreference = "Stop"

function Resolve-ChromeLikeBrowser {
    $candidates = @(
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
        "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
    )

    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -Path $candidate)) {
            return $candidate
        }
    }

    throw "Chrome or Edge was not found. Install Chrome/Edge or export the HTML manually."
}

function Get-AsciiTopicName {
    param([string]$Name)

    $chars = foreach ($ch in $Name.ToCharArray()) {
        if ([int][char]$ch -le 127 -and "$ch" -match "[A-Za-z0-9._-]") {
            "$ch"
        } else {
            "_"
        }
    }

    $ascii = (-join $chars) -replace "_+", "_"
    $ascii = $ascii.Trim("_")
    if (-not $ascii) { $ascii = "route_map" }
    return $ascii
}

$htmlItem = Get-Item -Path $HtmlPath
$htmlFullPath = $htmlItem.FullName

if (-not $OutputPath) {
    $stem = [System.IO.Path]::GetFileNameWithoutExtension($htmlItem.Name)
    $asciiStem = Get-AsciiTopicName -Name $stem
    $OutputPath = Join-Path $htmlItem.DirectoryName "$asciiStem`_compact.png"
}

$outputFullPath = [System.IO.Path]::GetFullPath($OutputPath)
$outputDir = [System.IO.Path]::GetDirectoryName($outputFullPath)
if (-not (Test-Path -Path $outputDir)) {
    New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
}

$tempPath = Join-Path $outputDir ("_route_map_render_" + [System.Guid]::NewGuid().ToString("N") + ".png")
$browser = Resolve-ChromeLikeBrowser
$fileUri = "file:///" + ($htmlFullPath -replace "\\", "/")

$browserArgs = @(
    "--headless=new",
    "--disable-gpu",
    "--hide-scrollbars",
    "--force-device-scale-factor=1",
    "--window-size=$ViewportWidth,$ViewportHeight",
    "--screenshot=$tempPath",
    $fileUri
)

& $browser @browserArgs | Out-Null

if (-not (Test-Path -Path $tempPath)) {
    throw "Browser did not create screenshot: $tempPath"
}

Add-Type -AssemblyName System.Drawing

$bitmap = [System.Drawing.Bitmap]::FromFile($tempPath)
try {
    $bg = $bitmap.GetPixel(0, 0)
    $minX = $bitmap.Width
    $minY = $bitmap.Height
    $maxX = -1
    $maxY = -1

    for ($y = 0; $y -lt $bitmap.Height; $y++) {
        for ($x = 0; $x -lt $bitmap.Width; $x++) {
            $p = $bitmap.GetPixel($x, $y)
            $delta = [Math]::Abs($p.R - $bg.R) + [Math]::Abs($p.G - $bg.G) + [Math]::Abs($p.B - $bg.B)
            if ($delta -gt $Threshold) {
                if ($x -lt $minX) { $minX = $x }
                if ($y -lt $minY) { $minY = $y }
                if ($x -gt $maxX) { $maxX = $x }
                if ($y -gt $maxY) { $maxY = $y }
            }
        }
    }

    if ($maxX -lt 0 -or $maxY -lt 0) {
        throw "No non-background content detected in screenshot."
    }

    $cropX = [Math]::Max(0, $minX - $PadX)
    $cropY = [Math]::Max(0, $minY - $PadTop)
    $cropRight = [Math]::Min($bitmap.Width - 1, $maxX + $PadX)
    $cropBottom = [Math]::Min($bitmap.Height - 1, $maxY + $PadBottom)
    $cropWidth = $cropRight - $cropX + 1
    $cropHeight = $cropBottom - $cropY + 1

    $rect = New-Object System.Drawing.Rectangle($cropX, $cropY, $cropWidth, $cropHeight)
    $cropped = $bitmap.Clone($rect, $bitmap.PixelFormat)
    try {
        $cropped.Save($outputFullPath, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $cropped.Dispose()
    }
}
finally {
    $bitmap.Dispose()
}

if (Test-Path -Path $tempPath) {
    Remove-Item -Path $tempPath -Force
}

$outItem = Get-Item -Path $outputFullPath
$verify = [System.Drawing.Image]::FromFile($outputFullPath)
try {
    [pscustomobject]@{
        OutputPath = $outItem.FullName
        Width = $verify.Width
        Height = $verify.Height
        SizeBytes = $outItem.Length
    }
}
finally {
    $verify.Dispose()
}
