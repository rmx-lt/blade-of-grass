# Test of tools/device-ca/device-ca.ps1 with a throwaway root. wiki Device-CA.
# Uses -RootPassFile, which is test-only. Everything is in one temporary
# directory, which it deletes at the end. It never reads the real CA directory.
$ErrorActionPreference = 'Stop'

$cmd = Get-Command openssl -ErrorAction SilentlyContinue
$openssl = if ($cmd) { $cmd.Source } else { 'C:\Program Files\Git\usr\bin\openssl.exe' }
if (-not (Test-Path -LiteralPath $openssl)) { throw "openssl not found: $openssl" }

$tool = Join-Path $PSScriptRoot 'device-ca.ps1'
$pwsh = (Get-Command pwsh).Source
$work = Join-Path ([IO.Path]::GetTempPath()) ('rmx device-ca test ' + [guid]::NewGuid().ToString('n'))
$serverSubject = '/CN=RMX Server Issuing CA'

function Invoke-Tool([string[]]$ArgumentList) {
    # The null input ends a prompt at once instead of waiting for a person.
    $script:toolOutput = ($null | & $pwsh -NoProfile -NonInteractive -File $tool @ArgumentList 2>&1 | Out-String)
    Write-Host $script:toolOutput
    return $LASTEXITCODE
}

# A stand-in for Read-Host types the passphrase, because the real one needs a console.
function Invoke-TypedTool([string]$Arguments) {
    $script:toolOutput = (& $pwsh -NoProfile -Command "function global:Read-Host { ConvertTo-SecureString '$passphrase' -AsPlainText -Force }; & '$tool' $Arguments" 2>&1 | Out-String)
    Write-Host $script:toolOutput
    return $LASTEXITCODE
}

function Invoke-OpenSsl {
    $text = & $openssl @args 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { throw "openssl $($args[0]) failed: $text" }
    return $text
}

function Assert-True([bool]$Condition, [string]$What) {
    if (-not $Condition) { throw "FAILED: $What" }
    Write-Host "ok: $What"
}

function New-Request([string]$Name, [string]$Subject, [string[]]$KeyOptions = @('EC', '-pkeyopt', 'ec_paramgen_curve:P-256'), [string[]]$More = @('-sha256')) {
    $key = Join-Path $work "$Name.key"
    $path = Join-Path $work "$Name.csr.pem"
    Invoke-OpenSsl genpkey -algorithm @KeyOptions -out $key | Out-Null
    Invoke-OpenSsl req -new -key $key -subj $Subject @More -out $path | Out-Null
    return $path
}

