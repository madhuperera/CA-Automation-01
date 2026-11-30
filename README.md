<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:1d4ed8,100:38bdf8&height=180&section=header&text=CA-Automation-01&fontSize=42&fontColor=ffffff&animation=fadeIn&fontAlignY=35&desc=Entra%20ID%20Conditional%20Access%20%7C%20PowerShell%20%7C%20Microsoft%20Graph%20%7C%20Security%20Baseline&descAlignY=55&descSize=15" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Entra%20ID-2563eb?style=for-the-badge&logo=microsoftazure&logoColor=white" />
  <img src="https://img.shields.io/badge/Conditional%20Access-Automation-0f766e?style=for-the-badge&logo=microsoft&logoColor=white" />
  <img src="https://img.shields.io/badge/PowerShell-Required-2E76C7?style=for-the-badge&logo=powershell&logoColor=white" />
  <img src="https://img.shields.io/badge/Microsoft%20Graph-API-0891b2?style=for-the-badge&logo=microsoft&logoColor=white" />
</p>

<h2 align="center">Conditional Access policy automation for Microsoft Entra ID</h2>

<p align="center">
  Infrastructure-as-Code style deployment for Conditional Access policies, named locations, security groups, and baseline identity controls.
</p>

---

## What this repository does

`CA-Automation-01` provides PowerShell-based automation for deploying Microsoft Entra ID Conditional Access policies using Microsoft Graph.

The repository is designed around a simple model:

```text
Define policies as code
        ↓
Store policy definitions in Git
        ↓
Deploy through a controlled PowerShell entry point
        ↓
Validate in report-only mode
        ↓
Move to enforcement after review
```

The main goal is to make Conditional Access deployments more consistent, reviewable, repeatable, and easier to maintain across Microsoft 365 tenants.

---

## Quick navigation

<p align="center">
  <a href="#architecture">
    <img src="https://img.shields.io/badge/Architecture-View-1d4ed8?style=for-the-badge" />
  </a>
  <a href="#deployment-tiers">
    <img src="https://img.shields.io/badge/Deployment%20Tiers-Core%20%7C%20Advanced-0f766e?style=for-the-badge" />
  </a>
  <a href="#how-to-run">
    <img src="https://img.shields.io/badge/How%20to%20Run-PowerShell-2E76C7?style=for-the-badge" />
  </a>
  <a href="#policy-catalogue">
    <img src="https://img.shields.io/badge/Policy%20Catalogue-CA001%20to%20CA307-334155?style=for-the-badge" />
  </a>
</p>

---

## Key capabilities

