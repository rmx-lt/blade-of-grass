# Device CA

The device CA signs the login certificates of the mowers. A mower uses its login certificate for the MQTT connection to the server. The server makes this CA itself and signs with it. No person signs anything by hand.

**Status:** this page is the target. The live server follows with the next deploy.

## 1. Who signs what

| Certificate | Subject | Key is on | Signed by | Valid for | Limits |
|---|---|---|---|---|---|
| CA certificate of the server | `CN=RMX Server Issuing CA` | The server | Itself | 20 years | `CA:TRUE, pathlen:0`: it signs mowers, but no other CA |
| Login certificate of a mower | `CN=<name of the mower>` | The mower | The server | 10 years, or one day less than the CA certificate | `CA:FALSE`, only for clients |

Both keys are ECDSA P-256. No private key moves: each one stays where it was made.

The broker accepts only certificates from this CA on port 8884. The mower does not know this CA. It checks the server with the public authorities, like a browser.

The link certificate of a mower (`<name>.direct.rmx.lt`) does not come from this CA. A public authority signs it, because browsers must trust it ([Server-Infra](Server-Infra)).

## 2. How a mower gets its certificate

1. The mower makes its key and asks the server for a one-time code.
2. A person reads the code on the page of the mower, enters it in the app and chooses the name.
3. The server signs the login certificate, and the mower collects it.

The steps are a contract: [Mower-Protocol §18](Mower-Protocol#18-certificates-by-one-time-code). A mower that needs a new certificate does the same steps again.

## 3. The CA of the server

The app keeps three files in `services/app/data/device-ca/` on the server:

| File | Contents |
|---|---|
| `issuing.key.pem` | The private key of the CA. It leaves the server only in the encrypted backup |
| `issuing.pem` | The CA certificate, public |
| `crl.pem` | The list of revoked certificates, public |

At its start, the app makes what is missing:

- Without a key, it makes a new one. It never replaces a key that exists, also when it cannot read that key.
- Without a usable certificate, it makes a new one for the same key and writes that to its log. A certificate is not usable if it ended, is damaged or does not fit the key. The certificates of the mowers stay valid, because the key is the same.

**The price of this choice.** The key that signs all mowers is on a server on the internet. Who breaks into the server has this key, and can sign a certificate for each name. There is no second key in a safe place that could stop this. The repair is a new key and a new one-time code for each mower (section 7). In return, nobody has to keep a key and a passphrase on a PC, and a new server works without steps by hand.

## 4. The names of mowers

A name has 1 to 32 characters of `[a-z0-9-]` and does not begin or end with `-`. The server refuses `app`, `events` and `status`. The broker takes the name in the certificate as the login name, so a certificate for `app` gets the rights of the server (all of `mower/#`), and `status` collides with the shared topic `mower/status/server`. `events` stays reserved for topics that are gone.

## 5. Revocation

A revoked certificate is not valid any more, although its end date is not reached. The server writes the revoked certificates into `crl.pem`, and the broker reads that list ([Server-Infra](Server-Infra)).

- The server revokes the older certificates of a name after the mower logged in with a new one ([Server-App](Server-App)).
- The app has no button for a revocation yet.
- The server also writes a new list before the old one ends.

## 6. A mower with a refused certificate

The broker refuses a revoked certificate at the next login. A mower that is connected stays connected until its connection ends.

After three refusals in a row, the mower needs new certificates ([Mower-Protocol §18.1](Mower-Protocol#181-when-the-mower-asks)). The reason for the refusal does not matter: the same happens when the server has a new key.

1. The mower keeps its old certificates and still tries to connect.
2. A person opens the page of the mower, and it shows a code.
3. The person approves the code in the app. The mower collects new certificates and connects.

A stolen mower cannot come back in this way, because it needs a person who is logged in to the app.

## 7. The key of the server is lost or stolen

**Lost, and there is a backup.** The encrypted backup before each deploy has the folder of the CA. Restore it ([Server-Infra](Server-Infra)). The certificates of the mowers stay valid. Revocations after the backup are lost.

**Stolen, or lost without a backup.** The server needs a new key, and each mower needs a new certificate. If the key was stolen, first close the way that the thief used, or the new key is stolen too. The broker accepts certificates from the stolen key until step 3 is done, so do steps 1 to 3 at once.

1. On the server, move all files out of `services/app/data/device-ca/`.
2. Restart the app. It makes a new key, a new CA certificate and an empty list.
3. Make sure that the broker uses the new CA certificate and the new list ([Server-Infra](Server-Infra)). From then on, it refuses each certificate of the old key.
4. Get new certificates for each mower with a one-time code (section 2).
5. If the key was stolen, delete the files from step 1. Do not restore this folder from an older backup, because the stolen key is in it.
