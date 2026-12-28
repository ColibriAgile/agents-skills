# Lista os erros e avisos que os serviços do Colibri gravaram num intervalo. Read-only.
# Aceita as datas dos .logc (dd-MM-yyyy) e dos .logx (yyyy-MM-dd). Uma linha sem data pertence à entrada anterior.
#
# Mensagens iguais, fora thread, contadores e ids, viram 1 linha com a contagem. Com -Base, uma mensagem que já ocorria entre
# -Base e -BaseFim é ruído do ambiente: ela sai da lista e entra só na contagem do resumo. O período da base
# precisa terminar antes da primeira ação dos testes; senão, um erro causado pelos testes vira ruído.
#
# Saída: "<arquivo>:<linha>: [<n>x] <texto>" e, no fim, 1 resumo por arquivo.
# Código de saída: 0 = leitura feita, com ou sem achados; 1 = parâmetro ou pasta inválida.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][datetime]$Inicio,
    [datetime]$Fim = (Get-Date),
    [datetime]$Base,
    [datetime]$BaseFim,
    [Parameter(Mandatory)][string[]]$Pasta,
    [string]$Padrao = '^[^|]*\|[^|]*\|(?:[^|]*\|)?\s*(ERRO|ERROR|FATAL|CRITICAL|WARN|WARNING)\s*\||^\s*[\w.]+Exception\b',
    [string]$Raiz = 'C:/Sistema Colibri/logs',
    [int]$Maximo = 60,
    [int]$Largura = 400
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Sair-ComErro([string]$Mensagem) {
    [Console]::Error.WriteLine($Mensagem)
    exit 1
}

if ($Fim -lt $Inicio) { Sair-ComErro "-Fim ($Fim) é anterior a -Inicio ($Inicio)." }

if ([bool]$Base -ne [bool]$BaseFim) { Sair-ComErro 'Use -Base e -BaseFim juntos.' }
if ($Base -and ($BaseFim -le $Base -or $BaseFim -gt $Inicio)) { Sair-ComErro 'A ordem precisa ser -Base < -BaseFim <= -Inicio.' }

# "pwsh -File" entrega "a,b" como 1 texto só.
$pastas = @($Pasta | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })

foreach ($p in $pastas) {
    if (-not (Test-Path -LiteralPath (Join-Path $Raiz $p) -PathType Container)) {
        $nomes = (Get-ChildItem -LiteralPath $Raiz -Directory -ErrorAction Ignore).Name -join ', '
        Sair-ComErro "Pasta de log não encontrada: '$p' em $Raiz. Pastas: $nomes"
    }
}

$opcoes = [System.Text.RegularExpressions.RegexOptions]'IgnoreCase, Compiled'
$achado = [regex]::new($Padrao, $opcoes)
$data = [regex]::new('^(\d{4}-\d\d-\d\d|\d\d-\d\d-\d{4}) (\d\d:\d\d:\d\d)(?:[.,]\d+)?', 'Compiled')
$segredo = [regex]::new('((?:api_?key|senha|password|token|secret|authorization)"?\s*[=:]\s*"?(?:Basic |Bearer )?)[^\s"&|,;]+', $opcoes)
$documento = [regex]::new('\b\d{3}\.\d{3}\.\d{3}-\d\d\b|\b\d\d\.\d{3}\.\d{3}/\d{4}-\d\d\b', 'Compiled')
# Números de 3 e 4 dígitos ficam: podem ser um status HTTP ou um código de rejeição.
$numeros = [regex]::new('(?<=\|)\s*\d+\s*(?=\|)|\d{5,}|\b\d{1,2}\b', 'Compiled')
$formatos = [string[]]('yyyy-MM-dd HH:mm:ss', 'dd-MM-yyyy HH:mm:ss')
$cultura = [cultureinfo]::InvariantCulture

# O log tem precisão de segundo nesta leitura: o intervalo inclui o segundo inicial inteiro.
$de = $Inicio.AddTicks(-($Inicio.Ticks % [timespan]::TicksPerSecond))
$lerDesde = if ($Base) { $Base } else { $de }
$ruido = [System.Collections.Generic.HashSet[string]]::new()
$grupos = [ordered]@{}
$resumo = @()

