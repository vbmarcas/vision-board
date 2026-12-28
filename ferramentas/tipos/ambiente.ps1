# Grava em JSON o ambiente que o Swift precisa no Windows (uma vez; conferir.py reaproveita e não paga a espera a cada chamada).
param([string]$Saida)
$ErrorActionPreference = "Stop"
$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
$env:SDKROOT = [Environment]::GetEnvironmentVariable("SDKROOT","User")
$vs = "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools"
$env:Path = "C:\Program Files (x86)\Microsoft Visual Studio\Installer;" + $env:Path
Import-Module "$vs\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath $vs -SkipAutomaticLocation -DevCmdArguments "-arch=x64 -host_arch=x64" | Out-Null
$t = @{}; Get-ChildItem env: | ForEach-Object { $t[$_.Name] = $_.Value }
[IO.File]::WriteAllText($Saida, ($t | ConvertTo-Json))
