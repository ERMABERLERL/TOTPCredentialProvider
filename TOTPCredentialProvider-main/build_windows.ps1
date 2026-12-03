$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$solution = Join-Path $root 'TOTPCredentialProvider.sln'
$artifactDir = Join-Path $root 'artifacts'

if (-not (Test-Path $solution)) {
    throw "Solution not found: $solution"
}

# Locate the Visual Studio 2022 MSBuild installation.
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path $vswhere)) {
    throw 'vswhere.exe was not found. Install Visual Studio 2022 with the Desktop development with C++ workload.'
}
$msbuild = & $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1
if (-not $msbuild -or -not (Test-Path $msbuild)) {
    throw 'MSBuild was not found. Install Visual Studio 2022 with the Desktop development with C++ workload.'
}

Write-Host "Using MSBuild: $msbuild"
& $msbuild $solution /m /t:Rebuild /p:Configuration=Release /p:Platform=x64 /p:WindowsTargetPlatformVersion=10.0 /verbosity:minimal
if ($LASTEXITCODE -ne 0) {
    throw "MSBuild failed with exit code $LASTEXITCODE"
}

New-Item -ItemType Directory -Force -Path $artifactDir | Out-Null
$expected = @(
    @{ Name = 'TOTPSetup.exe'; Candidates = @('Setup\x64\Release\TOTPSetup.exe', 'x64\Release\TOTPSetup.exe') },
    @{ Name = 'TOTPCredentialProvider.dll'; Candidates = @('CredentialProvider\x64\Release\TOTPCredentialProvider.dll', 'x64\Release\TOTPCredentialProvider.dll') },
    @{ Name = 'TOTPCredentialProviderFilter.dll'; Candidates = @('CredentialProviderFilter\x64\Release\TOTPCredentialProviderFilter.dll', 'x64\Release\TOTPCredentialProviderFilter.dll') }
)

foreach ($item in $expected) {
    $found = $null
    foreach ($candidate in $item.Candidates) {
        $path = Join-Path $root $candidate
        if (Test-Path $path) { $found = $path; break }
    }
    if (-not $found) {
        # Fall back to a recursive search but require exactly one matching output.
        $matches = @(Get-ChildItem -Path $root -Filter $item.Name -File -Recurse | Where-Object { $_.FullName -notlike '*\artifacts\*' })
        if ($matches.Count -eq 1) { $found = $matches[0].FullName }
    }
    if (-not $found) { throw "Build output not found or ambiguous: $($item.Name)" }
    Copy-Item -LiteralPath $found -Destination (Join-Path $artifactDir $item.Name) -Force
}

@'
Build configuration: Release | x64
Compiler: Visual Studio 2022 (v143)
Targets: TOTPSetup.exe, TOTPCredentialProvider.dll, TOTPCredentialProviderFilter.dll
'@ | Set-Content -Path (Join-Path $artifactDir 'BUILD-INFO.txt') -Encoding UTF8

Write-Host "Build succeeded. Artifacts are in: $artifactDir"
Get-ChildItem $artifactDir | Format-Table Name, Length
