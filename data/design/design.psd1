@{
    # Narrative for the Design tab of the policy catalogue (docs/index.html).
    #
    # Everything else on the Design tab (the funnel, the persona views, the applicability matrix,
    # the design checks and the policy register) is generated from the policy scripts.
    # Only the text that cannot be derived from code lives here.
    #
    # Position: "Before" places a section above the funnel, "After" places it below the design checks.
    # Body:     one string per paragraph. A string that starts with "- " is a bullet.
    #           Text between backticks is shown as code.
    # After editing, run scripts/build_policy_catalogue.ps1 and commit the regenerated docs/index.html.
    Sections = @(
        @{
            Id       = "purpose"
            Title    = "Purpose"
            Position = "Before"
            Body     = @(
                "This design describes how the Conditional Access policies in this repository work together. It is written to be lifted into a Solution Design: the model is explained first, and every statement about a policy further down is read from the policy scripts, so the design and the deployed configuration cannot drift apart."
                "The policies are defined as code and deployed through Microsoft Graph. Each policy is created in report-only mode and is switched on per tenant after its effect has been reviewed."
            )
        }
        @{
            Id       = "principles"
            Title    = "Design principles"
            Position = "Before"
            Body     = @(
                "- Every sign-in is evaluated against every policy whose assignments match it. All matching policies must be satisfied, and a block in any one of them wins."
                "- Policies are grouped by persona: who is signing in decides which group of policies applies. The policy number shows the group."
                "- One policy has one purpose. A requirement is expressed as a small policy that can be reviewed, excluded from, and switched on by itself."
                "- Break-glass accounts are excluded from every other policy and are covered by policies of their own, so a mistake in any other policy cannot lock the tenant out."
                "- Every policy has its own exclusion group, so an exception applies to one policy and never to the whole set."
                "- Named locations, authentication strengths and groups are referenced by name and resolved when the policy is deployed. No tenant-specific identifier is stored in the repository."
            )
        }
        @{
            Id       = "personas"
            Title    = "Personas"
            Position = "After"
            Body     = @(
                "- Break-glass: members of the two emergency access groups."
                "- Admins: accounts that hold one of the Microsoft Entra admin roles listed under Admin roles in the catalogue. The role has to be active. A role that an account is only eligible for does not count until it is activated."
                "- Internals: every user who is not a guest or external user type and does not hold one of the listed admin roles."
                "- Guests and external: accounts selected by guest or external user type, such as B2B collaboration guests and service provider users."
                "The personas are not four separate populations. The same account can move between them or sit in two at once."
                "- Handover between Internals and Admins: the internal policies exclude the listed admin roles. An internal user is covered by the internal policies until one of those roles is activated. From that point the admin policies apply and the internal policies that exclude the roles no longer do."
                "- Stack of Guests and Admins: the guest policies do not exclude admin roles. A guest who holds one of the listed admin roles in this tenant must satisfy the guest policies and the admin policies together."
                "- An account that holds an admin role outside the listed roles is treated as an internal user."
            )
        }
        @{
            Id       = "numbering"
            Title    = "Numbering and naming"
            Position = "After"
            Body     = @(
                "- CA000 to CA099: Global. Baseline policies for everyone."
                "- CA100 to CA149: Admins."
                "- CA150 to CA199: Break-glass."
                "- CA200 to CA299: Internals."
                "- CA300 to CA399: Guests and external."
                "- CA800 to CA899: Custom, reserved for tenant-specific policies."
                "A display name follows the pattern ``CA###-{Apps}:{Control}-For:{Who}-When:{Condition}``. The number and the display name identify a policy in a tenant and are not changed once a policy has been deployed."
            )
        }
        @{
            Id       = "exclusions"
            Title    = "Exclusions and emergency access"
            Position = "After"
            Body     = @(
                "- Each policy excludes its own group, named ``EID-SEC-U-A-CAP-{CA###}-Exclude``. The groups are created empty. Adding an account to one is a recorded exception to that single policy."
                "- The two break-glass groups are excluded from every policy outside the break-glass range. Each break-glass account is covered by its own policy, which requires a custom authentication strength."
                "- Two restricted management administrative units are created for the exclusion groups and the break-glass accounts, so that changes to them can be limited to administrators scoped to the unit. The units are created empty and are populated per tenant."
            )
        }
        @{
            Id       = "rollout"
            Title    = "Tiers and rollout"
            Position = "After"
            Body     = @(
                "- Core is the baseline set that every tenant receives. Advanced is the full set, including policies that need Microsoft Entra ID P2 or managed devices."
                "- A policy is created in report-only mode. Its effect is reviewed in the sign-in logs before it is switched on."
                "- The deployment can be run again at any time. A policy that is still in report-only mode is updated from the repository. A policy that has been switched on or off is never modified."
            )
        }
        @{
            Id       = "limits"
            Title    = "Assumptions and limits of this view"
            Position = "After"
            Body     = @(
                "- The persona views show which policies have a persona in scope through their user assignments. Whether a policy then acts on a particular sign-in depends on its conditions: the application, device, location, client and risk."
                "- The views assume the per-policy exclusion groups are empty."
                "- The funnel shows how many policies sit at each stage. It does not show sign-in volumes; the repository holds no sign-in data."
                "- The policies target users. Workload identities are not covered by this policy set."
                "- A guest is matched on the roles they hold in this tenant, not on roles in their home tenant."
            )
        }
    )
}
