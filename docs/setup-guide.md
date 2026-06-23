# Setup Guide

## Goal

Create a small company domain where one Windows Server machine controls sign-in, names, policies, and shared resources for a Windows 11 client. Businesses centralise these jobs so they can onboard staff consistently and secure many computers without configuring each one by hand.

## Before you start

You need a Windows PC with VirtualBox, at least 16 GB RAM if possible, 80 GB free storage, a Windows Server evaluation ISO, and a Windows 11 **Pro, Education, or Enterprise** ISO. Windows 11 Home cannot join an Active Directory domain.

VirtualBox uses an **Internal Network** so the lab VMs can talk to each other but are separated from your home network. If you also want updates, temporarily add a second NAT adapter to each VM. Keep the internal adapter in place; that is the lab network.

## 1. Create the internal network adapters

For both virtual machines, open **Settings > Network > Adapter 1**:

1. Enable Network Adapter.
2. Set **Attached to** to `Internal Network`.
3. Set the name to `ASC-Lab` on both machines.
4. Leave Promiscuous Mode as Deny and Cable Connected enabled.

The identical network name is the virtual switch that connects the server and client.

## 2. Build the domain controller VM

Create a VM called `ASC-DC01` with these sensible lab settings:

| Setting | Recommended value |
|---|---|
| Type | Microsoft Windows |
| Version | Windows 2022/2025 (64-bit) |
| Memory | 4096 MB minimum |
| Processors | 2 |
| Disk | 60 GB dynamically allocated VDI |
| Network | Internal Network: `ASC-Lab` |

Install Windows Server using **Desktop Experience**. Set a strong local Administrator password. After signing in, rename the computer:

1. Open Server Manager > Local Server.
2. Click the computer name.
3. Select Change, enter `ASC-DC01`, restart.

## 3. Give the server a static address

Domain controllers need predictable addresses. If their address changes, clients may ask the wrong machine for DNS or sign-in information.

1. Open Control Panel > Network and Internet > Network Connections.
2. Right-click Ethernet > Properties > Internet Protocol Version 4 > Properties.
3. Enter:

| Field | Value |
|---|---|
| IP address | `192.168.50.10` |
| Subnet mask | `255.255.255.0` |
| Default gateway | leave blank for an internal-only lab |
| Preferred DNS server | `192.168.50.10` |

Open Command Prompt and run:

```powershell
ipconfig /all
```

Confirm the address is correct before continuing.

## 4. Install Active Directory Domain Services and DNS

1. In Server Manager, select **Manage > Add Roles and Features**.
2. Choose Role-based or feature-based installation.
3. Select `ASC-DC01`.
4. Tick **Active Directory Domain Services** and accept the required features.
5. Tick **DNS Server**.
6. Continue through the wizard and select Install.
7. Click the notification flag, then **Promote this server to a domain controller**.
8. Choose **Add a new forest** and enter `ASC.local`.
9. Keep the suggested functional levels, tick DNS, and choose a Directory Services Restore Mode password.
10. Accept the NetBIOS name `ASC`, use default database paths, complete prerequisites, and install.

The server restarts. Sign in as `ASC\\Administrator`. At this point the server is the source of truth for accounts in the lab and DNS is able to locate it by name.

## 5. Check the domain and DNS

Open **Tools > Active Directory Users and Computers**. You should see `ASC.local`. Open **Tools > DNS** and expand Forward Lookup Zones. You should see `ASC.local`.

Run these checks in an elevated Command Prompt:

```powershell
hostname
nslookup ASC-DC01.ASC.local
nslookup ASC.local
```

Each lookup should resolve to `192.168.50.10`.

## 6. Build the Windows 11 client

Create `ASC-CL01` with 4096 MB RAM, 2 processors, a 64 GB dynamically allocated disk, and Adapter 1 set to the `ASC-Lab` internal network. Install Windows 11, complete setup using a local temporary administrator, and rename it to `ASC-CL01`.

Set IPv4 manually:

| Field | Value |
|---|---|
| IP address | `192.168.50.20` |
| Subnet mask | `255.255.255.0` |
| Default gateway | leave blank for an internal-only lab |
| Preferred DNS server | `192.168.50.10` |

Do **not** use a public DNS server such as 8.8.8.8 on the domain client. Public DNS cannot find the special AD service records that tell a computer where its domain controller is.

Test from the client:

```powershell
ping 192.168.50.10
nslookup ASC-DC01.ASC.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.ASC.local
```

## 7. Join Windows 11 to ASC.local

1. On `ASC-CL01`, open Settings > System > About.
2. Select Domain or workgroup, then Change.
3. Choose **Domain** and enter `ASC.local`.
4. When prompted, use `ASC\\Administrator` and the domain Administrator password.
5. Restart when asked.
6. At the sign-in screen, choose Other user and sign in with `ASC\\Administrator` once to confirm the join.

In Active Directory Users and Computers, look in the default **Computers** container. You should see `ASC-CL01`. You will move it to the correct OU in the next guide.

## Snapshot checkpoint

Shut down `ASC-DC01` cleanly and create a VirtualBox snapshot called `Domain controller working`. A snapshot is useful before experiments, but it is not a replacement for a real backup. Avoid restoring old domain-controller snapshots after making many changes unless this is purely a disposable lab.
