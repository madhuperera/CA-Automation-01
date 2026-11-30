# CA302 - Require MFA for B2B Collaboration Guests

## Policy Overview

| Attribute | Value |
|-----------|-------|
| **Policy ID** | CA302 |
| **Display Name** | CA302-AllApps:RequireMFA-For:B2BCollaborationGuests-When:AnyNetwork |
| **State** | Reporting Only (`enabledForReportingButNotEnforced`) |
| **Category** | External/Guest Access Control - Authentication |

---

## Business Objective

Require multi-factor authentication for B2B collaboration guest users accessing any application, from any network. The policy has no conditions: there is no location, device, or client app exception.

## Security Rationale

- **Threat Mitigated**: Credential compromise of B2B collaboration guest accounts
- **Attack Scenario**: Attacker obtains B2B guest credentials and attempts to sign in
- **Control Type**: Preventive (MFA via built-in control)
- **Risk Level**: High

---

## Policy Conditions

### Users
- **Included Guest/External Types**: `b2bCollaborationGuest`
- **External Tenants**: All (membershipKind = all)
- **Exclusion Groups**:
  - `EID-SEC-U-A-CAP-CA302-Exclude`
  - `EID-SEC-U-A-ROLE-EmergencyBreakGlassAccount1`
  - `EID-SEC-U-A-ROLE-EmergencyBreakGlassAccount2`

### Applications
- **Scope**: All Applications
- **Client App Types**: All

### Locations
- Not configured (applies from any network, including the trusted countries)

---

## Grant Controls

| Control | Setting |
|---------|--------|
| **Operator** | OR |
| **Grant Type** | Multi-Factor Authentication (`builtInControls = "mfa"`) |

---

## User Impact
- B2B collaboration guests must complete MFA when accessing resources from any location
- Setup: Guest users must register an MFA method (10–20 minutes)

---

## Dependent Resources

None. The policy does not use a named location.

---

## Relationship to Other Policies

- **CA301** blocks B2B collaboration guests outside the trusted countries (`CL002`). CA302 then requires MFA for every sign-in that is not blocked, including sign-ins from inside the trusted countries.

---

## Testing Checklist

- [ ] B2B guests are prompted for MFA on sign-in from any location, including the trusted countries
- [ ] The deployed policy shows no location condition
- [ ] Break-glass accounts excluded and functional

---

## References

- **B2B Collaboration**: [Azure AD B2B](https://learn.microsoft.com/en-us/azure/active-directory/external-identities/what-is-b2b)

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-12-10 | Initial documentation |
| 1.1 | 2026-03-27 | Corrected: policy requires MFA for B2B guests using builtInControls (not authentication strength) |
| 1.2 | 2026-06-18 | Corrected: CL002 location exclusion does not take effect as scripted; policy applies MFA from all locations |
| 1.3 | 2026-11-30 | Fixed: removed the unused location condition from the creation script. The policy has no conditions; the requirement (MFA from every location) is unchanged |
