param(
  [Parameter(Mandatory=$true)][string]$Config,
  [Parameter(Mandatory=$true)][string]$DefaultUrl
)
$c = [IO.File]::ReadAllText($Config)

# 1) old address migration
if ($c.Contains('ws://39.108.107.148:8765')) {
  $c = $c.Replace('ws://39.108.107.148:8765', $DefaultUrl)
  Write-Host '[xlink-chat] old server address migrated to wss 443 channel'
}

# 2) ensure tlsInsecure + noProxy when using the wss channel
if ($c.Contains('xlink-ws') -and -not $c.Contains('tlsInsecure')) {
  $c = $c -replace '("serverUrl"\s*:\s*"[^"]+")', ('$1,' + "`r`n" + '  "tlsInsecure": true')
  Write-Host '[xlink-chat] tlsInsecure added'
}
if ($c.Contains('xlink-ws') -and -not $c.Contains('noProxy')) {
  $c = $c -replace '("tlsInsecure"\s*:\s*true)', ('$1,' + "`r`n" + '  "noProxy": true')
  Write-Host '[xlink-chat] noProxy added (bypass system proxy)'
}

# 3) uniquify clientId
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
