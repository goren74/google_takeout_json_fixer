#.\rename_gtakeout_json.ps1 -TargetDirectory "C:\Google\takeout\Albums"
# Get all files in the current directory and subdirectories
Param (
  [Parameter(Mandatory = $true)]
  [string]$TargetDirectory
)

$logPath = Join-Path "." "export.log"
if (Test-Path $logPath) {
  Remove-Item $logPath
}

# Get all directories (including the target directory itself)
$directories = @($TargetDirectory) + (Get-ChildItem -Path $TargetDirectory -Recurse -Directory).FullName

foreach ($directory in $directories) {
  # Get files only in the current directory (not recursive)
  $files = Get-ChildItem -Path $directory -File
  

  # get all json files, get corresponding image/video files, rename json files
  foreach ($imageFile in $files | Where-Object { $_.Extension -ne '.json' }) {
    $escapedBaseName = [regex]::Escape($imageFile.BaseName)
    $jsonFile = $files | Where-Object { $_.Name -match $escapedBaseName + '\..*$' -and $_.Extension -eq '.json' } | Select-Object -First 1
      
    if ($jsonFile) {
      $newName = "$($imageFile.Name).json"
      $newPath = Join-Path $jsonFile.DirectoryName $newName

      if ($jsonFile.FullName -ne $newPath) {
        Add-Content -Path $logPath -Value "Renaming: $($jsonFile.FullName) -> $newName"
        try {  
          Rename-Item -LiteralPath $jsonFile.FullName -NewName $newName -Force -ErrorAction Stop
        }
        catch {
          Add-Content -Path $logPath -Value "Error $($_.Exception.Message)"
          Write-Host "Error renaming $($jsonFile.FullName): $_" 
        }
      }
    } else {
      Add-Content -Path $logPath -Value "No json file found for file $($imageFile.FullName)"
      Write-Host "No json file found for file $($imageFile.FullName)"
    }
  }
}

Write-Host "Renaming complete!"