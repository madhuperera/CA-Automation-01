# CA106 - Block Unsupported Device Platforms for Admins

## Policy Overview

| Attribute | Value |
|-----------|-------|
| **Policy ID** | CA106 |
| **Display Name** | CA106-AllApps:Block-For:Admins-When:UnsupportedDeviceType |
| **State** | Reporting Only (`enabledForReportingButNotEnforced`) |
| **Category** | Device Management - Unsupported Platforms |

---

## Business Objective

Block accounts that hold an admin role from signing in on an unsupported or unknown device platform (anything that is not Windows, macOS, iOS, Android, or Linux), so that privileged access is only possible from a platform that can be secured.

## Security Rationale

- **Threat Mitigated**: Privileged access from unknown or untrusted device types
- **Attack Scenario**: Attacker with admin credentials signs in from a custom or unrecognised operating system to avoid the device-based policies
- **Control Type**: Preventive (blocks access from unsupported platforms)
- **Risk Level**: High (admin accounts)

This is the admin counterpart of **CA201**, which applies the same block to internal users. CA201 excludes the admin roles, so without CA106 an account with an active admin role would not be covered.

---

## Policy Conditions

### Users
- **Scope**: 15 built-in admin roles (the same set as the other admin policies)
- **Excluded**: Break-glass groups and policy exclusion group (`EID-SEC-U-A-CAP-CA106-Exclude`)

### Applications
- **Scope**: All Applications
- **Client App Types**: All

### Locations
- Not configured (applies from any network)

### Devices
- **Included**: All platforms
- **Excluded**: Windows, macOS, iOS, Android, Linux (the supported platforms)
- **Effect**: Blocks any platform that is not in the excluded list

---

## Grant Controls

| Control | Setting |
|---------|---------|
| **Operator** | OR |
| **Grant Type** | Block (`builtInControls = "block"`) |

---

## Relationship to Other Policies

- **CA201** blocks unsupported platforms for internal users and excludes the admin roles. CA106 covers those roles.
- **CA306** applies the same block to guests and external users.
- A guest who holds one of the admin roles is in scope of both CA106 and CA306.

---

## User Impact

- Admins on Windows, macOS, iOS, Android, or Linux: no impact
- Admins on any other platform are blocked
- The device platform is taken from the sign-in's user agent. A client that does not report a recognised platform is treated as unsupported

---

## Testing Checklist

- [ ] Policy deployed in report-only mode
- [ ] Sign-in logs reviewed for admin sign-ins from unrecognised platforms
- [ ] Admin tools and scripts that sign in as an admin user are checked for an unrecognised platform
- [ ] Break-glass accounts are unaffected

---

## References

- **Device platforms**: [Conditional Access: Conditions, device platforms](https://learn.microsoft.com/entra/identity/conditional-access/concept-conditional-access-conditions#device-platforms)
- **Block unsupported platforms**: [Block access for unknown or unsupported device platform](https://learn.microsoft.com/entra/identity/conditional-access/policy-all-users-device-unknown-unsupported)

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-11-30 | Initial version. Admin counterpart of CA201 |
