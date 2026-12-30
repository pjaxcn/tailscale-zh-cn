param(
    [Parameter(Mandatory=$true)][string]$MapJson,
    [Parameter(Mandatory=$true)][string]$OutResw,
    [string]$Prefix = "tsgui/Resources/",
    [switch]$KeysAreFull
)
$ErrorActionPreference = "Stop"
$map = Get-Content $MapJson -Raw -Encoding UTF8 | ConvertFrom-Json
$dir = Split-Path $OutResw -Parent
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
$doc = New-Object System.Xml.XmlDocument
$decl = $doc.CreateXmlDeclaration("1.0", "utf-8", $null)
$doc.AppendChild($decl) | Out-Null
$root = $doc.CreateElement("root")
$doc.AppendChild($root) | Out-Null
function AddHeader([string]$name, [string]$value) {
    $h = $doc.CreateElement("resheader")
    $h.SetAttribute("name", $name)
    $v = $doc.CreateElement("value")
    $v.InnerText = $value
    $h.AppendChild($v) | Out-Null
    $root.AppendChild($h) | Out-Null
}
AddHeader "resmimetype" "text/microsoft-resx"
AddHeader "version" "2.0"
AddHeader "reader" "System.Resources.ResXResourceReader, System.Windows.Forms, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089"
AddHeader "writer" "System.Resources.ResXResourceWriter, System.Windows.Forms, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089"
foreach ($p in $map.PSObject.Properties) {
    $key = $p.Name
    if (-not $KeysAreFull) {
        if (-not $key.StartsWith($Prefix)) { throw "Key without prefix: $key" }
        $key = $key.Substring($Prefix.Length)
    }
    $d = $doc.CreateElement("data")
    $d.SetAttribute("name", $key)
    $d.SetAttribute("xml:space", "preserve")
    $val = $doc.CreateElement("value")
    $val.InnerText = [string]$p.Value
    $d.AppendChild($val) | Out-Null
    $root.AppendChild($d) | Out-Null
}
$settings = New-Object System.Xml.XmlWriterSettings
$settings.Encoding = New-Object System.Text.UTF8Encoding($false)
$settings.Indent = $true
$w = [System.Xml.XmlWriter]::Create($OutResw, $settings)
$doc.Save($w)
$w.Close()
Write-Output "wrote $OutResw ($($map.PSObject.Properties.Name.Count) entries)"
