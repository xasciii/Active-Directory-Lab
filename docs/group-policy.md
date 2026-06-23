# Group Policy

## What Group Policy does

Group Policy lets an administrator configure many domain computers and users from one place. Instead of visiting every desk to make the same setting, you create a policy, link it to the right OU, and Windows applies it during sign-in and startup. This is a core reason businesses use Active Directory.

```text
GPO link to Sales OU
        |
        v
Sales users sign in to a domain PC
        |
        +--> Sales drive mapping
        +--> Desktop restrictions

GPO link to Computers OU
        |
        +--> Local Administrators membership
```

Open **Group Policy Management** from Server Manager > Tools. Do not edit a policy before deciding who should receive it. Link user settings to user OUs and computer settings to computer OUs whenever practical.

## 1. Map the Sales drive using Group Policy Preferences

This is the recommended mapping method because it is easy to maintain and can target groups.

1. Right-click `ASC > Users > Sales` > **Create a GPO in this domain, and Link it here**.
2. Name it `GPO - Sales - Map S Drive`.
3. Right-click the GPO > Edit.
4. Go to User Configuration > Preferences > Windows Settings > Drive Maps.
5. Right-click > New > Mapped Drive.
6. Set Action to `Update`.
7. Set Location to `\\ASC-DC01\\Sales$`.
8. Set Drive Letter to `S:` and Label as `Sales Shared Files`.
9. Open the Common tab, tick **Item-level targeting**, then Targeting > New Item > Security Group.
10. Enter `ASC\\GG_Sales_Share_RW`.

On `ASC-CL01`, sign in as Alice, then run:

```powershell
gpupdate /force
gpresult /r
```

Sign out and sign in again. File Explorer should show `S:`. Group-based targeting means a Sales user gets the drive even if they use a different company computer.

## 2. Use the login script

The included script is useful for learning the older, still common approach. It has no comments and maps the same S drive.

1. On the server, open `\\ASC.local\\NETLOGON`.
2. Copy `scripts\\map-drives.bat` from this repository into that folder.
3. In Active Directory Users and Computers, open Alice’s Properties > Profile.
4. Enter `map-drives.bat` in **Logon script**.
5. Sign into the client as Alice and confirm `S:` appears.

Do not use the script and Group Policy Preferences for the same drive in a real deployment. Pick one method. For this lab, test each one separately so you understand both.

## 3. Configure a desktop restriction

Create and link a GPO to `ASC > Users > Sales` called `GPO - Sales - Desktop Restrictions`.

Edit it and go to User Configuration > Policies > Administrative Templates > Control Panel. Enable **Prohibit access to Control Panel and PC settings**.

Run `gpupdate /force` as Alice, then sign out and sign back in. Opening Settings should be blocked. This demonstrates that ordinary staff cannot change settings that could affect security or supportability. IT staff should not be placed in the Sales OU, so Daniel is unaffected.

To undo it, set the policy to Not Configured, run `gpupdate /force`, then sign out and back in.

## 4. Restrict and manage local Administrators

Regular users should not be local administrators: malware, accidental software installs, and unsupported changes have much more power when they are. Use a separate privileged group for the few staff who genuinely need administrative rights.

Create `GPO - Computers - Local Administrators` and link it to `ASC > Computers`.

Edit it:

1. Go to Computer Configuration > Preferences > Control Panel Settings > Local Users and Groups.
2. Right-click > New > Local Group.
3. Set Action to `Update` and Group name to `Administrators (built-in)`.
4. Under Members, add `ASC\\GG_IT_Local_Admins`.
5. Do not tick **Delete all member users** or **Delete all member groups** in this beginner lab; those settings can unexpectedly remove required access.

Run this as an administrator on `ASC-CL01`, then restart or run `gpupdate /force`:

```powershell
net localgroup Administrators
```

You should see `ASC\\GG_IT_Local_Admins`. Daniel can now administer that workstation through group membership; Alice cannot.

## 5. How to verify and troubleshoot a GPO

Run on the client while signed in as the affected user:

```powershell
gpupdate /force
gpresult /r
gpresult /h C:\Temp\gp-report.html
```

Open `C:\Temp\gp-report.html` and check Applied Group Policy Objects and Denied Group Policy Objects. The report usually tells you whether a wrong OU, security filter, WMI filter, or permissions problem is in play.

## GPO design rules to remember

- Use a clear name that says who it affects and what it does.
- Link only where needed; a domain-wide link is powerful and easy to misuse.
- Test with one pilot user or computer first.
- Keep Default Domain Policy for domain-wide account policies, rather than unrelated desktop settings.
- Document what you changed and how you tested it.
