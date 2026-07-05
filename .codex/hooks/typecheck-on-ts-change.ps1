$ErrorActionPreference = "Stop"

$payload = [Console]::In.ReadToEnd()
$changedPaths = New-Object System.Collections.Generic.List[string]

function Add-StringPaths {
  param([object]$Value)

  if ($null -eq $Value) {
    return
  }

  if ($Value -is [string]) {
    if ($Value -match '\.tsx?$') {
      $changedPaths.Add($Value)
    }
    return
  }

  if ($Value -is [System.Collections.IDictionary]) {
    foreach ($item in $Value.Values) {
      Add-StringPaths $item
    }
    return
  }

  if ($Value -is [System.Collections.IEnumerable]) {
    foreach ($item in $Value) {
      Add-StringPaths $item
    }
    return
  }

  foreach ($property in $Value.PSObject.Properties) {
    Add-StringPaths $property.Value
  }
}

if (-not [string]::IsNullOrWhiteSpace($payload)) {
  try {
    Add-StringPaths ($payload | ConvertFrom-Json -Depth 100)
  }
  catch {
    foreach ($match in [regex]::Matches($payload, '[^"''\s]+\.tsx?')) {
      $changedPaths.Add($match.Value)
    }
  }
}

if ($changedPaths.Count -eq 0) {
  try {
    $gitPaths = git diff --name-only HEAD 2>$null
    foreach ($path in $gitPaths) {
      if ($path -match '\.tsx?$') {
        $changedPaths.Add($path)
      }
    }
  }
  catch {
    # If Codex did not pass file details and Git is unavailable, skip cleanly.
  }
}

if ($changedPaths.Count -eq 0) {
  exit 0
}

$npm = "npm"
$programFilesNpm = Join-Path $env:ProgramFiles "nodejs\npm.cmd"
if (Test-Path $programFilesNpm) {
  $npm = $programFilesNpm
}

Write-Host "TypeScript change detected; running npm run typecheck."
& $npm run typecheck
exit $LASTEXITCODE
