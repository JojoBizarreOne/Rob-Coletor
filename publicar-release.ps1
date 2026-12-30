# Depois de gerar: junta os arquivos numa pasta e abre no navegador a pagina de release nova do
# GitHub ja preenchida. So falta arrastar os arquivos e publicar. Nao envia nada sozinho.
# A descricao vem de notas-da-versao.txt (1a linha "app versao", depois o texto, bloco separado por linha vazia).
param([Parameter(Mandatory)][string]$App, [Parameter(Mandatory)][string]$Versao, [switch]$SoMostrar)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8   # acentos do git
$apps = @{
    'automaton' = @{ Repo = 'Rob-Coletor'; Tag = 'v'; Titulo = 'Lupus Automaton'
        Arquivos = @{ 'Robos-MCI-Setup.exe' = 'montagem\apps\robos-desktop\dist\Robos-MCI-Setup.exe'
            'Robos-MCI-Setup.exe.blockmap' = 'montagem\apps\robos-desktop\dist\Robos-MCI-Setup.exe.blockmap'
            'latest.yml' = 'montagem\apps\robos-desktop\dist\latest.yml'
            'Robos-MCI.apk' = 'montagem\apps\robos-android\android\app\build\outputs\apk\release\app-release.apk' } }
}
$a = $apps[$App]
if (-not $a) { throw "App desconhecido: $App" }
$tag = $a.Tag + $Versao

# Pasta so com o que deve ser arrastado, com os nomes que os links de download esperam.
$saida = Join-Path $PSScriptRoot "para-publicar\$App"
if (Test-Path $saida) { Remove-Item $saida -Recurse -Force }
New-Item -ItemType Directory -Force $saida | Out-Null
foreach ($nome in $a.Arquivos.Keys) {
    $origem = Join-Path $PSScriptRoot $a.Arquivos[$nome]
    if (-not (Test-Path $origem)) { Write-Host "AVISO: nao achei $origem" -ForegroundColor Yellow; continue }
    $destino = Join-Path $saida $nome
    if (Test-Path $origem -PathType Container) { Compress-Archive -Path (Join-Path $origem '*') -DestinationPath $destino -Force }
    else { Copy-Item $origem $destino -Force }
}

# Descricao: o bloco "app versao" das notas; sem ele, os titulos das mudancas desde a release anterior.
$notas = ''
$arquivoNotas = Join-Path $PSScriptRoot 'notas-da-versao.txt'
if (Test-Path $arquivoNotas) {
    $texto = (Get-Content $arquivoNotas -Raw -Encoding UTF8) -replace "`r", ''
    foreach ($bloco in ($texto -split "`n\s*`n")) {
        $linhas = $bloco.Trim() -split "`n"
        if ($linhas[0].Trim() -eq "$App $Versao") { $notas = ($linhas | Select-Object -Skip 1) -join "`n" }
    }
}
$ErrorActionPreference = 'Continue'   # o git escreve avisos na saida de erro
git -C $PSScriptRoot fetch --quiet --tags 2>$null
$tags = @(git -C $PSScriptRoot tag --list "$($a.Tag)*" --sort=-v:refname)
if (-not $notas) {
    $anterior = $tags | Where-Object { $_ -ne $tag } | Select-Object -First 1
    $faixa = if ($anterior) { "$anterior..HEAD" } else { '-5' }
    $notas = (git -C $PSScriptRoot -c i18n.logOutputEncoding=utf-8 log $faixa --no-merges --format='- %s' | Select-Object -First 10) -join "`n"
}
if ($notas.Length -gt 1500) { $notas = $notas.Substring(0, 1500) }

$base = "https://github.com/JojoBizarreOne/$($a.Repo)/releases"
if ($tags -contains $tag) {
    Write-Host ""
    Write-Host "A versao $Versao ja tem release no GitHub. Para publicar outra, o numero da versao precisa subir." -ForegroundColor Yellow
    $url = "$base/tag/$tag"
} else {
    $url = "$base/new?tag=$tag&target=main&title=" + [uri]::EscapeDataString("$($a.Titulo) $Versao") + '&body=' + [uri]::EscapeDataString($notas)
}

Write-Host ""
Write-Host "Arraste para a pagina os arquivos desta pasta e clique em Publish release:"
Get-ChildItem $saida | ForEach-Object { Write-Host "  $($_.Name)" }
if ($SoMostrar) { Write-Host $url; exit 0 }
Start-Process $url
Start-Process explorer.exe "`"$saida`""
