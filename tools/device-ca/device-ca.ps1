<#
.SYNOPSIS
  The offline root key of the device CA. wiki Device-CA.

.DESCRIPTION
  Shells out to openssl (Git for Windows is fine). init creates the root key.
  sign-server signs the request of the server for its signing certificate. The
  server signs the certificates of the mowers, not this tool.

  You type the root passphrase. It goes to the openssl child process and is
  never written to a file, the repo, or the log. -RootPassFile is for the
  automated test and does not work with the default CA directory.

.EXAMPLE
  pwsh -File tools/device-ca/device-ca.ps1 init

.EXAMPLE
  pwsh -File tools/device-ca/device-ca.ps1 sign-server C:\csr\rmx-server-issuing.csr.pem
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet('init', 'sign-server')]
    [string]$Command,

    # sign-server: the request of the server.
    [Parameter(Position = 1)]
    [string]$Request,

    [string]$CaDir = (Join-Path $env:USERPROFILE '.rmx-device-ca'),

    # Where sign-server writes the certificate. Default: next to the request.
    [string]$OutDir,

    # Test only. Root-key passphrase file. Refused for the default CA directory.
    [string]$RootPassFile,

    [int]$RootDays = 7300,
    [int]$ServerDays = 3650
)

$ErrorActionPreference = 'Stop'

$DefaultCaDir = Join-Path $env:USERPROFILE '.rmx-device-ca'
$RootCn = 'RMX Device Root CA'
# rmx-server-app accepts only this subject (internal/deviceca).
$ServerCn = 'RMX Server Issuing CA'
$ServerCertName = 'rmx-server-issuing.pem'

function Write-Err([string]$Message) {
    [Console]::Error.WriteLine($Message)
}

function Find-OpenSsl {
    $cmd = Get-Command openssl -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source) { return $cmd.Source }
    $candidates = @(
        (Join-Path $env:ProgramFiles 'Git\usr\bin\openssl.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Git\usr\bin\openssl.exe')
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) { return $candidate }
    }
    throw 'openssl was not found. Install Git for Windows or put openssl on PATH.'
}

function Protect-Directory([string]$Path) {
    & icacls $Path /inheritance:r /grant:r "${env:USERNAME}:(OI)(CI)F" | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Err "warning: could not restrict the ACL on $Path (icacls exit $LASTEXITCODE)."
    }
}

function Assert-CaDirOutsideRepo([string]$Path) {
    $resolved = [IO.Path]::GetFullPath($Path)
    $git = & git -C $PSScriptRoot rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($git)) { return }
    $repo = [IO.Path]::GetFullPath($git.Trim())
    $prefix = $repo.TrimEnd('\', '/')
    if ($resolved.Equals($prefix, [StringComparison]::OrdinalIgnoreCase) -or
        $resolved.StartsWith($prefix + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "CA directory must be outside the git repo ($repo). The default is `$env:USERPROFILE\.rmx-device-ca."
    }
}

function ConvertFrom-SecureStringPlain([Security.SecureString]$Secure) {
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Secure)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}

