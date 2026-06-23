# Active Directory Home Lab: ASC.local

An end-to-end Active Directory lab for learning core Windows Server administration in VirtualBox. The lab models a small company, ASC, and covers domain services, DNS, user and group administration, domain-joined endpoints, Group Policy, shared-drive access, and practical troubleshooting.

## Overview

This project uses two virtual machines on an isolated VirtualBox internal network.

| Virtual machine | Hostname | Role | IP address |
|---|---|---|---|
| Windows Server 2022 or later | `ASC-DC01` | Domain Controller, DNS server, file server | `192.168.50.10` |
| Windows 11 Pro, Education, or Enterprise | `ASC-CL01` | Domain-joined client workstation | `192.168.50.20` |

Domain: `ASC.local`  
Network: `192.168.50.0/24`  
VirtualBox internal network: `ASC-Lab`

```text
                     Internal Network: ASC-Lab
                         192.168.50.0/24

      +--------------------------------+       +--------------------------+
      | ASC-DC01                       |       | ASC-CL01                 |
      | Windows Server                 |       | Windows 11               |
      | 192.168.50.10                  |<----->| 192.168.50.20            |
      | AD DS, DNS, SYSVOL, shares     |       | Domain client            |
      +--------------------------------+       +--------------------------+
                         ASC.local
```

## What you will practise

- Installing and promoting a Windows Server domain controller
- Configuring Active Directory-integrated DNS
- Building organisational units, user accounts, groups, and computer objects
- Joining a Windows 11 workstation to an Active Directory domain
- Managing passwords, account lockouts, access groups, and leavers
- Applying domain password and account-lockout policies
- Creating Group Policies for drive mapping, desktop restrictions, and local administrators
- Configuring a shared folder and testing group-based access
- Diagnosing common DNS, authentication, domain-join, and Group Policy problems

## Prerequisites

- A Windows PC with VirtualBox installed
- 16 GB RAM recommended
- At least 80 GB available storage
- Windows Server evaluation ISO
- Windows 11 Pro, Education, or Enterprise ISO

Windows 11 Home cannot join an Active Directory domain.

## Documentation

Follow the guides in this order.

1. [Setup Guide](docs/setup-guide.md) - build the virtual machines, configure networking, install AD DS and DNS, and join the client to the domain.
2. [User Management](docs/user-management.md) - create the ASC company structure, users, security groups, shared folder, and password policy.
3. [Group Policy](docs/group-policy.md) - configure mapped drives, desktop restrictions, login scripts, and local administrator control.
4. [Troubleshooting](docs/troubleshooting.md) - diagnose the issues most likely to appear in the lab.

## Repository structure

```text
.
├── README.md
├── docs/
│   ├── setup-guide.md
│   ├── user-management.md
│   ├── group-policy.md
│   └── troubleshooting.md
└── scripts/
    └── map-drives.bat
```

## Included script

`scripts/map-drives.bat` maps the Sales shared folder to `S:` for the login-script exercise. The Group Policy guide explains where to place and test it. Do not use it alongside the Group Policy Preferences mapping for the same drive; test each method separately.

## Safe lab use

This is an isolated learning environment, not a production configuration. Keep the VirtualBox network internal, use unique lab passwords, and do not commit credentials, product keys, virtual disks, ISO files, VM exports, or snapshots.

## License

No licence has been selected for this repository. Add one before publishing if you want to define how other people may use your work.
