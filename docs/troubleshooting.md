# Troubleshooting

## First principle: start with DNS

Active Directory relies on DNS to find domain controllers. A client can often ping the server by IP address but still fail to join or sign in if DNS points somewhere else. On all domain members, the preferred DNS server should be `192.168.50.10`.

Useful checks:

```powershell
ipconfig /all
ipconfig /flushdns
nslookup ASC-DC01.ASC.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.ASC.local
ping 192.168.50.10
```

## Common problems and fixes

| Symptom | Likely cause | What to do |
|---|---|---|
| Client cannot resolve `ASC-DC01.ASC.local` | Client uses public or router DNS | Set its preferred DNS to `192.168.50.10`, then run `ipconfig /flushdns` |
| `ASC.local` cannot be found during domain join | DNS service or AD DNS records are missing | On DC, open DNS Manager; check the `ASC.local` zone and restart DNS service if needed |
| Domain join says credentials are wrong | Incorrect username format or password | Use `ASC\\Administrator` or `Administrator@ASC.local`; check Caps Lock and reset only if necessary |
| Domain join says network path not found | VMs are on different VirtualBox networks or firewall/network issue | Confirm both adapters use Internal Network `ASC-Lab`, ping `192.168.50.10` |
| User cannot sign in after joining | User does not exist, is disabled, locked, or has not used a domain sign-in format | Check user status in ADUC and sign in as `ASC\\username` |
| Account locks immediately after unlock | Old password saved on another device, app, mapped drive, or scheduled task | Disconnect sessions, update saved credentials, reset password, then unlock |
| Password reset works but user is still rejected | User is using cached credentials or typing old password | Confirm network connection and domain format, then ask them to use the new temporary password |
| S: drive is missing | GPO did not apply, share permissions deny access, or user is not in group | Run `gpresult /r`, check group membership, test `\\ASC-DC01\\Sales$` directly |
| GPO restriction does not apply | GPO linked to wrong OU or user has not signed out/in | Confirm the user/computer object’s OU, run `gpupdate /force`, then sign out/in |
| GPO is denied | Security filtering or permissions issue | In Group Policy Management, confirm Authenticated Users can read/apply or configure the intended group correctly |
| IT user is not a local admin | Computer-side GPO has not refreshed, or the group is wrong | Check `gpresult /r` as admin and `net localgroup Administrators` on client |
| Time-related authentication errors | Client and server clocks differ too much | Synchronise date/time and time zone; Kerberos authentication is sensitive to large time differences |

## Domain join diagnostic flow

```text
Cannot join ASC.local
        |
        v
Can client ping 192.168.50.10?
   | yes                         | no
   v                             v
Does nslookup resolve DC?     Check VirtualBox network name,
   | yes          | no          IP address and adapter state
   v              v
Check credentials   Set DNS to 192.168.50.10,
and server health   flush DNS, check DNS service/zone
```

## Detailed DNS repair checklist

On `ASC-CL01`:

1. Confirm the IP is `192.168.50.20` and DNS is `192.168.50.10` with `ipconfig /all`.
2. Run `ipconfig /flushdns` and then `ipconfig /registerdns`.
3. Run `nslookup ASC-DC01.ASC.local`.

On `ASC-DC01`:

1. Open Services and confirm **DNS Server** and **Active Directory Domain Services** are running.
2. Open DNS Manager and check Forward Lookup Zones > `ASC.local`.
3. Check that `_msdcs`, `_sites`, `_tcp`, and `_udp` records exist. These special records help computers locate AD services.
4. Run `dcdiag /test:dns /v` from an elevated Command Prompt.

## When a policy will not apply

Ask four questions in order:

1. Is the user or computer object in the OU where the GPO is linked?
2. Is the GPO link enabled and is the GPO itself enabled?
3. Does the intended account have permission to read and apply the GPO?
4. Does `gpresult /h C:\Temp\gp-report.html` show it as applied or denied, and why?

Avoid guessing. Capture the result, change one thing, refresh policy, then test again. This makes your troubleshooting repeatable and is exactly the habit that earns trust on a support team.

## Recovery practices

- Always retain one known working domain admin account.
- Take a snapshot before major lab changes.
- Record changed passwords safely; never put real passwords in GitHub.
- Test risky GPOs on a small OU first.
- If locked out of a domain account, sign in to the server with the local Directory Services Restore Mode process only when you fully understand it; for this lab, use a separate working admin account instead.
