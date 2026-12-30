# Use a disposable GitHub-hosted Windows runner. Scoop registers its shims on the user PATH.
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$IsWindows) {
    throw 'Run this check on a GitHub-hosted Windows runner.'
}
$target = switch ([Runtime.InteropServices.RuntimeInformation]::OSArchitecture) {
    'X64'   { 'amd64' }
    'Arm64' { 'arm64' }
    default { throw 'Unsupported Windows architecture' }
}
$arch = if ($target -eq 'amd64') { '64bit' } else { 'arm64' }
$root = Join-Path $env:RUNNER_TEMP 'scoop-check'
$env:SCOOP = Join-Path $root 'scoop'
$env:SCOOP_GLOBAL = Join-Path $root 'global'
$env:SCOOP_CACHE = Join-Path $root 'cache'
$env:XDG_CONFIG_HOME = Join-Path $root 'config'
$core = Join-Path $env:SCOOP 'apps/scoop/current'
$config = Join-Path $env:XDG_CONFIG_HOME 'scoop'
$shims = Join-Path $env:SCOOP 'shims'
$fixture = Join-Path $root 'fixture'
$null = New-Item -ItemType Directory -Path $root, $fixture, $config, $shims, "$env:SCOOP/buckets", (Split-Path $core -Parent)

# Pin Scoop v0.6.0 independently of the manifest under test.
$revision = 'e6aa3b366bdee8ed138c1e0f7b85192ebdd35d0f'
$zip = Join-Path $root 'scoop.zip'
Invoke-WebRequest "https://codeload.github.com/ScoopInstaller/Scoop/zip/$revision" -OutFile $zip
if ((Get-FileHash $zip).Hash -ne 'FA96B15950F3726D2C9A35493E192EEFE56D2EDDBA718E8121C32F7A19257A0A') {
    throw 'Scoop archive checksum mismatch'
}
Expand-Archive -LiteralPath $zip -DestinationPath $root
Copy-Item -LiteralPath "$root/Scoop-$revision" -Destination $core -Recurse
@{last_update = [DateTimeOffset]::Now.ToString('o')} | ConvertTo-Json | Set-Content "$config/config.json"
$scoop = Join-Path $core 'bin/scoop.ps1'
$app = 'runtimetriage-beta'
$path = Join-Path $env:GITHUB_WORKSPACE "bucket/$app.json"
if (!(Test-Json -Path $path -SchemaFile "$core/schema.json")) { throw 'Invalid Scoop manifest' }
$package = Get-Content $path -Raw | ConvertFrom-Json
$repo = ([uri](Get-Item $env:GITHUB_WORKSPACE).FullName).AbsoluteUri
& $scoop bucket add runtimetriage $repo
if ($LASTEXITCODE) { throw 'Bucket registration failed' }
& $scoop install -u "runtimetriage/$app"
if ($LASTEXITCODE) { throw 'Scoop install failed' }
$exe = "$env:SCOOP/apps/$app/current/runtimetriage.exe"
if ((Get-FileHash $exe).Hash -ne $package.architecture.$arch.hash) { throw 'Wrong installed binary' }
if ([Environment]::GetEnvironmentVariable('Path','User').Split(';') -notcontains $shims) {
    throw 'Scoop did not register the shim directory'
}
$env:Path = "$shims;$env:Path"
$version = runtimetriage version
if ($LASTEXITCODE -or !$version.StartsWith("runtimetriage $($package.version) (windows/$target,")) {
    throw 'Unexpected installed version or architecture'
}
Write-Output $version
Set-Content "$fixture/package.json" '{"engines":{"node":">=20 <23"}}'
Set-Content "$fixture/.nvmrc" '18'
$result = runtimetriage scan --path $fixture --summary --no-color
if ($LASTEXITCODE -ne 1 -or !($result -match 'ERROR\s+JS003')) { throw 'Expected JS003 and exit 1' }
& $scoop uninstall $app
if ($LASTEXITCODE -or (Test-Path "$env:SCOOP/apps/$app") -or (Test-Path "$shims/runtimetriage.*")) {
    throw 'Uninstall failed to remove the app or its shims'
}
& $scoop bucket rm runtimetriage
if ($LASTEXITCODE -or (Test-Path "$env:SCOOP/buckets/runtimetriage")) { throw 'Bucket removal failed' }
