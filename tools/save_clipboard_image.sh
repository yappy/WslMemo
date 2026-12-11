#!/bin/bash

set -euo pipefail

usage() {
    printf 'Usage: %s [output.png]\n' "${0##*/}"
}

if [[ ${1-} == -h || ${1-} == --help ]]; then
    usage
    exit 0
fi

if (( $# > 1 )) || [[ ${1-default} == '' ]]; then
    usage >&2
    exit 2
fi

output=${1-screenshot.png}
temp_file=$(mktemp -- "$(dirname -- "$output")/.clipboard-image.XXXXXXXX")
trap 'rm -f -- "$temp_file"' EXIT

# PowerShell expands its own variables.
# shellcheck disable=SC2016
powershell.exe -NoProfile -STA -Command '
    $ErrorActionPreference = "Stop"
    Add-Type -AssemblyName System.Windows.Forms
    $image = [System.Windows.Forms.Clipboard]::GetImage()
    if ($null -eq $image) {
        [Console]::Error.WriteLine("No image in the Windows clipboard.")
        exit 1
    }

    $png = [System.IO.MemoryStream]::new()
    try {
        $image.Save($png, [System.Drawing.Imaging.ImageFormat]::Png)
        $png.Position = 0
        $stdout = [Console]::OpenStandardOutput()
        $png.CopyTo($stdout)
        $stdout.Flush()
    } finally {
        $png.Dispose()
        $image.Dispose()
    }
' > "$temp_file"

if [[ ! -s $temp_file ]]; then
    printf 'PowerShell returned no PNG data.\n' >&2
    exit 1
fi

mv -fT -- "$temp_file" "$output"
