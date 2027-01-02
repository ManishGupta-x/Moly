# Deployment

**A private test server has been running since 2026-12-29,** without a domain (decision D17 in [DECISIONS.md](../../DECISIONS.md)). Its address isn't written here. The files are in [infrastructure/production](../../infrastructure/production).

```text
phone ──HTTPS──► Caddy ──► Moly API ──► PostgreSQL 18        one Lightsail server, Mumbai, 2 GB
                              │              └── encrypted backup every hour ──► S3
                              └── sign-in codes ──► Gmail (test), later an own domain
```

## Cost

| | US$ a month |
|---|---|
| Lightsail server: 2 GB, 2 vCPU, 60 GB disk, 1.5 TB traffic, fixed address | 12.00 |
| Backups in S3 | well under 1 |
| Cost alerts | 0 |
| Domain, only for a public launch, paid yearly to a registrar | not covered by AWS credits |

The AWS account is on the free plan with US$100 in credits, and Lightsail, SES and S3 are on the credits' list of covered services (read in the console on 2026-12-29). From January that is about US$75 until the plan ends on **29 June 2027**. After that date:

- Without an upgrade to the paid plan, AWS stops access and deletes everything 90 days later.
- With the upgrade, the remaining credits are used until 29 December 2027. Then the server costs about US$12 a month plus tax.

**Decide by the end of May 2027.** Never switch on "advanced features" in the AWS console by accident: that upgrades the account and can't be undone.

## What the owner needs first

- [ ] A Gmail account made **only for Moly**, with 2-step verification and an app password. That password opens the whole mailbox, so never use a personal account
- [ ] An SSH key on the development computer: `ssh-keygen -t rsa -b 4096`. Lightsail accepts no other kind
- [ ] A backup key, made on the development computer: `age-keygen -o moly-backup.key`. It prints the public half (`age1…`). **Keep the file in two safe places away from the server.** Without it no backup can be read

## First deployment

1. **Create the resources.** Open CloudShell in the AWS console, Mumbai region, upload `provision.sh` and run it as shown at its top. It asks once more before anything costs money, and stops if the server isn't exactly US$12. After an error, run it again: it skips what is there.
2. **Confirm the email** AWS sends to the alert address. The server alarm is silent until then.
3. **Compare the server's fingerprint** before the first login: `ssh-keyscan SERVER | ssh-keygen -lf -` must show the same as `aws lightsail get-instance-access-details --instance-name moly-api --protocol ssh --query 'accessDetails.hostKeys[].fingerprintSHA256'` in CloudShell.
4. **Create an access key** for the IAM user `moly-server` in the console. It can only upload backups. Keep it out of files and chats.
5. **Prepare the server.** It asks for the Gmail address, its app password and the access key. Then fill in the name, the bucket and the public backup key in `.env`.
   ```bash
   scp -r infrastructure/production ubuntu@SERVER:
   ssh -t ubuntu@SERVER 'sudo production/setup.sh && sudo nano /opt/moly/.env'
   ```
6. **Start Moly** from the development computer. On Windows, run this inside WSL.
   ```bash
   infrastructure/production/deploy.sh ubuntu@SERVER
   ```
7. **Check it.** `https://<name>/health` answers `UP`. A code arrives in a real mailbox. `sudo systemctl start moly-backup` finishes without an error, and the file is in S3.
8. **Build the app** against that address:
    ```bash
    flutter build apk --release --dart-define=MOLY_API=https://<name>
    ```

To change the mail password later, run `sudo production/setup.sh` again and then `sudo docker compose -f /opt/moly/compose.yaml up -d --force-recreate api`.

## Moving to a domain, before a public launch

Builds contain the address, so do this before anyone outside the test gets the app.

1. Buy the domain **outside** AWS, so it survives if the AWS account closes. Add an A record for `api.<domain>`. No AAAA record: the server has IPv4 only.
2. Set `MOLY_DOMAIN` in `.env` and run `deploy.sh`.
3. Send codes from the domain, for example through Amazon SES: verify the domain there, ask for production access (until then it only reaches verified addresses), create SMTP credentials, and change the mail settings in `.env`.
4. Watch it from outside: a free uptime service on `/health`, and optionally `BACKUP_PING_URL`, which raises an alarm when backups stop.

## Running it