<table>
  <tr>
    <td width="50%">
      <h3>Policy-as-code</h3>
      <p>Conditional Access policies are defined as PowerShell files under <code>data/ca_policies/</code>, making them version-controlled and reviewable.</p>
    </td>
    <td width="50%">
      <h3>Microsoft Graph deployment</h3>
      <p>Policies, named locations, and supporting groups are created or updated through Microsoft Graph PowerShell commands.</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>Core and Advanced modes</h3>
      <p>Deploy only the baseline Core controls or deploy the full Advanced policy set for more mature environments.</p>
    </td>
    <td width="50%">
      <h3>Dynamic ID resolution</h3>
      <p>Group and named location IDs are resolved at runtime, avoiding hardcoded tenant-specific object IDs.</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>Exclusion group model</h3>
      <p>Each policy receives a dedicated exclusion group using the <code>EID-SEC-U-A-CAP-{CA###}-Exclude</code> naming pattern.</p>
    </td>
    <td width="50%">
      <h3>Break-glass protection</h3>
      <p>Emergency access groups are created first and excluded from Conditional Access policies to reduce lockout risk.</p>
    </td>
  </tr>
</table>

---

## Architecture

### Execution flow

```text
main_script.ps1
      │
      ▼
Connect to Microsoft Graph
      │
      ▼
Check required service principals
data/service_principals/*.psd1
(pauses and asks before creating one)
      │
      ▼
Create authentication strengths
data/auth_strengths/*.psd1
      │
      ▼
Create authentication contexts
data/auth_contexts/*.psd1
      │
      ▼
Create named locations
data/known_locations/*.psd1
      │
      ▼
Create administrative units
data/admin_units/*.psd1
      │
      ▼
Create break-glass groups
Emergency access exclusions
      │
      ▼
Create policy exclusion groups
EID-SEC-U-A-CAP-{CA###}-Exclude
      │
      ▼
Create or update Conditional Access policies
data/ca_policies/{CA###}/*.ps1
```

### Why the order matters

| Step | Reason |
|---|---|
| Service principal check before everything | It is the only step that can pause to ask a question, so it runs while the operator is still at the keyboard. Policies that target a missing application are skipped rather than failed |
| Authentication strengths first | Break-glass account policies reference custom strength IDs that must exist before policies are deployed |
| Authentication contexts second | Policies that enforce step-up authentication reference context IDs that must exist before policies are deployed |
| Named locations third | Policies may reference country or IP-based locations |
| Administrative units fourth | The units are independent of the policies; they are created before the groups they are intended to protect |
| Break-glass groups fifth | Emergency access exclusions must exist before policies are deployed |
| Exclusion groups sixth | Each policy needs a dedicated exclusion group |
| Policies last | Policies depend on all supporting objects being available |

---

## Repository structure

```text
CA-Automation-01/
│
├── README.md
│
├── data/
│   ├── admin_units/
│   │   ├── AU001.psd1
│   │   └── AU002.psd1
│   │
│   ├── design/
│   │   └── design.psd1
│   │
│   ├── ca_policies/
│   │   ├── CA001/
│   │   ├── CA002/
│   │   ├── CA003/
│   │   ├── ...
│   │   └── CA307/
│   │
│   ├── auth_contexts/
│   │   ├── C01.psd1
│   │   ├── C02.psd1
│   │   ├── C03.psd1
│   │   └── C04.psd1
│   │
│   ├── auth_strengths/
│   │   ├── AS01.psd1
│   │   └── AS02.psd1
│   │
│   ├── known_locations/
│   │   ├── CL001.psd1
│   │   ├── CL002.psd1
│   │   ├── CL003.psd1
│   │   ├── CL004.psd1
│   │   └── CL005.psd1
│   │
│   ├── service_principals/
│   │   └── SP001.psd1
│   │
│   └── policy_tiers.psd1
│
├── docs/
│   └── index.html
│
├── scripts/
│   ├── build_policy_catalogue.ps1
│   ├── create_admin_units.ps1
│   ├── create_auth_contexts.ps1
│   ├── create_auth_strengths.ps1
│   ├── create_break_glass_groups.ps1
│   ├── create_ca_policies.ps1
│   ├── create_groups.ps1
│   ├── create_known_locations.ps1
│   ├── create_service_principals.ps1
│   ├── deployment_helpers.ps1
│   ├── main_script.ps1
│   └── policy_catalogue_template.html
│
└── Templates/
    └── CAPolicy_Skeleton.ps1
```

---

## Deployment tiers

This repository supports two deployment modes.

<table>
  <tr>
    <td width="50%">
      <h3>Core mode</h3>
      <p>Baseline Conditional Access controls intended for standard tenant onboarding and minimum identity security posture.</p>
      <p><strong>Use when:</strong></p>
      <ul>
        <li>Deploying to a new tenant</li>
        <li>Starting with a controlled baseline</li>
        <li>Minimising user impact during initial rollout</li>
      </ul>
    </td>
    <td width="50%">
      <h3>Advanced mode</h3>
      <p>Full Conditional Access deployment including additional device, session, risk-based, and service provider controls.</p>
      <p><strong>Use when:</strong></p>
      <ul>
        <li>The tenant has stronger security requirements</li>
        <li>Device management is mature</li>
        <li>Entra ID P2 features are available</li>
      </ul>
    </td>
  </tr>
</table>

### Core policies

| Persona | Policies |
|---|---|
| Global | CA001, CA002, CA004, CA005 |
| Admins | CA102, CA104, CA105, CA106, CA151, CA152 |
| Internals | CA201, CA205, CA206, CA209, CA218, CA220 |
| Guests & External | CA300, CA301, CA302, CA303, CA304, CA306, CA307 |

### Advanced policies

| Persona | Policies | Notes |
|---|---|---|
| Global | CA003 | Admin portal blocking |
| Admins | CA103 | Phishing-resistant MFA |
| Internals | CA200 | App protection policy on mobile devices |
| Internals | CA202, CA203, CA204, CA207, CA208 | Device and session controls |
| Internals | CA210, CA211, CA212 | Sign-in risk controls; requires Entra ID P2 |
| Internals | CA213, CA214, CA215 | User risk controls; requires Entra ID P2 |
| Internals | CA216, CA217 | Platform-specific device controls |
| Internals | CA219 | Phishing-resistant MFA |
| Internals | CA221 | Sign-in frequency of 7 days |
| Internals | CA222 | Token protection on Windows devices |
| Guests & External | CA305 | Compliant device requirement for service provider admin access |

---

## Policy numbering model

Each policy number range maps to a user persona or policy category.

| Range | Persona | Description |
|---|---|---|
| CA000–CA099 | Global | Foundational controls applied broadly across the tenant |
| CA100–CA149 | Admins | Privileged access hardening for admin roles |
| CA150–CA152 | Break-glass | Emergency access account protections |
| CA200–CA299 | Internals | Internal user controls for devices, risk, apps, and sessions |
| CA300–CA399 | Guests & External | Controls for B2B guests, service providers, and external users |
| CA800–CA899 | Custom | Targeted policies for specific groups or special scenarios |

### Numbering guidance

For new pilot controls within an existing persona, start from the top of that range and work backwards.

Example:

```text
Internal user pilot policies:
CA299
CA298
CA297
```

For one-off or targeted group policies, use the `CA800` range to avoid polluting the main persona ranges.

---

## How to run

### 1. Clone the repository

```powershell
git clone https://github.com/madhuperera/CA-Automation-01.git
```

### 2. Open PowerShell as Administrator

Administrator mode is recommended.

### 3. Navigate to the scripts folder

```powershell
cd .\CA-Automation-01\scripts
```

### 4. Run the deployment

Deploy all policies using the default Advanced mode:

```powershell
.\main_script.ps1
```

Deploy only the Core baseline:

```powershell
.\main_script.ps1 -Mode Core
```

### Deployment modes

| Mode | Policies deployed | Use case |
|---|---|---|
| Advanced | All policies | Full deployment for mature environments |
| Core | Baseline policies only | New tenant onboarding or minimum security baseline |

The Core policy list is defined in:

```text
data/policy_tiers.psd1
```

### Re-run behaviour

The deployment is safe to run again against a tenant that has already been deployed and tuned.

| Object | State in the tenant | Action |
|---|---|---|
| Conditional Access policy | Does not exist | Created from the repository definition |
| Conditional Access policy | Exists in report-only mode | Updated from the repository definition |
| Conditional Access policy | Exists and is switched on or off | Skipped. The policy is never modified |
| Conditional Access policy | Renamed in the repository and still under its old name in the tenant | Treated as the same policy: updated (and renamed) if it is in report-only mode, otherwise skipped. A second policy is never created |
| Authentication strength | Exists with the same name | Skipped |
| Authentication context | Id or name already in use | Skipped |
| Named location | Exists with the same name | Skipped |
| Administrative unit | Exists with the same name | Skipped |
| Security group | Exists with the same name | Skipped |
| Service principal | Exists | Skipped |
| Service principal | Does not exist | The deployment pauses and asks. Created only after a `Y` answer; otherwise it and the policies that need it are skipped |

A policy in report-only mode is replaced by the repository definition, so manual changes made to a report-only policy in the portal are overwritten.

### Deployment report

At the end of each run, `main_script.ps1` prints a summary of what was created, updated, skipped, or failed, with the reason for each skipped or failed item. Security groups are not included in the report.

The full list is saved as a CSV file in the folder the script is run from (the current working directory), not the folder the script is stored in:

```text
CA-Deployment_{TenantId}_{yyyyMMdd-HHmmss}.csv
```

Files matching `CA-Deployment_*.csv` are excluded from Git because the file name identifies the tenant.

---

## Permissions required

The signed-in account must be able to consent to and use the following Microsoft Graph permissions:

| Permission | Purpose |
|---|---|
| Policy.Read.All | Read Conditional Access policy state |
| Policy.ReadWrite.ConditionalAccess | Create and update Conditional Access policies |
| Group.ReadWrite.All | Create and update security groups |
| Application.Read.All | Read application and service principal references |
| AuthenticationContext.ReadWrite.All | Create and update authentication context class references |
| LicenseAssignment.Read.All | Read subscribed licences to verify Entra ID P2 before deploying risk-based policies |
| AdministrativeUnit.ReadWrite.All | Create administrative units. The signed-in account also needs the Privileged Role Administrator or Global Administrator role |

One further permission is requested only on demand:

| Permission | When it is requested |
|---|---|
| Application.ReadWrite.All | Only when a required service principal (for example Microsoft Intune Enrollment, used by CA220) is missing and you answer `Y` to the prompt to create it. This triggers a second sign-in. The account also needs the Application Administrator, Cloud Application Administrator or Global Administrator role |

---

## Script responsibilities

<table>
  <tr>
    <td width="35%"><strong>Script</strong></td>
    <td><strong>Purpose</strong></td>
  </tr>
  <tr>
    <td><code>main_script.ps1</code></td>
    <td>Entry point. Connects to Microsoft Graph, confirms tenant context, executes sub-scripts in dependency order, and produces the deployment report.</td>
  </tr>
  <tr>
    <td><code>deployment_helpers.ps1</code></td>
    <td>Shared functions used by the other scripts. Holds the create, update, or skip rules for Conditional Access policies and records results for the deployment report.</td>
  </tr>
  <tr>
    <td><code>build_policy_catalogue.ps1</code></td>
    <td>Documentation only. Reads every policy script without connecting to a tenant and regenerates the browsable policy catalogue at <code>docs/index.html</code>, using <code>policy_catalogue_template.html</code> for the layout.</td>
  </tr>
  <tr>
    <td><code>create_service_principals.ps1</code></td>
    <td>Checks that the Microsoft applications listed under <code>data/service_principals/</code> have a service principal in the tenant. If one is missing, the deployment pauses and asks whether to create it. Existing ones are left unchanged.</td>
  </tr>
  <tr>
    <td><code>create_auth_strengths.ps1</code></td>
    <td>Discovers <code>.psd1</code> files under <code>data/auth_strengths/</code> and creates custom authentication strength policies that do not exist. Existing ones are left unchanged.</td>
  </tr>
  <tr>
    <td><code>create_auth_contexts.ps1</code></td>
    <td>Discovers <code>.psd1</code> files under <code>data/auth_contexts/</code> and creates authentication context class references that do not exist. Existing ones are left unchanged.</td>
  </tr>
  <tr>
    <td><code>create_known_locations.ps1</code></td>
    <td>Discovers <code>.psd1</code> files under <code>data/known_locations/</code> and creates named locations that do not exist. Existing ones are left unchanged.</td>
  </tr>
  <tr>
    <td><code>create_break_glass_groups.ps1</code></td>
    <td>Creates emergency access groups used as break-glass exclusions.</td>
  </tr>
  <tr>
    <td><code>create_groups.ps1</code></td>
    <td>Creates one exclusion group per Conditional Access policy folder.</td>
  </tr>
  <tr>
    <td><code>create_ca_policies.ps1</code></td>
    <td>Discovers and executes policy creation scripts under <code>data/ca_policies/</code>.</td>
  </tr>
  <tr>
    <td><code>create_admin_units.ps1</code></td>
    <td>Creates the administrative units defined under <code>data/admin_units/</code>. The units are created empty; the script never changes their membership.</td>
  </tr>
</table>

---

## Policy definition pattern

Each policy lives in its own folder:

```text
data/ca_policies/{CA###}/
```

Each policy folder should contain:

| File | Purpose |
|---|---|
| `CA###_Creation.ps1` | Policy definition and create/update logic |
| `ReadMe.md` | Business rationale, testing guidance, exclusions, and control summary |

### Standard policy pattern

```powershell
# 1. Define policy parameters
$PolicyID = "CA00X"
$DisplayName = "$PolicyID-{ThreatControl}-For:{Users}-When:{Conditions}"
$State = "enabledForReportingButNotEnforced"

# 2. Resolve group IDs dynamically
$ExcludedGroupIds = @()

foreach ($Group in $ExcludedGroups)
{
    $GroupId = Get-MgGroup -Filter "displayName eq '$Group'" | Select-Object -ExpandProperty Id

    if ($GroupId)
    {
        $ExcludedGroupIds += $GroupId
    }
}

# 3. Resolve named location IDs if required
foreach ($Location in $IncludedLocations)
{
    $LocationId = Get-MgIdentityConditionalAccessNamedLocation -Filter "displayName eq '$Location'"
}

# 4. Create or update the policy
$Params = @{
    displayName = $DisplayName
    state       = $State
    conditions  = @{
    }
    grantControls = @{
    }
}

# Deploy-CAPolicy is defined in scripts/deployment_helpers.ps1.
# It creates the policy if missing, updates it if it is in report-only mode,
# and skips it if it is switched on or off.
Deploy-CAPolicy -DisplayName $DisplayName -Params $Params
```

---

## Policy catalogue

A browsable version of this catalogue is published at **[sonitlo.icu/CA-Automation-01](https://sonitlo.icu/CA-Automation-01/)**. It lists every policy with its users, target resources, conditions, and controls, and can be filtered by category, tier, control, and condition.

The page has a second tab, **[Design](https://sonitlo.icu/CA-Automation-01/#design)**, which shows how the policies work together. It is laid out as a document and can be printed to PDF as the basis of a Solution Design, with a cover page, contents, numbered sections and a version stamp.

| Section | What it shows |
|---|---|
| Summary | A plain-language account of what the design does, what people will notice, and what it needs |
| Policy funnel | Every sign-in, the Global baseline, the persona split, the policies that always apply and those that apply only in a given situation, and the outcome. Break-glass accounts run in their own lane beside the funnel |
| Control coverage | Which policies deliver each control to each persona |
| Applicability matrix | Every policy against every persona |
| Design checks | Each rule of the model tested against the policy scripts, with the exceptions listed |
| Rollout and prerequisites | Core and Advanced as two phases, with what each policy needs beyond Entra ID P1 |
| Tenant deployment status | Load a `CA-Deployment_*.csv` report to see what the last run did. The file is read in the browser only and is never uploaded |
| Policy register | Each policy with its design intent, scope, conditions and controls |

A "View as" bar selects a persona and a tier for the whole tab, and "Copy a link to this view" gives an address that opens the tab in the same state. Selecting a policy anywhere on the tab opens its detail in a side panel.

Everything except the explanatory text is derived from the policy scripts. The text is kept in [`data/design/design.psd1`](data/design/design.psd1). The summary there names policy numbers, so review it when one of those policies changes.

The same page is stored in the repository as [`docs/index.html`](docs/index.html) and can be opened in a browser after cloning.

The page is generated from the policy scripts and must not be edited by hand. After adding or changing a policy, named location, authentication strength, authentication context, administrative unit, or the design text, regenerate it and commit the result:

```powershell
./scripts/build_policy_catalogue.ps1
```

The script does not connect to Microsoft Graph and makes no changes to any tenant.

<details>
<summary><strong>Global — Foundational controls</strong></summary>

| Policy | Display name | Description | Docs |
|---|---|---|---|
| CA001 | `CA001-AllApps:Block-For:Global-When:UnknownLocations&BouvetIsland` | Blocks access from unknown locations and Bouvet Island | [ReadMe](data/ca_policies/CA001/ReadMe.md) |
| CA002 | `CA002-AzureManagement:RequireMFA-For:Global-When:AnyNetwork` | Requires MFA for Azure Management access | [ReadMe](data/ca_policies/CA002/ReadMe.md) |
| CA003 | `CA003-AdminPortals:Block-For:Global-When:AnyNetwork` | Blocks non-admin users from admin portals | [ReadMe](data/ca_policies/CA003/ReadMe.md) |
| CA004 | `CA004-AllApps:Block-For:Global-When:DeviceCodeAuthTransfer` | Blocks device code authentication transfer flow | [ReadMe](data/ca_policies/CA004/ReadMe.md) |
| CA005 | `CA005-AllApps:Block-For:Global-When:DeviceCodeFlow` | Blocks device code flow authentication | [ReadMe](data/ca_policies/CA005/ReadMe.md) |

</details>

<details>
<summary><strong>Admins — Privileged access</strong></summary>

| Policy | Display name | Description | Docs |
|---|---|---|---|
| CA102 | `CA102-AllApps:RequireMFA-For:Admins-When:AnyNetwork` | Requires MFA for all admin role holders | [ReadMe](data/ca_policies/CA102/ReadMe.md) |
| CA103 | `CA103-AllApps:PhishingResistantMFA-For:Admins-When:AnyNetwork` | Requires phishing-resistant MFA for admins | [ReadMe](data/ca_policies/CA103/ReadMe.md) |
| CA104 | `CA104-AllApps:SessionFrequency-For:Admins-When:AnyNetwork` | Enforces 4-hour sign-in frequency for admin sessions | [ReadMe](data/ca_policies/CA104/ReadMe.md) |
| CA105 | `CA105-AllApps:Block-For:Admins-When:LegacyProtocols` | Blocks legacy authentication protocols for admins | [ReadMe](data/ca_policies/CA105/ReadMe.md) |
| CA106 | `CA106-AllApps:Block-For:Admins-When:UnsupportedDeviceType` | Blocks unsupported device platforms for admins | [ReadMe](data/ca_policies/CA106/ReadMe.md) |
| CA151 | `CA151-AllApps:AuthStrength-For:EmergencyBreakGlassAccount1-When:AnyNetwork` | Enforces authentication strength for break-glass account 1 | [ReadMe](data/ca_policies/CA151/ReadMe.md) |
| CA152 | `CA152-AllApps:AuthStrength-For:EmergencyBreakGlassAccount2-When:AnyNetwork` | Enforces authentication strength for break-glass account 2 | [ReadMe](data/ca_policies/CA152/ReadMe.md) |

</details>

<details>
<summary><strong>Internals — Standard users</strong></summary>

| Policy | Display name | Description | Docs |
|---|---|---|---|
| CA200 | `CA200-O365:RequireAppProtectionPolicy-For:AllUsers-When:OnMobileDevices` | Requires app protection policy for Office 365 on mobile | [ReadMe](data/ca_policies/CA200/ReadMe.md) |
| CA201 | `CA201-AllApps:Block-For:Internals-When:UnsupportedDeviceType` | Blocks unsupported device platforms | [ReadMe](data/ca_policies/CA201/ReadMe.md) |
| CA202 | `CA202-SecurityInformation:RequireMFAorCompliant-For:Internals-When:OutsideOfOffice` | Requires MFA for security information registration from outside trusted office locations and non-compliant devices | [ReadMe](data/ca_policies/CA202/ReadMe.md) |
| CA203 | `CA203-AllApps:SessionFrequency-For:Internals-When:OnUnmanagedDevices` | Enforces sign-in frequency on unmanaged devices | [ReadMe](data/ca_policies/CA203/ReadMe.md) |
| CA204 | `CA204-AllApps:ManagedDevice-For:Internals-When:AnyNetwork` | Blocks unmanaged devices | [ReadMe](data/ca_policies/CA204/ReadMe.md) |
| CA205 | `CA205-AllApps:Block-For:Internals-When:LegacyProtocols` | Blocks legacy authentication protocols | [ReadMe](data/ca_policies/CA205/ReadMe.md) |
| CA206 | `CA206-AllApps:RequireMFA-For:Internals-When:AnyNetwork` | Requires MFA for internal users | [ReadMe](data/ca_policies/CA206/ReadMe.md) |
| CA207 | `CA207-AllApps:RequirePasswordless-For:Internals-When:AnyNetwork` | Requires passwordless authentication | [ReadMe](data/ca_policies/CA207/ReadMe.md) |
| CA208 | `CA208-O365:RequireManagedDevice-For:Internals-When:OnWindowsDevices` | Blocks non-company Windows devices from Office 365 | [ReadMe](data/ca_policies/CA208/ReadMe.md) |
| CA209 | `CA209-EntraJoin:RequireMFA-For:Internals-When:AnyNetwork` | Requires MFA to register or join a device in Microsoft Entra ID | [ReadMe](data/ca_policies/CA209/ReadMe.md) |
| CA210 | `CA210-AllApps:RequireMFA-For:Internals-When:RiskySignIn:Low` | Requires MFA for low sign-in risk | [ReadMe](data/ca_policies/CA210/ReadMe.md) |
| CA211 | `CA211-AllApps:RequireMFA+EverySignIn-For:Internals-When:RiskySignIn:Medium` | Requires MFA and every-time reauthentication for medium sign-in risk | [ReadMe](data/ca_policies/CA211/ReadMe.md) |
| CA212 | `CA212-AllApps:Block-For:Internals-When:RiskySignIn:High` | Blocks high-risk sign-ins | [ReadMe](data/ca_policies/CA212/ReadMe.md) |
| CA213 | `CA213-AllApps:RequireMFA-For:Internals-When:RiskyUser:Low` | Requires MFA for low user risk | [ReadMe](data/ca_policies/CA213/ReadMe.md) |
| CA214 | `CA214-AllApps:RequireMFA+EverySignIn-For:Internals-When:RiskyUser:Medium` | Requires MFA and every-time reauthentication for medium user risk | [ReadMe](data/ca_policies/CA214/ReadMe.md) |
| CA215 | `CA215-AllApps:RequireMFA+PwdReset+EverySignIn-For:Internals-When:RiskyUser:High` | Requires MFA, password reset, and every-time reauthentication for high user risk | [ReadMe](data/ca_policies/CA215/ReadMe.md) |
| CA216 | `CA216-O365:RequireCompliantDevice-For:Internals-When:OnWindowsDevices` | Requires compliant Windows device for Office 365 | [ReadMe](data/ca_policies/CA216/ReadMe.md) |
| CA217 | `CA217-O365:Block-For:Internals-When:OnmacOSDevices` | Blocks Office 365 access from macOS devices | [ReadMe](data/ca_policies/CA217/ReadMe.md) |
| CA218 | `CA218-AllApps:Block-For:Internals-When:OutsideOfTrustedCountries` | Blocks internal users from outside trusted countries | [ReadMe](data/ca_policies/CA218/ReadMe.md) |
| CA219 | `CA219-AllApps:PhishingResistantMFA-For:Internals-When:AnyNetwork` | Requires phishing-resistant MFA for internal users | [ReadMe](data/ca_policies/CA219/ReadMe.md) |
| CA220 | `CA220-IntuneEnrollment:RequireMFA+EverySignIn-For:Internals-When:AnyNetwork` | Requires MFA every time for Microsoft Intune enrolment | [ReadMe](data/ca_policies/CA220/ReadMe.md) |
| CA221 | `CA221-AllApps:SessionFrequency7Days-For:Internals-When:AnyNetwork` | Requires internal users to reauthenticate every 7 days | [ReadMe](data/ca_policies/CA221/ReadMe.md) |
| CA222 | `CA222-EXO+SPO+Teams:RequireTokenProtection-For:Internals-When:OnWindowsDevices` | Requires token protection for Exchange Online, SharePoint Online and Teams on Windows | [ReadMe](data/ca_policies/CA222/ReadMe.md) |

</details>

<details>
<summary><strong>Guests & External — B2B and service providers</strong></summary>

| Policy | Display name | Description | Docs |
|---|---|---|---|
| CA300 | `CA300-AllApps:Block-For:UnallowedGuestTypes-When:AnyNetwork` | Blocks unallowed external user types | [ReadMe](data/ca_policies/CA300/ReadMe.md) |
| CA301 | `CA301-AllApps:Block-For:B2BCollaborationGuests-When:OutsideOfTrustedCountries` | Blocks B2B guests from outside trusted countries | [ReadMe](data/ca_policies/CA301/ReadMe.md) |
| CA302 | `CA302-AllApps:RequireMFA-For:B2BCollaborationGuests-When:AnyNetwork` | Requires MFA for B2B collaboration guests | [ReadMe](data/ca_policies/CA302/ReadMe.md) |
| CA303 | `CA303-AllApps:Block-For:ServiceProviderUsers-When:OutsideOfTrustedCountries` | Blocks service provider users from outside trusted countries | [ReadMe](data/ca_policies/CA303/ReadMe.md) |
| CA304 | `CA304-AllApps:RequireMFA-For:ServiceProviderUsers-When:AnyNetwork` | Requires MFA for service provider users | [ReadMe](data/ca_policies/CA304/ReadMe.md) |
| CA305 | `CA305-AdminPortals:RequireCompliant-For:ServiceProviderUsers-When:AnyNetwork` | Requires compliant device for service provider admin portal access | [ReadMe](data/ca_policies/CA305/ReadMe.md) |
| CA306 | `CA306-AllApps:Block-For:AllGuests-When:UnsupportedDeviceType` | Blocks guest and external users from unsupported devices | [ReadMe](data/ca_policies/CA306/ReadMe.md) |
| CA307 | `CA307-AllApps:Block-For:AllGuests-When:LegacyProtocols` | Blocks legacy authentication for guest and external users | [ReadMe](data/ca_policies/CA307/ReadMe.md) |

</details>

---

## Known locations

Named locations define geographic or IP-based conditions used by Conditional Access policies.

Named location definitions are stored here:

```text
data/known_locations/
```

### Country-based location example

```powershell
@{
    "@odata.type" = "#microsoft.graph.countryNamedLocation"
    DisplayName = "CL001-CN-B-M365Apps-AllUsers-UnknownLocations&BouvetIsland"
    CountriesAndRegions = @("BV")
    IncludeUnknownCountriesAndRegions = $true
}
```

### IP-based location example

```powershell
@{
    "@odata.type" = "#microsoft.graph.ipNamedLocation"
    DisplayName = "CL005-IP-A-AllApps-InternalUsers-TrustedLocations"
    IsTrusted = $true
    IpRanges = @(
        @{ CidrAddress = "10.0.0.0/24" }
    )
}
```

### Naming convention

```text
CL{nnn}-{Type}-{Description}
```

Examples:

```text
CL001-CN-B-M365Apps-AllUsers-UnknownLocations&BouvetIsland
CL005-IP-A-AllApps-InternalUsers-TrustedLocations
```

---

## Development workflows

### Add a new Conditional Access policy

1. Create a policy folder.

```powershell
New-Item -Path ".\data\ca_policies\CA123" -ItemType Directory
```

2. Copy the policy template.

```powershell
Copy-Item ".\Templates\CAPolicy_Skeleton.ps1" ".\data\ca_policies\CA123\CA123_Creation.ps1"
```

3. Define the policy parameters.

```powershell
$PolicyID = "CA123"
$DisplayName = "CA123-AllApps:RequireMFA-For:ExampleUsers-When:ExampleCondition"
$State = "enabledForReportingButNotEnforced"
```

4. Include standard exclusions.

```powershell
$ExcludedGroups = @(
    "EID-SEC-U-A-CAP-CA123-Exclude"
    "EID-SEC-U-A-ROLE-EmergencyBreakGlassAccount1"
    "EID-SEC-U-A-ROLE-EmergencyBreakGlassAccount2"
)
```

5. Add a policy `ReadMe.md`.

The policy documentation should explain:

- Why the policy exists
- Which users or personas it targets
- Which threats or risks it mitigates
- Which exclusions are configured
- How it should be tested before enforcement

6. Deploy in report-only mode first.

```powershell
.\scripts\main_script.ps1
```

7. Review sign-in logs and Conditional Access insights.

8. Move the policy to enforcement only after validation.

```powershell
$State = "enabled"
```

---

## Safe and unsafe changes

<table>
  <tr>
    <td width="50%">
      <h3>Safe changes</h3>
      <ul>
        <li>Changing policy state after validation</li>
        <li>Adding groups to policy-specific exclusions</li>
        <li>Updating named locations</li>
        <li>Updating policy documentation</li>
        <li>Adjusting conditions after controlled testing</li>
      </ul>
    </td>
    <td width="50%">
      <h3>Unsafe changes</h3>
      <ul>
        <li>Removing break-glass exclusions</li>
        <li>Deleting policy folders without planning rollback</li>
        <li>Hardcoding tenant-specific object IDs</li>
        <li>Changing Graph query logic without test deployment</li>
        <li>Enabling new controls without report-only validation</li>
      </ul>
    </td>
  </tr>
</table>

---

## Risk-based policy prerequisite

Risk-based Conditional Access policies require Entra ID P2.

This applies to policies such as:

```text
CA210
CA211
CA212
CA213
CA214
CA215
```

The scripts validate P2 support by checking subscribed SKUs and service plans for:

```text
AAD_PREMIUM_P2
```

---

## Troubleshooting

| Issue | What to check |
|---|---|
| Permission errors | Confirm Graph permissions and administrator consent |
| Wrong tenant | Disconnect from Graph and reconnect using the correct account |
| Group not found | Confirm policy folders exist before running group creation |
| Location ID resolution fails | Validate `.psd1` files with `Import-PowerShellDataFile` |
| Policy does not update | Confirm the display name matches exactly, and check the deployment report: policies that are switched on or off are skipped by design |
| Risk policy fails | Confirm Entra ID P2 is available and enabled |
| Policy impact uncertainty | Leave the policy in report-only mode and review sign-in logs |

---

## Key principles

<table>
  <tr>
    <td width="50%">
      <h3>Infrastructure-as-Code</h3>
      <p>Conditional Access policies and named locations are stored in Git for review, tracking, rollback, and repeatability.</p>
    </td>
    <td width="50%">
      <h3>Idempotency</h3>
      <p>Scripts check for existing resources and are designed to be safe to run multiple times.</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>Progressive enforcement</h3>
      <p>Policies should be deployed in report-only mode first and enforced only after validation.</p>
    </td>
    <td width="50%">
      <h3>Break-glass priority</h3>
      <p>Emergency access groups are always treated as a priority exclusion to reduce lockout risk.</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>Dynamic resolution</h3>
      <p>Group and location IDs are resolved dynamically at runtime instead of being hardcoded.</p>
    </td>
    <td width="50%">
      <h3>Strict sequencing</h3>
      <p>Supporting objects are created before policies to avoid dependency failures during deployment.</p>
    </td>
  </tr>
</table>

---

## References

- [Microsoft Graph Conditional Access API](https://learn.microsoft.com/en-us/graph/api/resources/conditionalaccess-overview)
- [Named locations in Conditional Access](https://learn.microsoft.com/en-us/entra/identity/conditional-access/location-condition)
- [Plan a Conditional Access deployment](https://learn.microsoft.com/en-us/entra/identity/conditional-access/plan-conditional-access)

---

<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f766e,100:1d4ed8&height=110&section=footer" />
</p>
