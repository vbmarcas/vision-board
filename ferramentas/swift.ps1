# Roda o Swift no Windows com o ambiente certo.
# Uso (na pasta do pacote):  powershell -File ..\ferramentas\swift.ps1 test
# Carrega o PATH e o SDKROOT gravados pelo instalador e o ambiente do Visual Studio Build Tools (link.exe).
$ErrorActionPreference = "Stop"
$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
$env:SDKROOT = [Environment]::GetEnvironmentVariable("SDKROOT","User")
$vs = "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools"
$env:Path = "C:\Program Files (x86)\Microsoft Visual Studio\Installer;" + $env:Path
$cwd = Get-Location
# Arquivos temporários do Swift ficam dentro do projeto (uma só exceção no antivírus cobre tudo).
$tmp = Join-Path $PSScriptRoot "..\.tmp"
New-Item -ItemType Directory -Force $tmp | Out-Null
$env:TMP = (Resolve-Path $tmp).Path; $env:TEMP = $env:TMP
Import-Module "$vs\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath $vs -SkipAutomaticLocation -DevCmdArguments "-arch=x64 -host_arch=x64" | Out-Null
Set-Location $cwd
& swift @args
exit $LASTEXITCODE
