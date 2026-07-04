function Show-Usage {
    Write-Host @'
Usage: ./sts2.ps1 <command> <modName> [character]

Commands:
  extract <mod>             Extract the Workshop PCK and create a work copy
  merge <mod> <character>   Add missing English card descriptions to Japanese JSON
  patch <mod> <character>   Patch the edited Japanese card JSON into the Workshop PCK
  build <mod> <character>   Run merge, then patch
  restore <mod>             Restore the original Workshop PCK from backup
  list <mod>                List character directories in work
  stats <mod>               Show card localization coverage
'@
}

function Assert-CharacterArgument {
    param([string] $Character, [string] $Command)
    if ([string]::IsNullOrWhiteSpace($Character)) {
        throw "Character is required. Example: ./sts2.ps1 $Command Downfall Hermit"
    }
}

function Assert-FileExists {
    param([string] $Path, [string] $Description = 'File')
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "$Description not found: $Path"
    }
}

function Ensure-Directory {
    param([string] $Path)
    $null = New-Item -ItemType Directory -Path $Path -Force
}

function Read-JsonHashtable {
    param([string] $Path)
    Assert-FileExists -Path $Path -Description 'JSON file'
    return Get-Content -LiteralPath $Path -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
}

function Write-JsonHashtable {
    param([System.Collections.IDictionary] $Data, [string] $Path)
    $json = $Data | ConvertTo-Json -Depth 100
    Set-Content -LiteralPath $Path -Value $json -Encoding utf8NoBOM
}

function Invoke-Gdre {
    param([hashtable] $Context, [string[]] $Arguments)
    Assert-FileExists -Path $Context.GdreExe -Description 'GDRE executable'
    Write-Host "Running GDRE Tools..."
    # GDRE is a Windows GUI-subsystem executable even in headless mode. The call
    # operator can return before it finishes, so explicitly wait for the process.
    $process = Start-Process -FilePath $Context.GdreExe -ArgumentList $Arguments -Wait -PassThru -NoNewWindow
    if ($process.ExitCode -ne 0) {
        throw "GDRE Tools failed with exit code $($process.ExitCode)."
    }
}
