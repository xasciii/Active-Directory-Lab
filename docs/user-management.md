# User Management

## Why companies use OUs and groups

An organisational unit (OU) is a folder-like container used to organise people and devices and target policies. A security group is a permission list. A good rule is: put users into groups, then give the groups access. This avoids manually changing permissions every time someone joins or leaves.

## 1. Create the ASC OU structure

Open **Active Directory Users and Computers**. Right-click `ASC.local` > New > Organizational Unit. Create:

```text
ASC.local
├── ASC
│   ├── Users
│   │   ├── Sales
│   │   ├── IT
│   │   └── HR
│   ├── Groups
│   └── Computers
```

In a larger organisation, OUs let IT apply different desktop policies to Sales and IT while keeping the domain understandable.

Move `ASC-CL01` from the default Computers container to `ASC > Computers` by right-clicking it and choosing Move.

## 2. Create users

In each departmental OU, right-click > New > User. Create these sample accounts:

| Display name | Sign-in name | Department |
|---|---|---|
| Alice Carter | `alice.carter` | Sales |
| Ben Hughes | `ben.hughes` | Sales |
| Chloe Patel | `chloe.patel` | HR |
| Daniel Reed | `daniel.reed` | IT |

Set a temporary password, tick **User must change password at next logon**, and leave Password never expires unticked. In each user’s Properties > Organization tab, add the department and job title.

This mirrors onboarding: HR or a manager supplies identity details, IT gives a temporary credential, and the employee chooses a private password on first use.

## 3. Create security groups

In `ASC > Groups`, create Global, Security groups:

| Group | Purpose |
|---|---|
| `GG_Sales_Users` | Sales department membership |
| `GG_HR_Users` | HR department membership |
| `GG_IT_Users` | IT department membership |
| `GG_Sales_Share_RW` | Modify access to the Sales share |
| `GG_IT_Local_Admins` | Local administrator access on selected computers |

Add Alice and Ben to `GG_Sales_Users` and `GG_Sales_Share_RW`; Chloe to `GG_HR_Users`; Daniel to `GG_IT_Users` and `GG_IT_Local_Admins`.

The `GG_` prefix means Global Group. A naming convention makes permission reviews less mysterious six months later.

## 4. Create a shared Sales folder

On `ASC-DC01`, create `C:\Shares\Sales`. Right-click it > Properties > Sharing > Advanced Sharing. Share it as `Sales$` (the `$` hides it from casual browsing). In Share Permissions, remove Everyone and add `GG_Sales_Share_RW` with Change and Read.

On the Security tab, add `GG_Sales_Share_RW` with Modify, Read & Execute, List Folder Contents, Read, and Write. Retain SYSTEM and Administrators Full control.

The effective access is the most restrictive combination of Share and NTFS permissions. In real businesses, groups let a manager ask for “Sales access” without IT editing a folder for every individual.

Test while signed into the client as Alice:

```powershell
net use S: \\ASC-DC01\Sales$
```

Create a harmless test text file, then delete it.

## 5. Daily account support tasks

### Reset a password

In Active Directory Users and Computers, right-click a user > Reset Password. Set a temporary password and tick **User must change password at next logon**. Tell the user their temporary password through an approved separate channel; never place it in a ticket comment or ordinary email.

### Unlock an account

Right-click user > Properties > Account. If Account is locked out is selected, clear it and apply. First ask what device or saved credential may be repeatedly using the old password; otherwise the account can lock again immediately.

### Disable leavers

For a simulated leaver, disable rather than delete the account first: right-click > Disable Account. Remove them from access groups and record the change. Real organisations keep accounts temporarily for audit, mailbox, and manager decisions.

## 6. Configure password and lockout policy

Open **Group Policy Management** > Forest: ASC.local > Domains > ASC.local. Right-click **Default Domain Policy** > Edit. Go to Computer Configuration > Policies > Windows Settings > Security Settings > Account Policies.

Set these lab values:

| Setting | Value |
|---|---|
| Enforce password history | 10 passwords remembered |
| Maximum password age | 90 days |
| Minimum password age | 1 day |
| Minimum password length | 12 characters |
| Password must meet complexity requirements | Enabled |
| Account lockout threshold | 5 invalid attempts |
| Account lockout duration | 15 minutes |
| Reset account lockout counter after | 15 minutes |

Domain password policy belongs at the domain level because every domain account needs consistent rules. Test carefully with a spare account, not the only administrator account.