| | |
|---|---|
| New version | `deploy.sh ubuntu@SERVER`. Makes a backup first and goes back by itself if the new version doesn't start |
| Go back one version | `deploy.sh ubuntu@SERVER VERSION`, only if the database didn't change in between |
| Logs | `sudo docker compose -f /opt/moly/compose.yaml logs --tail 100 api` |
| SSH stops working | Your home address has changed. Use the browser terminal in the Lightsail console, or update the rule for port 22 there |
| System updates | Install themselves. A needed restart happens at 03:30 Indian time |

## Pushes to iPhones

With a key from Apple the server tells an iPhone that there is news, and its widget fetches it. Without one everything works as before, only later (D57). It needs app version 1.0.5 or newer, from TestFlight or the App Store, and 1.0.7 for notifications that can be seen (D58). A build that Xcode puts on a phone has another kind of address, and the server forgets it.

**The owner of the Apple account** makes the key once, at [developer.apple.com/account](https://developer.apple.com/account):

1. *Certificates, Identifiers & Profiles* ► *Keys* ► **+**. Any name, tick *Apple Push Notifications service (APNs)*, then *Configure*: environment **Production**, restriction *Team Scoped (All Topics)*. Neither can be changed later.
2. *Save*, *Continue*, *Register*, **Download**. Apple gives the file `AuthKey_….p8` out **only once**. Keep it in a password manager.
3. Note the **Key ID** (below the key's name) and the **Team ID** (on the account page, under *Membership details*).

Whoever has the file can send pushes as Moly. Hand it over through a password manager, never through GitHub, a chat or an email. If it gets lost or seen, use *Revoke* on the key's page and make a new one.

**On the server,** before the update, so that a mistake makes `deploy.sh` go back by itself:

1. The key, from the computer that has the file:
   ```bash
   ssh ubuntu@SERVER 'sudo tee /opt/moly/secrets/MOLY_APNS_KEY > /dev/null' < AuthKey_XXXXXXXXXX.p8
   ```
2. Two lines in `/opt/moly/.env`: `MOLY_APNS_KEY_ID=…` and `MOLY_APNS_TEAM_ID=…`, ten characters each.
3. `deploy.sh ubuntu@SERVER`. For another key later, this is enough: `sudo docker compose -f /opt/moly/compose.yaml up -d --force-recreate --wait api`

4. On every iPhone, swipe Moly away and open it once. The version before didn't keep the widget's address, and the app only tells it when it starts.

**Is it working?** The log says `Pushes to iPhones are on` at the start. What became of the news of the last 24 hours:

```bash
sudo docker compose -f /opt/moly/compose.yaml exec -T db psql -U moly -d moly -c "select outcome, count(*) from outbox group by outcome"
```

| | |
|---|---|
| `SENT` | Apple or Google took it. That isn't proof that the phone showed it |
| `NO_DEVICE` | That person is on no phone that can be told, or hasn't opened the new app yet |
| `PUSH_NOT_CONFIGURED` | There is no key for this kind of phone |
| `REFUSED` | Something about the key is wrong. The log has the reason that Apple or Google gave |
| `GAVE_UP`, `GONE` | Apple or Google couldn't be reached, or the app was deleted from the phone |

To switch pushes off, empty both lines in `.env` **and** the key file (`sudo truncate -s 0 /opt/moly/secrets/MOLY_APNS_KEY`), then recreate `api` as above.

## Pushes to Android phones

The same for Android, through Google (D61): widgets renew themselves within seconds, and who wants them gets notifications. It costs nothing, and takes one file. Without it everything works as before, only later. It needs app version 1.0.9 or newer, built with `google-services.json` of the same Firebase project.

**The owner of the Google account** does this once, at [console.firebase.google.com](https://console.firebase.google.com):

1. *Create a project*, without Google Analytics.
2. Add two Android apps to it: `app.moly.moly`, and `app.moly.moly.dev` for builds to try things out. Download `google-services.json` after the second one: it then holds both. It goes to `mobile/android/app/` on the computer that builds Moly. Git leaves it out.
3. *Project settings* ► *Service accounts* ► *Generate new private key*. Google gives this `.json` file out **only once**.

Whoever has the file from step 3 can send pushes as Moly. Hand it over through a password manager, never through GitHub, a chat or an email. If it gets lost or seen, delete the key at *Manage service account permissions* ► *Keys* and make a new one.

**On the server,** before the update, so that a mistake makes `deploy.sh` go back by itself. There is no setting in `.env` for it:

```bash
ssh ubuntu@SERVER 'sudo tee /opt/moly/secrets/MOLY_FCM_KEY > /dev/null' < THE-FILE.json
```

Then `deploy.sh ubuntu@SERVER`. For another key later this is enough: `sudo docker compose -f /opt/moly/compose.yaml up -d --force-recreate --wait api`

**Is it working?** The log says `Pushes to Android phones are on` at the start. The table above explains what became of the news. To switch them off, empty the file (`sudo truncate -s 0 /opt/moly/secrets/MOLY_FCM_KEY`) and recreate `api`.

## Going back

The expansion adds eleven database changes, V7 to V17. They only allow more, or add a table or a column, so the version before them runs on the same database. **Never go back by deleting people's data.**

1. Set `MOLY_NEW_MOMENTS=false` in `.env` and run `deploy.sh` again. Nobody can share a new kind any more.
2. Wait until the last shared one has ended, at most 24 hours. The version before doesn't know the new kinds and would fail on them.
3. `deploy.sh ubuntu@SERVER VERSION`.
4. End every "hi" that is still running (V10). It has no switch, and the version before would fail for that couple until it ends, at most four hours. On the server, once the version before is running. This deletes nothing:

```bash
sudo docker compose -f /opt/moly/compose.yaml exec -T db psql -U moly -d moly -c "update interactions set expires_at = now() where kind = 'HI' and expires_at > now()"
```

Looks and purchases stay in the database and are there again after the next update.

| Switch in `.env` | Default | Turn it on when |
|---|---|---|
| `MOLY_NEW_MOMENTS` | off | Both people of every couple have an app that knows the new moments |
| `MOLY_HEARTS` | off | The README and the privacy policy say what is kept for them (D52), and every phone has an app that knows them. Switching it off again hides them and keeps every balance |
| `MOLY_ADS` | off | Everything under "Ads" below is done. It does nothing without `MOLY_HEARTS` |
| `MOLY_BILLING` | off | `revenuecat` once everything under "Plans" below is done. `sandbox` is refused in production |

## Plans

Plus, Pro and Lifetime are bought in the App Store and in Google Play. RevenueCat stands in between: it checks every payment with the store, hears of renewals and refunds, and tells our server (D63). Our server asks RevenueCat each time and believes nobody else. RevenueCat costs nothing up to $2,500 of sales in a month, then 1%.

The five products have the same names everywhere, and a store never lets anybody change them: `plus_monthly`, `plus_yearly`, `pro_monthly`, `pro_yearly` and `lifetime`.

**In the stores**

1. App Store Connect, *Business*: the Paid Apps agreement is active, with bank and tax. Not even test purchases work before. Only the owner of the account can do that.
2. App Store Connect, *Subscriptions*: one group "Moly" with the four subscriptions, Pro above Plus, so that a bigger plan takes the place of the smaller one. *In-App Purchases*: `lifetime`, non-consumable.
3. Google Play, the same later: each subscription with one base plan that renews by itself, and `lifetime` as a one-time product.

**At RevenueCat**, in the project "Moly"

4. *Apps and providers*: add the App Store app `app.moly.moly` with the in-app purchase key from App Store Connect (*Users and Access* ► *Integrations*), and let RevenueCat set up Apple's server notifications. Google Play later, with its service account.
5. *Product catalog*: the five products of each store. Every product belongs to the entitlement with the name of its plan: `plus`, `pro` or `lifetime`. Without it a lifetime purchase counts as paid back.
6. *Project settings* ► *General*: purchases are transferred to the new App User ID, the default. Somebody who starts over with another address keeps what they paid for.
7. *API keys*: a new secret key, **version V1**. It goes into `/opt/moly/secrets/MOLY_REVENUECAT_KEY`, and nowhere else:

   ```bash
   ssh ubuntu@SERVER 'sudo tee /opt/moly/secrets/MOLY_REVENUECAT_KEY > /dev/null' < THE-FILE
   ```
8. *Integrations* ► *Webhooks*: the address `https://DOMAIN/v1/purchases/news`, for production and sandbox. Its authorization header is the text in `/opt/moly/secrets/MOLY_REVENUECAT_HOOK`, which `deploy.sh` has made.

**Then**

9. The privacy policy and the privacy answers in the stores name RevenueCat.
10. `MOLY_BILLING=revenuecat` in `.env`, then `deploy.sh`. Without one of the two secrets the server doesn't start, and `deploy.sh` goes back by itself.
11. The app is built with `--dart-define=MOLY_STORE_KEY=appl_…` for iPhones and `goog_…` for Android, the public keys from *API keys*. Without one a build sells nothing.
12. Try it with TestFlight, where nobody really pays. Those purchases count on the real server as well, because Apple's reviewers buy in the same way. Try money back for Lifetime too: the plan has to be gone afterwards.

*Test webhook* at RevenueCat has to end with 200. When a payment can't be checked, the log says `RevenueCat can't be asked` and why.

**To switch it off** again: `MOLY_BILLING=off`. Nothing is on sale any more, and everybody keeps what they have until it ends. Renewals aren't heard of in that time, so this is for hours and not for weeks.

To try things out without any store there is RevenueCat's *Test Store*. Its key begins with `test_`, works only in debug builds, and the real server doesn't count what is bought there.

## Ads

Somebody may watch an ad for Hearts (D62). The server counts one only when Google has confirmed it with its signature. Before the first real one:

1. Moly is in the store, and AdMob has reviewed it. Until then AdMob shows hardly any ads.
2. The privacy policy, the README and the privacy answers in both stores name Google's ads. The app said "no ads" before.
3. AdMob, "Privacy & messaging": a message for Europe is published for both apps. Without it nobody there gets an ad.
4. The website of the developer, as named in the stores, has an `app-ads.txt` with the line that AdMob shows.
5. `MOLY_HEARTS=true` and `MOLY_ADS=true` in `.env`, then `deploy.sh`.
6. AdMob, each of the two ad units, "Server-side verification": `https://DOMAIN/v1/ads/verified`. Its button tries the address out, and the server has to run with the switch on for that.
7. The app is built with `--dart-define=MOLY_HEARTS=server --dart-define=MOLY_ADS=real`.

Nobody who works on Moly may watch or tap on real ads, not even once to try them: Google closes accounts for that. To try something out there is `MOLY_ADS=test`, with Google's own samples. They don't count on the real server, because it only knows our own ad units.

## Backups

Every hour the database is encrypted on the server and uploaded. S3 lists each copy for 7 days and keeps it hidden for another 7, in case someone overwrites it. The server can't read or delete them. So an erased account is really gone from the last backup after about 15 days. The privacy policy has to say so.

Moments, responses, sessions and codes are left out on purpose. So after a restore **everyone signs in again and sharing is paused** until each person turns it back on. Couples who separated after the backup would otherwise see each other again. Accounts deleted after the backup are deleted again, as long as the old database can still be read. If the server is lost completely, deletions asked for since the last hourly backup are lost with it.

```bash
age -d -i moly-backup.key moly-….dump.age | ssh ubuntu@SERVER sudo /opt/moly/restore.sh --replace
```

## Secrets

`setup.sh` makes the database password and `MOLY_SECRET` on the server, in `/opt/moly/secrets`, which only root can open. Containers get them as files, never as settings. `MOLY_SECRET` hashes codes and invites and encrypts push tokens: changing it makes those invalid, and people sign in again. It isn't in the backups. A new server simply gets a new one.

## What has been tried

On the development computer, with stand-ins for S3 and mail: HTTPS, limits, pairing, backup, restore and a damaged backup.

On the real server, 2026-12-29: creating everything with `provision.sh`, `setup.sh`, the first `deploy.sh`, a trusted Let's Encrypt certificate, closed ports and pages, and a restart (Moly answered again after 33 seconds). The server can log in to Gmail, and a backup reached S3 and could be opened with the key. **Not yet:** a code in a real mailbox, a restore on this server, and the way back to an older version.

## AWS Amplify

Not used for the server. It is an option later for the landing page, invitation pages, privacy policy and support page.

## Before a public release

- [ ] Data export ([TASKS.md](../../TASKS.md)). Account deletion works in the app, Google also wants a web page for it
- [ ] Privacy policy, terms and a support address
- [ ] Name check for "Moly" in both stores and trademark registers
- [ ] The application id `app.moly.moly` is final. It can't change after publishing
- [ ] Android upload key (the release build currently uses the debug key), Apple Developer account and a Mac
- [ ] The push keys of Apple and Google on the server (see "Pushes to iPhones" and "Pushes to Android phones")
- [ ] Restore a backup once on the real server