function Read-RootPassphrase([bool]$Confirm) {
    $label = 'Root CA passphrase'
    if ($RootPassFile) {
        if ([IO.Path]::GetFullPath($CaDir).TrimEnd('\', '/') -eq [IO.Path]::GetFullPath($DefaultCaDir)) {
            throw '-RootPassFile is for tests only. Type the passphrase of the real CA.'
        }
        $text = [IO.File]::ReadAllText($RootPassFile) -replace '[\r\n]+$', ''
        if ([string]::IsNullOrEmpty($text)) { throw '-RootPassFile is empty.' }
        return $text
    }
    $plain = ConvertFrom-SecureStringPlain (Read-Host -AsSecureString $label)
    if ([string]::IsNullOrEmpty($plain)) { throw "$label is required." }
    if ($Confirm -and $plain -cne (ConvertFrom-SecureStringPlain (Read-Host -AsSecureString "Confirm $label"))) {
        throw "$label did not match."
    }
    return $plain
}

function Invoke-OpenSsl {
    param(
        [Parameter(Mandatory)][string[]]$ArgumentList,
        [string]$Passphrase,
        [string]$WorkingDirectory
    )
    $psi = [System.Diagnostics.ProcessStartInfo]::new()
    $psi.FileName = $script:OpenSsl
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    if ($WorkingDirectory) { $psi.WorkingDirectory = $WorkingDirectory }
    foreach ($arg in $ArgumentList) { [void]$psi.ArgumentList.Add($arg) }
    if ($null -ne $Passphrase) { $psi.Environment['RMX_DEVICE_CA_PASS'] = $Passphrase }
    $proc = [System.Diagnostics.Process]::new()
    $proc.StartInfo = $psi
    [void]$proc.Start()
    $outTask = $proc.StandardOutput.ReadToEndAsync()
    $errTask = $proc.StandardError.ReadToEndAsync()
    if (-not $proc.WaitForExit(120000)) {
        try { $proc.Kill($true) } catch { $proc.Kill() }
        throw "openssl timed out ($($ArgumentList[0]))."
    }
    $proc.WaitForExit()
    return [pscustomobject]@{
        ExitCode = $proc.ExitCode
        StdOut   = $outTask.Result
        StdErr   = $errTask.Result
    }
}

function Assert-OpenSsl($Result, [string]$What) {
    if ($Result.ExitCode -ne 0) {
        $detail = (($Result.StdErr + "`n" + $Result.StdOut).Trim())
        throw "$What failed (openssl exit $($Result.ExitCode)): $detail"
    }
}

function Get-CaPaths {
    $root = [IO.Path]::GetFullPath($CaDir)
    return [pscustomobject]@{
        Root     = $root
        RootCert = Join-Path $root 'root.pem'
        Private  = Join-Path $root 'private'
        RootKey  = Join-Path $root 'private\root.key.pem'
    }
}

# The extensions of both certificates, in a file outside the CA directory.
function Write-CaConfig([string]$Path) {
    $text = @'
[ req ]
distinguished_name = req_dn
prompt             = no

[ req_dn ]
commonName = unused

[ v3_root ]
basicConstraints     = critical,CA:TRUE,pathlen:1
keyUsage             = critical,keyCertSign,cRLSign
subjectKeyIdentifier = hash

[ v3_server ]
basicConstraints       = critical,CA:TRUE,pathlen:0
keyUsage               = critical,keyCertSign,cRLSign
subjectKeyIdentifier   = hash
authorityKeyIdentifier = keyid:always
'@
    [IO.File]::WriteAllText($Path, $text.Replace("`r`n", "`n") + "`n", [Text.UTF8Encoding]::new($false))
}

function New-WorkDirectory {
    $path = Join-Path ([IO.Path]::GetTempPath()) ('rmx-device-ca-' + [guid]::NewGuid().ToString('n'))
    New-Item -ItemType Directory -Path $path | Out-Null
    return $path
}

# Throws unless the file is exactly the request that the server makes. Returns
# the SHA-256 of its public key.
function Assert-ServerRequest([string]$Path) {
    $pem = [IO.File]::ReadAllText($Path).Trim()
    if ($pem -notmatch '\A-----BEGIN CERTIFICATE REQUEST-----[A-Za-z0-9+/=\s]+-----END CERTIFICATE REQUEST-----\z') {
        throw 'Refusing the request: the file must hold one certificate request in PEM format and nothing else.'
    }
    $verify = Invoke-OpenSsl -ArgumentList @('req', '-in', $Path, '-noout', '-verify', '-subject', '-nameopt', 'RFC2253')
    $lines = ($verify.StdOut + "`n" + $verify.StdErr) -split '\r?\n'
    # Some versions of openssl exit with 0 when the signature is wrong.
    if ($verify.ExitCode -ne 0 -or -not ($lines -match 'verify OK$')) {
        throw 'Refusing the request: its signature is wrong, or it is not readable.'
    }
    $subject = @($lines -match '^subject=')[0] -replace '^subject=\s*', ''
    if ($subject -cne "CN=$ServerCn") {
        throw "Refusing the request: the subject is '$subject', it must be 'CN=$ServerCn'."
    }
    $text = Invoke-OpenSsl -ArgumentList @('req', '-in', $Path, '-noout', '-text')
    Assert-OpenSsl $text 'read the request'
    if ($text.StdOut -notmatch '(?m)^\s*ASN1 OID: prime256v1\s*$') {
        throw 'Refusing the request: the key must be ECDSA P-256.'
    }
    if ($text.StdOut -notmatch '(?m)^\s*Signature Algorithm: ecdsa-with-SHA256\s*$') {
        throw 'Refusing the request: the signature must be ECDSA with SHA-256.'
    }
    # openssl 3.2 prints the title "Requested Extensions" also when there are none.
    if ($text.StdOut -notmatch 'Attributes:\s+\(none\)\s+(Requested Extensions:\s+)?Signature Algorithm:') {
        throw 'Refusing the request: it asks for extensions, and the request of the server has none.'
    }
    return Get-KeyFingerprint 'req' $Path
}

function Get-KeyFingerprint([string]$Kind, [string]$Path) {
    $key = Invoke-OpenSsl -ArgumentList @($Kind, '-in', $Path, '-noout', '-pubkey')
    Assert-OpenSsl $key 'read the public key'
    $der = [Convert]::FromBase64String(($key.StdOut -replace '-----[A-Z ]+-----|\s', ''))
    return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($der)).ToLowerInvariant()
}

