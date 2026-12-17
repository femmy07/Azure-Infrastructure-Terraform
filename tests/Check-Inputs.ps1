$ErrorActionPreference = 'Stop'
$work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -Path $work -ItemType Directory | Out-Null
try {
    Copy-Item "$PSScriptRoot/../variables.tf" "$work/variables.tf"
    Copy-Item "$PSScriptRoot/inputs.hcl.example" "$work/inputs.tftest.hcl"
    terraform "-chdir=$work" test
    if ($LASTEXITCODE -ne 0) { throw "Input tests failed" }
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
