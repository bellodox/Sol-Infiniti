# Process-local bootstrap; no global installation, registry changes, or administrator access.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$runtime = Join-Path $root '.local-node'
$node = $null
if (Test-Path -LiteralPath (Join-Path $runtime 'node.exe') -PathType Leaf) {
    $node = Join-Path $runtime 'node.exe'
} else {
    $installed = Get-Command node.exe -ErrorAction SilentlyContinue
    if ($installed) {
        $candidate = & $installed.Source --version
        if ($LASTEXITCODE -eq 0 -and $candidate -match '^v(22|24)\.') { $node = $installed.Source }
    }
}
if (-not $node) {
    if (Test-Path -LiteralPath $runtime) { throw 'Unrecognized .local-node folder. Move it aside manually.' }
    $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    if ($arch -ne 'AMD64') { throw 'Portable bootstrap targets Windows x64. Install supported Node.js 22/24 manually for other platforms.' }
    $stage = Join-Path $root ('node-download-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $stage | Out-Null
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $ProgressPreference = 'SilentlyContinue'
        Write-Host 'Downloading official portable Node.js 22 LTS (Windows x64)...'
        $sums = (Invoke-WebRequest -UseBasicParsing -Uri 'https://nodejs.org/dist/latest-v22.x/SHASUMS256.txt').Content
        $m = [regex]::Match($sums,'(?m)^([a-f0-9]{64})[ \t]+(node-v(22\.\d+\.\d+)-win-x64\.zip)\r?$')
        if (-not $m.Success) { throw 'Official Node.js checksum list did not contain Windows x64 archive.' }
        $want = $m.Groups[1].Value; $file = $m.Groups[2].Value; $version = $m.Groups[3].Value
        $archive = Join-Path $stage $file
        Invoke-WebRequest -UseBasicParsing -Uri ('https://nodejs.org/dist/v'+$version+'/'+$file) -OutFile $archive
        if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant() -ne $want) { throw 'Node archive checksum mismatch.' }
        Expand-Archive -LiteralPath $archive -DestinationPath $stage
        $folder = Join-Path $stage ($file.Substring(0,$file.Length-4))
        if (-not (Test-Path -LiteralPath (Join-Path $folder 'node.exe') -PathType Leaf)) { throw 'Invalid portable Node archive.' }
        Move-Item -LiteralPath $folder -Destination $runtime
        $node = Join-Path $runtime 'node.exe'
    } finally { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue }
}
$version = & $node --version
if ($LASTEXITCODE -ne 0 -or $version -notmatch '^v(22|24)\.') { throw 'Node.js 22 or 24 required.' }
$env:Path = (Split-Path -Parent $node) + ';' + $env:Path
Write-Host ('Using Node '+$version)
& $node (Join-Path $root 'start-local.mjs') @args
exit $LASTEXITCODE