function Initialize-Ca {
    Assert-CaDirOutsideRepo $CaDir
    if ($RootDays -lt 2) { throw '-RootDays must be at least 2.' }
    $paths = Get-CaPaths
    if (Test-Path -LiteralPath $paths.RootKey) {
        throw "A CA already exists in $($paths.Root). Refusing to overwrite it."
    }
    $passphrase = Read-RootPassphrase -Confirm $true
    New-Item -ItemType Directory -Path $paths.Root -Force | Out-Null
    Protect-Directory $paths.Root
    New-Item -ItemType Directory -Path $paths.Private -Force | Out-Null
    Protect-Directory $paths.Private
    $work = New-WorkDirectory
    try {
        $config = Join-Path $work 'openssl.cnf'
        Write-CaConfig $config
        Assert-OpenSsl (Invoke-OpenSsl -Passphrase $passphrase -ArgumentList @(
                'genpkey', '-algorithm', 'EC', '-pkeyopt', 'ec_paramgen_curve:P-256',
                '-aes-256-cbc', '-pass', 'env:RMX_DEVICE_CA_PASS', '-out', $paths.RootKey)) 'generate the root key'
        Assert-OpenSsl (Invoke-OpenSsl -Passphrase $passphrase -ArgumentList @(
                'req', '-new', '-x509', '-key', $paths.RootKey, '-passin', 'env:RMX_DEVICE_CA_PASS',
                '-out', $paths.RootCert, '-days', "$RootDays", '-sha256',
                '-subj', "/CN=$RootCn", '-config', $config, '-extensions', 'v3_root')) 'create the root certificate'
    }
    finally { Remove-Item -LiteralPath $work -Recurse -Force }
    Write-Output "Root certificate: $($paths.RootCert)"
    Write-Output "The root key stays in $($paths.Private)"
}

