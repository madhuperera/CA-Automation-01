# CA209 - Require MFA to Register or Join a Device

## Policy Overview

| Attribute | Value |
|-----------|-------|
| **Policy ID** | CA209 |
| **Display Name** | CA209-EntraJoin:RequireMFA-For:Internals-When:AnyNetwork |
| **Previous Display Name** | CA209-DeviceEnrollment:RequireMFA-For:Internals-When:OutsideOfOffice (until version 1.4) |
| **State** | Reporting Only (`enabledForReportingButNotEnforced`) |
| **Category** | Identity Security - Device Registration |

---

## Business Objective

Require internal users to complete MFA when they register a device with Microsoft Entra ID or join a device to it, from any network. This is the step that gives a device an identity in the tenant.

Enrolling a device into Microsoft Intune is a separate step and is covered by **CA220**.

## Security Rationale

- **Threat Mitigated**: Unauthorized device registration using compromised credentials
- **Attack Scenario**: Attacker with stolen user credentials registers their own device from an external location to maintain persistent access
- **Control Type**: Preventive (requires MFA before a device is registered or joined)
- **Risk Level**: Medium-High

---

## Policy Conditions

### Users
- **Scope**: All Users
- **Excluded**:
  - All guest/external user types (internalGuest, b2bCollaborationGuest, b2bCollaborationMember, b2bDirectConnectUser, otherExternalUser, serviceProvider)
  - Admin roles (15 built-in admin role IDs)
  - Break-glass groups and policy exclusion group (`EID-SEC-U-A-CAP-CA209-Exclude`)

### User Actions
- **Trigger**: `urn:user:registerdevice` (the "Register or join devices" user action)

### Locations
- Not configured (applies from any network, including office locations)

---

## Grant Controls

| Control | Setting |
|---------|---------|
| **Operator** | OR |
| **Grant Type** | Require MFA |

---

## User Impact
- MFA is required to register or join a device from any network location
- Admin roles are excluded. No admin policy covers device registration at present
- Guest users are excluded

---

## Dependent Resources

None. The policy does not use a named location.

---

## Renaming an Existing Policy

This policy was previously named `CA209-DeviceEnrollment:RequireMFA-For:Internals-When:OutsideOfOffice`. The old name suggested Intune enrolment and an office exception; the policy has neither.

The deployment looks for the policy under the old name as well as the new one, so a second policy is never created:

- A policy that is still in report-only mode is updated on the next run, which renames it.
- A policy that is switched on or off is never modified. The run report shows it as skipped. Rename it in the Microsoft Entra admin center to `CA209-EntraJoin:RequireMFA-For:Internals-When:AnyNetwork`.

The exclusion group `EID-SEC-U-A-CAP-CA209-Exclude` is unchanged.

---

## Testing Checklist

- [ ] Internal users are prompted for MFA when registering or joining a device, from any location
- [ ] Admin roles are excluded
- [ ] Guest users are excluded
- [ ] Break-glass accounts excluded and functional

---

## References

- **Device Registration**: [Device Registration in Entra ID](https://learn.microsoft.com/en-us/entra/identity/devices/overview)
- **Conditional Access User Actions**: [User Actions](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-cloud-apps#user-actions)

---

## Related Policies

| Policy ID | Relationship | Purpose |
|-----------|--------------|---------|
| CA220 | Complementary | Requires MFA every time for Microsoft Intune enrolment. CA209 covers Microsoft Entra device registration and join |

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-12-10 | Initial documentation |
| 1.1 | 2026-03-27 | Corrected: policy is for device enrollment MFA outside office (not device compliance for all users) |
| 1.2 | 2026-06-18 | Corrected: no location exclusion is configured in the creation script; policy applies from all locations |
| 1.3 | 2026-11-15 | Added Related Policies section (CA220) |
| 1.4 | 2026-11-30 | Renamed to `CA209-EntraJoin:RequireMFA-For:Internals-When:AnyNetwork`. Removed the redundant all-locations condition. The requirement is unchanged |
