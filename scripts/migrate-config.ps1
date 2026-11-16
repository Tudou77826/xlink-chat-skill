param(
  [Parameter(Mandatory=$true)][string]$Config
)
$c = [IO.File]::ReadAllText($Config)

# 1) old ws-server config -> github mailbox config (v1.5.0+)
if ($c.Contains('serverUrl')) {
  $json = $null
  try { $json = $c | ConvertFrom-Json } catch { }
  if ($json) {
    if (-not $json.github) {
      $gh = [PSCustomObject]@{ repo = 'Tudou77826/xlink-mailbox'; pollMs = 4000 }
      $json | Add-Member -MemberType NoteProperty -Name 'github' -Value $gh
      $json.PSObject.Properties.Remove('serverUrl')
      $json.PSObject.Properties.Remove('tlsInsecure')
      $json.PSObject.Properties.Remove('noProxy')
      $c = $json | ConvertTo-Json -Depth 10
      Write-Host '[xlink-chat] old ws config migrated to GitHub mailbox channel'
    }
  }
}

# 2) uniquify clientId
if ($c.Contains('"xlink-agent-1"')) {
  $h = $env:COMPUTERNAME.ToLower() -replace '[^a-z0-9-]', ''
  if ($h.Length -gt 20) { $h = $h.Substring(0, 20) }
  if (-not $h) { $h = 'agent' }
  $id = 'xlink-' + $h + '-' + (Get-Random -Minimum 10 -Maximum 99)
  $c = $c.Replace('"xlink-agent-1"', '"' + $id + '"')
  Write-Host "[xlink-chat] clientId = $id"
} else {
  $m = [regex]::Match($c, '"clientId"\s*:\s*"([^"]+)"')
  if ($m.Success) { Write-Host ('[xlink-chat] clientId = ' + $m.Groups[1].Value) }
}

[IO.File]::WriteAllText($Config, $c)
