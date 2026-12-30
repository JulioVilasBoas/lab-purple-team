# Acrescenta a coleta do evento 10 (LSASS) ao Sysmon da pt-win. Executar como administrador.
# Uso: aplicar-processaccess.ps1 -Config <sysmonconfig-export.xml> [-Saida <arquivo>] [-SomenteGerar]
param(
    [Parameter(Mandatory)][string]$Config,
    [string]$Saida = (Join-Path ([IO.Path]::GetTempPath()) 'sysmonconfig-lab.xml'),
    [switch]$SomenteGerar
)
$ErrorActionPreference = 'Stop'

$xml = New-Object Xml.XmlDocument
$xml.PreserveWhitespace = $true
$xml.Load((Resolve-Path -LiteralPath $Config).ProviderPath)
$blocos = New-Object Xml.XmlDocument
$blocos.Load((Join-Path $PSScriptRoot 'processaccess-lsass.xml'))

$atuais = @($xml.SelectNodes('/Sysmon/EventFiltering/RuleGroup[ProcessAccess]'))
if ($atuais.Count -ne 1 -or $atuais[0].SelectNodes('ProcessAccess/*').Count -ne 0) {
    throw 'O bloco ProcessAccess nao esta vazio como na configuracao SwiftOnSecurity. Nada foi alterado.'
}
$pai = $atuais[0].ParentNode
foreach ($grupo in $blocos.SelectNodes('/Blocos/RuleGroup')) {
    [void]$pai.InsertBefore($xml.ImportNode($grupo, $true), $atuais[0])
}
[void]$pai.RemoveChild($atuais[0])
$xml.Save($Saida)
Write-Output "Configuracao gerada em $Saida"

if (-not $SomenteGerar) {
    $servico = Get-Service -Name 'Sysmon64', 'Sysmon' -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $servico) { throw 'Servico do Sysmon nao encontrado.' }
    & (Join-Path $env:SystemRoot "$($servico.Name).exe") -c $Saida
    if ($LASTEXITCODE -ne 0) { throw "O Sysmon recusou a configuracao (codigo $LASTEXITCODE)." }
}
