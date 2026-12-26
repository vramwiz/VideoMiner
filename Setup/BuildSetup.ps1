param(
  [string]$FfmpegDir = (Join-Path $PSScriptRoot '..\ffmpeg-8.1.1-full_build-shared'),
  [string]$IsccPath
)

$ErrorActionPreference = 'Stop'

if (-not $IsccPath) {
  $IsccPath = @(
    (Get-Command ISCC.exe -CommandType Application -ErrorAction SilentlyContinue).Source
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe"
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
  ) | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
}

if (-not $IsccPath -or -not (Test-Path -LiteralPath $IsccPath -PathType Leaf)) {
  throw 'ISCC.exe was not found. Install Inno Setup 6 or pass -IsccPath.'
}

$releaseExe = Join-Path $PSScriptRoot '..\Win64\Release\VideoMiner.exe'
if (-not (Test-Path -LiteralPath $releaseExe -PathType Leaf)) {
  throw 'Win64\Release\VideoMiner.exe was not found. Build VideoMiner for Win64 Release first.'
}

$ffmpegRoot = Get-Item -LiteralPath $FfmpegDir
if (-not $ffmpegRoot.PSIsContainer) {
  throw '-FfmpegDir must point to the extracted FFmpeg distribution folder.'
}

$projectDir = (Get-Item -LiteralPath (Join-Path $PSScriptRoot '..')).FullName
$outputDir = New-Item -ItemType Directory -Path (Join-Path $PSScriptRoot 'Output') -Force
$stagingDir = New-Item -ItemType Directory -Path (Join-Path $outputDir.FullName ([guid]::NewGuid().ToString('N')))

try {
  $setupScript = Join-Path $PSScriptRoot 'Setup.iss'
  $compilerArgs = "/O$($stagingDir.FullName)", "/DFfmpegDir=$($ffmpegRoot.FullName)", $setupScript
  & (Get-Item -LiteralPath $IsccPath).FullName @compilerArgs
  if ($LASTEXITCODE -ne 0) {
    throw "Inno Setup compilation failed (exit code $LASTEXITCODE)."
  }

  $setupExe = Join-Path $stagingDir.FullName 'VideoMiner_Setup.exe'
  Compress-Archive -LiteralPath $setupExe -DestinationPath (Join-Path $stagingDir.FullName 'VideoMiner_Setup.zip')

  $portableDir = Join-Path $stagingDir.FullName 'Portable'
  $portableFfmpegDocs = Join-Path $portableDir 'Licenses\FFmpeg'
  New-Item -ItemType Directory -Path $portableFfmpegDocs -Force | Out-Null
  $dlls = 'avcodec-62.dll', 'avfilter-11.dll', 'avformat-62.dll', 'avutil-60.dll', 'swresample-6.dll', 'swscale-9.dll'
  $dllPaths = $dlls | ForEach-Object { Join-Path $ffmpegRoot.FullName "bin\$_" }
  $portableFiles = @($releaseExe, (Join-Path $projectDir 'README.md'), (Join-Path $projectDir 'LICENSE')) + $dllPaths
  Copy-Item -LiteralPath $portableFiles -Destination $portableDir
  $ffmpegDocs = 'LICENSE', 'README.txt' | ForEach-Object { Join-Path $ffmpegRoot.FullName $_ }
  Copy-Item -LiteralPath $ffmpegDocs -Destination $portableFfmpegDocs
  $portableEntries = Get-ChildItem -LiteralPath $portableDir | Select-Object -ExpandProperty FullName
  Compress-Archive -LiteralPath $portableEntries -DestinationPath (Join-Path $stagingDir.FullName 'VideoMiner_Portable.zip')

  foreach ($assetName in 'VideoMiner_Setup.exe', 'VideoMiner_Setup.zip', 'VideoMiner_Portable.zip') {
    $assetOutput = Join-Path $outputDir.FullName $assetName
    Move-Item -LiteralPath (Join-Path $stagingDir.FullName $assetName) -Destination $assetOutput -Force
    Write-Output $assetOutput
  }
}
finally {
  if ($stagingDir.Parent.FullName -eq $outputDir.FullName) {
    Remove-Item -LiteralPath $stagingDir.FullName -Recurse -Force
  }
}
