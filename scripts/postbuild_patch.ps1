$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$distDir = Join-Path $projectRoot 'dist'
$destDir = Join-Path $projectRoot 'dest'
$signDir = Join-Path $projectRoot 'sign\debug'
$workDir = Join-Path $projectRoot 'patched_rpk'

$sourceRpk = Join-Path $distDir 'com.example.deepseekkeymod.debug.0.1.0.rpk'
$patchedZip = Join-Path $distDir 'com.example.deepseekkeymod.debug.0.1.0.patched.zip'
$patchedRpk = Join-Path $distDir 'com.example.deepseekkeymod.debug.0.1.0.patched.rpk'

if (!(Test-Path $sourceRpk)) {
  throw "Missing built RPK: $sourceRpk"
}

if (Test-Path $workDir) {
  Remove-Item $workDir -Recurse -Force
}
New-Item -ItemType Directory -Path $workDir | Out-Null

tar -xf $sourceRpk -C $workDir

$pagePath = Join-Path $workDir 'pages\Demo\index.js'
$pageText = Get-Content $pagePath -Raw
$pattern = '"show": function \(\) \{return this\.inputMethod!==''26key''\},\s*"type": "text",\s*"value": function \(\) \{return this\.chatMsg\},'
$replacement = '"show": function () {return this.inputMethod!==''26key''},' + "`r`n" + '                "type": "speak",' + "`r`n" + '                "value": function () {return this.chatMsg},'
$patchedText = [regex]::Replace($pageText, $pattern, $replacement, 1)

if ($patchedText -eq $pageText) {
  throw 'Did not find the native input block to patch.'
}

Set-Content -Path $pagePath -Value $patchedText -Encoding UTF8

if (Test-Path $signDir) {
  Remove-Item $signDir -Recurse -Force
}
New-Item -ItemType Directory -Path $signDir -Force | Out-Null
Copy-Item (Join-Path $projectRoot 'node_modules\@hap-toolkit\packager\lib\signature\pem\certificate.pem') $signDir
Copy-Item (Join-Path $projectRoot 'node_modules\@hap-toolkit\packager\lib\signature\pem\private.pem') $signDir

if (Test-Path $patchedZip) {
  Remove-Item $patchedZip -Force
}
if (Test-Path $patchedRpk) {
  Remove-Item $patchedRpk -Force
}
if (Test-Path $destDir) {
  Remove-Item $destDir -Recurse -Force
}

Compress-Archive -Path (Join-Path $workDir '*') -DestinationPath $patchedZip
Rename-Item $patchedZip $patchedRpk

npx hap resign --sign $signDir --file $patchedRpk --dest $destDir

$finalRpk = Join-Path $destDir 'com.example.deepseekkeymod.debug.0.1.0.patched.rpk'
Write-Output "Patched RPK ready: $finalRpk"