try {
    New-Item -ItemType Directory -Path $work | Out-Null
    $ca = Join-Path $work 'ca'
    $out = Join-Path $work 'out'
    $cert = Join-Path $out 'rmx-server-issuing.pem'
    $passphrase = 'throwaway-root-passphrase'
    $pass = Join-Path $work 'pass.txt'
    $wrong = Join-Path $work 'wrong.txt'
    [IO.File]::WriteAllText($pass, $passphrase)
    [IO.File]::WriteAllText($wrong, 'not-the-passphrase')
    $signArgs = @('-CaDir', $ca, '-OutDir', $out, '-RootPassFile', $pass)

    Assert-True ((Invoke-Tool @('init', '-CaDir', $ca, '-RootPassFile', $pass)) -eq 0) 'init makes a root'
    Assert-True ((Get-Content -LiteralPath (Join-Path $ca 'private\root.key.pem') -TotalCount 1) -match 'ENCRYPTED PRIVATE KEY') 'the root key is encrypted'
    $before = Get-ChildItem -LiteralPath $ca -Recurse -File | Get-FileHash | ForEach-Object { "$($_.Path) $($_.Hash)" }
    Assert-True ($before.Count -eq 2) 'the CA directory holds only the root key and the root certificate'
    Assert-True ((Invoke-Tool @('init', '-CaDir', $ca, '-RootPassFile', $pass)) -ne 0) 'init does not overwrite a root'
    Assert-True ((Invoke-Tool @('init', '-CaDir', (Join-Path $PSScriptRoot 'ca'), '-RootPassFile', $pass)) -ne 0) 'a CA directory in the repo is refused'

    $good = New-Request 'server' $serverSubject
    Assert-True ((Invoke-Tool (@('sign-server', $good) + $signArgs)) -eq 0) 'sign-server signs the request of the server'
    foreach ($shown in @('CN=RMX Server Issuing CA', 'ECDSA P-256', 'CN=RMX Device Root CA', 'Valid until')) {
        Assert-True ($toolOutput.Contains($shown)) "the output shows '$shown'"
    }
    $text = Invoke-OpenSsl x509 -in $cert -noout -text
    Assert-True ($text -match 'Basic Constraints: critical\s+CA:TRUE, pathlen:0\s') 'path length 0'
    Assert-True ($text -match 'Key Usage: critical\s+Certificate Sign, CRL Sign\s') 'key usage'
    Assert-True ($text -match 'Subject Key Identifier' -and $text -match 'Authority Key Identifier') 'key identifiers'
    Assert-True ((Invoke-OpenSsl x509 -in $cert -noout -pubkey) -eq (Invoke-OpenSsl req -in $good -noout -pubkey)) 'the key is the one of the request'

    # The chain with a mower: the root trusts what the server signs, and not a CA below the server.
    $serverKey = Join-Path $work 'server.key'
    $ext = Join-Path $work 'ext.cnf'
    [IO.File]::WriteAllText($ext, "[leaf]`nbasicConstraints=critical,CA:FALSE`nextendedKeyUsage=clientAuth`n[ca]`nbasicConstraints=critical,CA:TRUE`n")
    $mower = New-Request 'mower-01' '/CN=mower-01'
    foreach ($kind in @('leaf', 'ca')) {
        Invoke-OpenSsl x509 -req -in $mower -CA $cert -CAkey $serverKey -set_serial 0x10 -days 30 -extfile $ext -extensions $kind -out (Join-Path $work "$kind.pem") | Out-Null
    }
    $rootCert = Join-Path $ca 'root.pem'
    Invoke-OpenSsl verify -purpose sslclient -CAfile $rootCert -untrusted $cert (Join-Path $work 'leaf.pem') | Out-Null
    Write-Host 'ok: a mower certificate from the server verifies up to the root'
    Invoke-OpenSsl x509 -req -in $mower -CA (Join-Path $work 'ca.pem') -CAkey (Join-Path $work 'mower-01.key') -set_serial 0x11 -days 30 -extfile $ext -extensions leaf -out (Join-Path $work 'below.pem') | Out-Null
    $both = Join-Path $work 'both.pem'
    [IO.File]::WriteAllText($both, [IO.File]::ReadAllText($cert) + [IO.File]::ReadAllText((Join-Path $work 'ca.pem')))
    & $openssl verify -CAfile $rootCert -untrusted $both (Join-Path $work 'below.pem') *> $null
    Assert-True ($LASTEXITCODE -ne 0) 'a CA below the server is not accepted'

    $first = Invoke-OpenSsl x509 -in $cert -noout -ext subjectKeyIdentifier
    Assert-True ((Invoke-Tool (@('sign-server', $good, '-ServerDays', '20') + $signArgs)) -eq 0) 'the same request can be signed again'
    Assert-True ((Invoke-OpenSsl x509 -in $cert -noout -ext subjectKeyIdentifier) -eq $first) 'a renewal keeps the subjectKeyIdentifier'

    # Every refusal: exit code, reason, and no certificate.
    Remove-Item -LiteralPath $cert
    $forged = Join-Path $work 'forged.csr.pem'
    $der = [Convert]::FromBase64String(([IO.File]::ReadAllText($good) -replace '-----[A-Z ]+-----|\s', ''))
    $der[$der.Length - 1] = $der[$der.Length - 1] -bxor 1
    [IO.File]::WriteAllText($forged, "-----BEGIN CERTIFICATE REQUEST-----`n$([Convert]::ToBase64String($der, 'InsertLineBreaks'))`n-----END CERTIFICATE REQUEST-----`n")
    $two = Join-Path $work 'two.csr.pem'
    [IO.File]::WriteAllText($two, [IO.File]::ReadAllText($good) * 2)
    $refused = @(
        @('a mower', $mower, 'the subject is'),
        @('another part in the subject', (New-Request 'more' "$serverSubject/O=x"), 'the subject is'),
        @('a longer name', (New-Request 'longer' "${serverSubject}2"), 'the subject is'),
        @('the name of the old CA', (New-Request 'old' '/CN=RMX Device Issuing CA'), 'the subject is'),
        @('an RSA key', (New-Request 'rsa' $serverSubject @('RSA', '-pkeyopt', 'rsa_keygen_bits:2048')), 'ECDSA P-256'),
        @('a P-384 key', (New-Request 'p384' $serverSubject @('EC', '-pkeyopt', 'ec_paramgen_curve:P-384')), 'ECDSA P-256'),
        @('a SHA-512 signature', (New-Request 'sha512' $serverSubject -More @('-sha512')), 'SHA-256'),
        @('requested extensions', (New-Request 'ext' $serverSubject -More @('-sha256', '-addext', 'subjectAltName=DNS:x')), 'extensions'),
        @('a wrong signature', $forged, 'signature is wrong'),
        @('two requests', $two, 'one certificate request'),
        @('a certificate', $rootCert, 'one certificate request')
    )
    foreach ($case in $refused) {
        $code = Invoke-Tool (@('sign-server', $case[1]) + $signArgs)
        Assert-True ($code -ne 0 -and $toolOutput.Contains($case[2]) -and -not (Test-Path -LiteralPath $cert)) "refused: $($case[0])"
    }
    $code = Invoke-Tool @('sign-server', $good, '-CaDir', $ca, '-OutDir', $out, '-RootPassFile', $wrong)
    Assert-True ($code -ne 0 -and -not (Test-Path -LiteralPath $cert)) 'refused: a wrong passphrase'
    $code = Invoke-Tool (@('sign-server', $good, '-ServerDays', '7301') + $signArgs)
    Assert-True ($code -ne 0 -and -not (Test-Path -LiteralPath $cert)) 'refused: a certificate that outlives the root'

    # A home directory of its own makes $ca the default directory, without the real one.
    $home2 = Join-Path $work 'home'
    New-Item -ItemType Directory -Path $home2 | Out-Null
    Copy-Item -LiteralPath $ca -Destination (Join-Path $home2 '.rmx-device-ca') -Recurse
    $realProfile = $env:USERPROFILE
    try {
        $env:USERPROFILE = $home2
        $code = Invoke-Tool @('sign-server', $good, '-OutDir', $out, '-RootPassFile', $pass)
        Assert-True ($code -ne 0 -and $toolOutput.Contains('for tests only') -and -not (Test-Path -LiteralPath $cert)) 'the default CA directory takes no passphrase file'
        Assert-True ((Invoke-TypedTool "sign-server '$good' -OutDir '$out'") -eq 0 -and (Test-Path -LiteralPath $cert)) 'the default CA directory signs with a typed passphrase'
        Assert-True (-not $toolOutput.Contains($passphrase)) 'the typed passphrase is not in the output'
    }
    finally { $env:USERPROFILE = $realProfile }
    Assert-True ((Invoke-TypedTool "init -CaDir '$(Join-Path $work 'typed')'") -eq 0) 'init works with a typed passphrase'

    $after = Get-ChildItem -LiteralPath $ca -Recurse -File | Get-FileHash | ForEach-Object { "$($_.Path) $($_.Hash)" }
    Assert-True (($after -join "`n") -eq ($before -join "`n")) 'sign-server changes nothing in the CA directory'
    $hits = Get-ChildItem -LiteralPath $ca, $out -Recurse -File | Where-Object { [IO.File]::ReadAllText($_.FullName).Contains($passphrase) }
    Assert-True (-not $hits) 'the passphrase is in no file'

    Write-Output '===== TEST PASSED ====='
}
finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