# Reads the CA directory and writes nothing into it.
function Sign-Server {
    if ([string]::IsNullOrWhiteSpace($Request)) { throw 'sign-server needs the path of the request.' }
    if (-not (Test-Path -LiteralPath $Request -PathType Leaf)) { throw "Request not found: $Request" }
    if ($ServerDays -lt 1) { throw '-ServerDays must be at least 1.' }
    $requestPath = (Resolve-Path -LiteralPath $Request).ProviderPath
    Assert-CaDirOutsideRepo $CaDir
    $paths = Get-CaPaths
    foreach ($file in @($paths.RootCert, $paths.RootKey)) {
        if (-not (Test-Path -LiteralPath $file)) { throw "There is no root CA in $($paths.Root) (missing $file)." }
    }
    $key = Assert-ServerRequest $requestPath
    $root = Invoke-OpenSsl -ArgumentList @('x509', '-in', $paths.RootCert, '-noout', '-subject', '-nameopt', 'RFC2253', '-fingerprint', '-sha256', '-checkend', "$($ServerDays * 86400)")
    if ($root.ExitCode -ne 0) { throw "The root certificate is not readable, or it ends in less than $ServerDays days. The certificate of the server must end first." }
    $rootLines = $root.StdOut -split '\r?\n'
    $destination = Join-Path $(if ($OutDir) { [IO.Path]::GetFullPath($OutDir) } else { [IO.Path]::GetDirectoryName($requestPath) }) $ServerCertName

    Write-Output 'You sign this request:'
    Write-Output "  File:        $requestPath"
    Write-Output "  Subject:     CN=$ServerCn"
    Write-Output "  Key:         ECDSA P-256, SHA-256 $key"
    Write-Output "  Signature:   correct"
    Write-Output 'With this root:'
    Write-Output "  Subject:     $(@($rootLines -match '^subject=')[0] -replace '^subject=\s*', '')"
    Write-Output "  SHA-256:     $(@($rootLines -match 'Fingerprint=')[0] -replace '^.*Fingerprint=', '')"
    Write-Output 'The certificate lets the server sign and revoke certificates of mowers, but no other CA.'
    Write-Output "  Valid until: $([DateTime]::UtcNow.AddDays($ServerDays).ToString('yyyy-MM-dd')) ($ServerDays days)"
    Write-Output "  File:        $destination"
    Write-Output 'Type the root passphrase to sign, or press Ctrl+C to stop.'

    $passphrase = Read-RootPassphrase -Confirm $false
    $work = New-WorkDirectory
    try {
        $config = Join-Path $work 'openssl.cnf'
        $new = Join-Path $work 'new.pem'
        Write-CaConfig $config
        $serial = '0x4' + [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(16)).Substring(1)
        Assert-OpenSsl (Invoke-OpenSsl -Passphrase $passphrase -ArgumentList @(
                'x509', '-req', '-in', $requestPath, '-CA', $paths.RootCert, '-CAkey', $paths.RootKey,
                '-passin', 'env:RMX_DEVICE_CA_PASS', '-set_serial', $serial, '-out', $new,
                '-days', "$ServerDays", '-sha256', '-extfile', $config, '-extensions', 'v3_server')) 'sign the request'
        Assert-OpenSsl (Invoke-OpenSsl -ArgumentList @('verify', '-CAfile', $paths.RootCert, $new)) 'verify the new certificate'
        # The file could change while the passphrase was typed.
        if ((Get-KeyFingerprint 'x509' $new) -ne $key) { throw 'The request changed after the check. Nothing was written.' }
        New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($destination)) -Force | Out-Null
        Copy-Item -LiteralPath $new -Destination $destination -Force
    }
    finally { Remove-Item -LiteralPath $work -Recurse -Force }
    Write-Output "Signed: $destination"
    Write-Output 'The file is public. Upload it to the server (wiki Device-CA).'
}

if (-not $Command) {
    Write-Err 'Usage: device-ca.ps1 init | sign-server <request> [-CaDir path] [-OutDir path]'
    exit 2
}

try {
    $script:OpenSsl = Find-OpenSsl
    switch ($Command) {
        'init' { Initialize-Ca }
        'sign-server' { Sign-Server }
    }
}
catch {
    Write-Err $_.Exception.Message
    exit 1
}
exit 0
