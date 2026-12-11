<#
.SYNOPSIS
Saves an image from the Windows clipboard as a PNG.
.PARAMETER OutputPath
Destination file. Defaults to screenshot.png in the current directory.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$OutputPath = 'screenshot.png'
)

$ErrorActionPreference = 'Stop'
if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    throw 'Run this script with powershell.exe -STA or pwsh.exe -STA.'
}

$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
Add-Type -AssemblyName System.Windows.Forms
$image = [System.Windows.Forms.Clipboard]::GetImage()
if ($null -eq $image) {
    throw 'No image in the Windows clipboard.'
}

$png = [System.IO.MemoryStream]::new()
try {
    $image.Save($png, [System.Drawing.Imaging.ImageFormat]::Png)
    [System.IO.File]::WriteAllBytes($destination, $png.ToArray())
} finally {
    $png.Dispose()
    $image.Dispose()
}
