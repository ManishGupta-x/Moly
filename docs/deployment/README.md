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

## Going back

The expansion adds seven database changes, V7 to V13. They only allow more, or add a table or a column, so the version before them runs on the same database. **Never go back by deleting people's data.**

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
| `MOLY_BILLING` | off, and not passed on by `compose.yaml` | A real shop is built and prices are approved. `sandbox` is refused in production |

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
- [ ] Firebase project and Apple push key, for faster widget updates
- [ ] Restore a backup once on the real server
