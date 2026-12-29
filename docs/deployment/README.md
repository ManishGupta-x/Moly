# Deployment

**Nothing is deployed.** Creating the server costs money and needs the owner's yes (decision D17 in [DECISIONS.md](../../DECISIONS.md)). The files are in [infrastructure/production](../../infrastructure/production).

```text
phone ──HTTPS──► Caddy ──► Moly API ──► PostgreSQL 18        one Lightsail server, Mumbai, 2 GB
                              │              └── encrypted backup every hour ──► S3
                              └── sign-in codes ──► Amazon SES
```

## Cost

| | US$ a month |
|---|---|
| Lightsail server: 2 GB, 2 vCPU, 60 GB disk, 1.5 TB traffic, fixed address | 12.00 |
| Backups in S3, sign-in emails through SES (about 0.10 to 0.16 per 1,000) | well under 1 |
| Cost alerts | 0 |
| Domain, paid yearly to a registrar | not covered by AWS credits |

The AWS account is on the free plan with US$100 in credits, and Lightsail, SES and S3 are on the credits' list of covered services (read in the console on 2026-12-29). From January that is about US$75 until the plan ends on **29 June 2027**. After that date:

- Without an upgrade to the paid plan, AWS stops access and deletes everything 90 days later.
- With the upgrade, the remaining credits are used until 29 December 2027. Then the server costs about US$12 a month plus tax.

**Decide by the end of May 2027.** Never switch on "advanced features" in the AWS console by accident: that upgrades the account and can't be undone.

## What the owner needs first

- [ ] A domain, bought **outside** AWS, so it survives if the AWS account closes. Release builds contain the address `api.<domain>`, so it has to stay the same
- [ ] An email address for alerts
- [ ] An SSH key on the development computer: `ssh-keygen -t rsa -b 4096`. Lightsail accepts no other kind
- [ ] A backup key, made on the development computer: `age-keygen -o moly-backup.key`. It prints the public half (`age1…`). **Keep the file in two safe places away from the server.** Without it no backup can be read

## First deployment

1. **Create the resources.** Open CloudShell in the AWS console, Mumbai region, upload `provision.sh` and run it with the four values named at its top. It asks once more before anything costs money, and stops if the server isn't exactly US$12. It creates the cost alerts first, then server, address, firewall, backup storage, SES sender and server alarm. If it stops after "2/6 server", the server already costs money: finish the remaining commands from the script by hand, or delete the server in the Lightsail console.
2. **Confirm the emails** AWS sends to the alert address. Alarms are silent until then.
3. **Set the DNS records** it prints. Don't add an AAAA record: the server has IPv4 only.
4. **Create two keys in the console:** an access key for the IAM user `moly-backup`, and SMTP credentials on the SES page. Keep them out of files and chats. The next step asks for them.
5. **Prepare the server.** Fill in `.env` afterwards, using `.env.example` as the guide.
   ```bash
   scp -r infrastructure/production ubuntu@SERVER:
   ssh -t ubuntu@SERVER 'sudo production/setup.sh && sudo nano /opt/moly/.env'
   ```
6. **Start Moly** from the development computer. On Windows, run this inside WSL.
   ```bash
   infrastructure/production/deploy.sh ubuntu@SERVER
   ```
7. **Check it.** `https://api.<domain>/health` answers `UP`. `sudo systemctl start moly-backup` finishes without an error, and the file is in S3.
8. **Ask AWS for SES production access.** Until AWS agrees, codes only reach addresses verified in SES. The form wants a website address, and AWS usually answers within a few days.
9. **Watch it from outside.** A free uptime service on `/health`, and optionally `BACKUP_PING_URL`, which raises an alarm when backups stop.
10. **Build the app** against the final address:
    ```bash
    flutter build appbundle --release --dart-define=MOLY_API=https://api.<domain>
    ```

## Running it

| | |
|---|---|
| New version | `deploy.sh ubuntu@SERVER`. Makes a backup first and goes back by itself if the new version doesn't start |
| Go back one version | `deploy.sh ubuntu@SERVER VERSION`, only if the database didn't change in between |
| Logs | `sudo docker compose -f /opt/moly/compose.yaml logs --tail 100 api` |
| SSH stops working | Your home address has changed. Use the browser terminal in the Lightsail console, or update the rule for port 22 there |
| System updates | Install themselves. A needed restart happens at 03:30 Indian time |

## Backups

Every hour the database is encrypted on the server and uploaded. S3 lists each copy for 7 days and keeps it hidden for another 7, in case someone overwrites it. The server can't read or delete them. So an erased account is really gone from the last backup after about 15 days. The privacy policy has to say so.

Moments, responses, sessions and codes are left out on purpose. So after a restore **everyone signs in again and sharing is paused** until each person turns it back on. Couples who separated after the backup would otherwise see each other again. Accounts deleted after the backup are deleted again, as long as the old database can still be read. If the server is lost completely, deletions asked for since the last hourly backup are lost with it.

```bash
age -d -i moly-backup.key moly-….dump.age | ssh ubuntu@SERVER sudo /opt/moly/restore.sh --replace
```

## Secrets

`setup.sh` makes the database password and `MOLY_SECRET` on the server, in `/opt/moly/secrets`, which only root can open. Containers get them as files, never as settings. `MOLY_SECRET` hashes codes and invites and encrypts push tokens: changing it makes those invalid, and people sign in again. It isn't in the backups. A new server simply gets a new one.

## What has been tried

The whole stack ran on the development computer with stand-ins for S3 and mail: HTTPS, limits, pairing, backup, restore and a damaged backup. `setup.sh` ran in a clean Ubuntu 24.04 container. **Not tried:** the AWS commands against a real account, a public certificate, SES, and `deploy.sh` over a real connection.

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
