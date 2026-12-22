# Device CA

The device CA signs the login certificates of the mowers. A mower uses its login certificate for the MQTT connection to the server. The server signs these certificates. The PC of the owner keeps only the root key, and it signs one thing: the signing certificate of the server.

The tool for the root key is `tools/device-ca/device-ca.ps1`. It runs `openssl` (on Windows, Git for Windows has it).

## 1. Who signs what

| Certificate | Subject | Key is on | Signed by | Valid for | Limits |
|---|---|---|---|---|---|
| Root | `CN=RMX Device Root CA` | The PC, encrypted | Itself | 20 years | `CA:TRUE, pathlen:1`: one CA can follow it |
| Signing certificate of the server | `CN=RMX Server Issuing CA` | The server | The root key, by a person at the PC | 10 years | `CA:TRUE, pathlen:0`: it signs mowers, but no other CA |
| Login certificate of a mower | `CN=<name of the mower>` | The mower | The server | 10 years, or one day less than the signing certificate | `CA:FALSE`, only for clients |

All keys are ECDSA P-256. No private key moves: each one stays where it was made. The other side gets only a request or a certificate, and both are public.

The link certificate of a mower (`<name>.direct.rmx.lt`) does not come from this CA. A public authority signs it, because browsers must trust it ([Server-Infra](Server-Infra), "Mower names and certificates").

## 2. How a mower gets its certificate

1. The mower makes its key and asks the server for a one-time code.
2. A person reads the code on the page of the mower, enters it in the app and chooses the name.
3. The server signs the login certificate, and the mower collects it.

The steps are a contract: [Mower-Protocol §18](Mower-Protocol#18-certificates-by-one-time-code). A mower that needs a new certificate does the same steps again.

## 3. The root key

`init` makes the root. You do this once, and it is done for the real CA since 2026-11-10.

```powershell
pwsh -File tools/device-ca/device-ca.ps1 init
```

It asks for a new root passphrase twice, then writes two files:

```
%USERPROFILE%\.rmx-device-ca\
  root.pem              the root certificate, public
  private\
    root.key.pem        the root key, encrypted with the passphrase
```

- `-CaDir` changes the folder. The tool refuses a folder inside this repo, and it never replaces a root key that exists.
- The root key and its passphrase never leave the PC. Keep a copy of the folder on an offline medium, and keep the passphrase in another place.
- You type the passphrase. It goes only to the `openssl` process, never into a file or a log. `-RootPassFile` is for the automated test, and the tool refuses it for the default folder.
- `root.pem` is in the repo rmx-server-infra as `services/mosquitto/config/device-ca/root.pem`. The broker and the server trust the certificates below it.

## 4. The names of mowers

A name has 1 to 32 characters of `[a-z0-9-]` and does not begin or end with `-`. The server refuses `app`, `events` and `status`. The broker takes the name in the certificate as the login name, so a certificate for `app` gets the rights of the server (all of `mower/#`), and `status` collides with the shared topic `mower/status/server`. `events` stays reserved for topics that are gone.

## 5. Sign the certificate of the server

You do this once for each key of the server, and again before the signing certificate ends.

1. Log in to the app. Open `https://app.rmx.lt/api/device-ca/request` in the same browser. It downloads `rmx-server-issuing.csr.pem`.
2. Sign the request:

   ```powershell
   pwsh -File tools/device-ca/device-ca.ps1 sign-server "$env:USERPROFILE\Downloads\rmx-server-issuing.csr.pem"
   ```

3. Read what the command shows. If it is what you want to sign, type the root passphrase. If not, press Ctrl+C.
4. Upload the new file `rmx-server-issuing.pem` to the server ([Server-App](Server-App), "Set up the signing key").

Before it asks for the passphrase, the command refuses a request that is not exactly the one of the server:

- The file has one certificate request in PEM format and nothing else.
- The signature of the request is correct, so the server has the private key.
- The subject is `CN=RMX Server Issuing CA`, with no other part.
- The key is ECDSA P-256, and the signature uses SHA-256.
- The request asks for no extensions. The tool sets them.

Every program can make a request with this subject. So download the request yourself over HTTPS, and do not sign a file that somebody sent you.

The command writes nothing into the folder of the root key. `-OutDir` changes where the certificate goes, and `-ServerDays` changes how long it is valid. The certificate must end before the root.

To renew the signing certificate, do the same steps with the same key of the server. The mowers keep their login certificates.

## 6. Revocation

A revoked certificate is not valid any more, although its end date is not reached. The broker reads one file with the revoked certificates, `device-crl.pem`. It holds two lists:

| List | Signed by | Who changes it |
|---|---|---|
| The list of the server | The signing key of the server | The server, at each revocation and before the list ends |
| The old list `services/mosquitto/config/device-ca/crl.pem` in rmx-server-infra | The issuing CA that was on the PC (`CN=RMX Device Issuing CA`) | Nobody. It revokes serial `01` and stays as it is |

[Server-Infra](Server-Infra), "Device certificates: signing key and revocation list", says how the lists reach the broker.

The server revokes the older certificates of a name after the mower logged in with a new one. There is no button in the app for a revocation yet.

**The old list needs no renewal.** It is valid until 2036-12-13. The issuing CA that was on the PC was made on 2026-11-10 for 10 years, so it ends before the list. After that the broker refuses its certificates because of their dates. Do not delete the list before that: without it, the broker does not refuse serial `01` as revoked.

The PC can still have the key of that old CA, `private\issuing.key.pem`. The broker trusts certificates from this key until the old CA ends, and nothing needs the key any more. Delete it when the mower works with a certificate from the server.

## 7. A mower with a revoked certificate

The broker refuses the mower at its next login. A mower that is connected stays connected until its connection ends.

The mower cannot always see that the reason is a revocation. If the certificate is in the list, the broker sends the TLS alert `certificate_revoked`. If the server has a new signing key, the broker sends another alert. So the rule is about each refusal: after three in a row, the mower needs new certificates ([Mower-Protocol §18.1](Mower-Protocol#181-when-the-mower-asks)). Then:

1. The mower keeps its old certificates and still tries to connect.
2. A person opens the page of the mower, and it shows a code.
3. The person approves the code in the app. The mower collects new certificates and connects.

A stolen mower cannot come back in this way, because it needs a person who is logged in to the app.

## 8. The key of the server is lost or stolen

**Lost, and there is a backup.** The encrypted backup before each deploy has the folder of the key. Restore it with `rmx-ci restore` ([Server-Infra](Server-Infra)). The certificates of the mowers stay valid. Revocations after the backup are lost, so do them again.

**Stolen, or lost without a backup.** The server needs a new key, and every mower needs a new certificate. A person with a stolen key can sign a certificate for each name, also for `app`. The broker accepts these certificates until step 4 is done, so do all steps at once.

1. On the server, move all files out of `services/app/data/device-ca/`.
2. Restart the app. It makes a new key.
3. Do section 5. The new signing certificate has the same subject and another key.
4. Make sure that the broker loaded the new list: `sudo rmx-device-crl-sync`. From then on, it refuses each certificate of the old key.
5. Get new certificates for each mower with a one-time code (section 2).
6. If the key was stolen, delete the files from step 1 and do not restore this folder from an older backup.

**The root key is lost.** Everything works until the signing certificate ends or the server needs a new key. Before that, make a new root in a new folder (`init -CaDir`), and replace `root.pem` in rmx-server-infra. Then do section 5 with the new root, and get new certificates for each mower.

**The root key is stolen.** Do the same at once. The old root signs whatever the thief wants until the broker and the server have the new `root.pem`.