function Converter-Data([string]$Texto) {
    [datetime]::ParseExact($Texto.Substring(0, 19), $formatos, $cultura, 'None')
}

# O Windows atrasa o LastWriteTime de um arquivo aberto: a data confiável é a da última entrada do arquivo.
function Obter-UltimaEntrada([System.IO.FileInfo]$Arquivo) {
    $fluxo = [System.IO.FileStream]::new($Arquivo.FullName, 'Open', 'Read', 'ReadWrite, Delete')

    try {
        [void]$fluxo.Seek([Math]::Max(0, $fluxo.Length - 256KB), 'Begin')
        $texto = [System.IO.StreamReader]::new($fluxo).ReadToEnd()
    }
    finally { $fluxo.Dispose() }

    $datas = $dataNoTexto.Matches($texto)
    if ($datas.Count) { Converter-Data $datas[$datas.Count - 1].Value } else { [datetime]::MaxValue }
}

$dataNoTexto = [regex]::new($data.ToString(), 'Compiled, Multiline')

foreach ($p in $pastas) {
    $arquivos = @(Get-ChildItem -LiteralPath (Join-Path $Raiz $p) -File |
        Where-Object { $_.Extension -in '.logc', '.logx', '.log' -and $_.Length -gt 0 -and (Obter-UltimaEntrada $_) -ge $lerDesde })

    if (-not $arquivos) { $resumo += "${p}: nenhuma entrada no intervalo" }

    foreach ($arquivo in $arquivos) {
        $fluxo = [System.IO.FileStream]::new($arquivo.FullName, 'Open', 'Read', 'ReadWrite, Delete')
        $leitor = [System.IO.StreamReader]::new($fluxo)
        $numero = 0; $entradas = 0; $achados = 0; $dentro = $false; $antes = $false
        $ultimaData = ''

        try {
            while ($null -ne ($linha = $leitor.ReadLine())) {
                $numero++
                $m = $data.Match($linha)

                if ($m.Success) {
                    # Muitas linhas têm o mesmo segundo: converte a data só quando ela muda.
                    $segundo = $m.Value.Substring(0, 19)

                    if ($segundo -ne $ultimaData) {
                        $ultimaData = $segundo
                        $quando = Converter-Data $segundo
                        $dentro = $quando -ge $de -and $quando -le $Fim
                        $antes = $Base -and $quando -ge $Base -and $quando -lt $BaseFim
                    }

                    if ($dentro) { $entradas++ }
                }

                if (($dentro -or $antes) -and $achado.IsMatch($linha)) {
                    $chave = $p + '|' + $numeros.Replace($data.Replace($linha, ''), '#')

                    if ($antes) { [void]$ruido.Add($chave) }
                    if (-not $dentro) { continue }

                    $achados++

                    if ($grupos.Contains($chave)) { $grupos[$chave].Vezes++; continue }

                    $texto = $documento.Replace($segredo.Replace($linha, '$1***'), '***')
                    if ($texto.Length -gt $Largura) { $texto = $texto.Substring(0, $Largura) + '…' }
                    $grupos[$chave] = [PSCustomObject]@{ Chave = $chave; Onde = "$p/$($arquivo.Name):$numero"; Texto = $texto; Vezes = 1 }
                }
            }
        }
        finally { $leitor.Dispose() }

        $resumo += "$p/$($arquivo.Name): $entradas entradas no intervalo, $achados achados"
    }
}

$novos = @($grupos.Values | Where-Object { -not $ruido.Contains($_.Chave) })
$conhecidos = @($grupos.Values | Where-Object { $ruido.Contains($_.Chave) })

$novos | Select-Object -First $Maximo | ForEach-Object { "$($_.Onde): [$($_.Vezes)x] $($_.Texto)" }

if ($novos.Count -gt $Maximo) { Write-Output "… mais $($novos.Count - $Maximo) mensagens. Reduza o intervalo ou use -Padrao." }
Write-Output '--- resumo'
$resumo | Write-Output
Write-Output "$($novos.Count) mensagens novas, $($conhecidos.Count) que já ocorriam na base"
exit 0
