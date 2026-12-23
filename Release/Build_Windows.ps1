##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
##
##  Use of this source code is governed by a BSD-style license that can
##  be found in the License.html file in the root of the source tree.
##

Param([parameter(Mandatory=$true)][String]$arch)

$ErrorActionPreference = "Stop"

#-----------------------------------------------------------------------
# Setup
$release_directory = $PSScriptRoot

if ("${arch}" -ne "x64") {
    throw "Unsupported arch: ${arch} (only x64 is built)"
}

#-----------------------------------------------------------------------
# Build (the same build produces both the GUI and the CLI)
Push-Location -Path "${release_directory}\..\Project\BuildAllFromSource"
    & ".\build.ps1"
Pop-Location
