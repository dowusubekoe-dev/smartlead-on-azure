# Day 11 — what I did, step by step

Built by Muse on 2026-12-03 at Derek's direction. Every step below was
verified live as it ran. Repo: smartlead-on-azure, commit d3ab698 (rewritten from 5f426d1 in the 2026-12-04 history scrub).

## Step 0 — State check before touching anything

1. Confirmed the Azure CLI session in WSL was on the right subscription:
   "Azure Subscription 1" (c6172d8a-a519-4c63-8386-9acbb8979c82).
2. Confirmed Day 10 was still intact: `curl` to the app's /health
   returned 200, and `az containerapp show` showed ca-smartlead with its
   user-assigned identity (id-smartlead) and no env vars or secrets.
3. Ran `terraform plan` in terraform/ before any change: **"No changes."**
   The baseline was clean, so anything after this point is Day 11's work.

## Step 1 — Inventoried the secrets (did not assume the list)

4. Read the live app config: no env vars, no secrets on the container app.
5. Read the app code (_crewsite-smartlead): it reads exactly one
   environment value, `DATABASE_URL` (app/database.py), which is unset in
   Azure, so the app runs its SQLite default. A grep for webhook, secret,
   api_key and token across app/*.py returned nothing: the app does not
   validate any secret today.
6. Conclusion, recorded in notes.md: the only real secret in the whole
   SmartLead system is the **n8n webhook header secret** (the
   X-Webhook-Secret value from 2026-11-29). The database and Redis
   credentials in the design doc do not exist yet; they arrive on Day 12.

## Step 2 — Wrote the Key Vault Terraform

7. Created `terraform/keyvault.tf` from the guide's own block
   (kv-derek-smartlead, Standard SKU, RBAC authorization on, purge
   protection off for the lab), with two adaptations, both commented in
   the file and recorded in notes.md:
   - The guide pointed the Secrets User grant at the container app's
     `identity[0].principal_id`. The app has **no system-assigned
     identity** (Day 10 used UserAssigned only), so the grant targets
     `azurerm_user_assigned_identity.smartlead` instead, the same
     principal that already holds AcrPull.
   - Added a second grant: **Key Vault Secrets Officer** for your
     signed-in operator account. Under RBAC authorization, creating a
     vault gives you no data-plane rights automatically, and the secret
     value is placed with the CLI, so the operator needs this role. It
     is scoped to this one vault.
8. `terraform plan`: exactly 3 to add (vault + 2 role assignments),
   0 to change, 0 to destroy. The app identity's principal in the plan
   (fee45394...) matched the live identity.

## Step 3 — Applied the vault (with one incident, recovered)

9. The first `terraform apply` was cut off mid-run when the SSH
   connection through the proxy dropped at about 60 seconds.
10. Recovery, checking Azure before assuming anything: the vault existed
    in Azure, no role assignments existed yet, Terraform state had none
    of the three resources, and the state blob was left **locked** by
    the dead apply.
11. Ran `terraform force-unlock` on the stale lock (48427791), then
    `terraform import` to bring the existing vault into state, then
    re-ran apply **detached** (nohup, so a connection drop cannot kill
    it). It added only the two role assignments. No duplicates.
12. Verified in Azure: the vault shows RBAC on; the role assignment list
    shows Key Vault Secrets User → id-smartlead's principal, and Key
    Vault Secrets Officer → your operator account.

## Step 4 — Placed the secret and rewired the app

13. Placed the secret with the CLI:
    `az keyvault secret set --vault-name kv-derek-smartlead --name
    n8n-webhook-secret`, with the value read from the operator file
    inside the command. The value was never printed, logged, or
    committed. First version: 0f06db8239024362a217327818521054.
14. Rewired the app in `terraform/app.tf`: a `secret` block on the
    container app (name webhook-secret, the **versionless** Key Vault
    secret ID, identity = id-smartlead) and an env var `WEBHOOK_SECRET`
    bound to it with secretRef. Versionless means a future rotation in
    the vault needs no Terraform change.
15. Applied (detached): 1 change, in place. Verified live:
    `az containerapp show` lists the secret with its keyVaultUrl and the
    identity, the env shows secretRef webhook-secret, no plain value
    anywhere, and /health still returns **200**.
16. Honest scope note: the platform wiring is real (the app now receives
    the secret from the vault through its identity), but the app code
    does not yet check the header against WEBHOOK_SECRET. That is an app
    code change for a later day, and it is recorded as a gap, not
    glossed over.

## Step 5 — Proved no secret values remain in the repos

17. Ran the guide's grep in both repos
    (`git grep -i "password\|secret" -- ':!*.md'`):
    smartlead-on-azure: 9 matches, all identifiers and config (the
    secret block, the vault URL, an empty passwordSecretRef in the Day
    10 JSON). _crewsite-smartlead: 1 match, a .gitignore comment.
    **No secret values anywhere.**
18. Checked where the webhook secret value exists on disk: exactly one
    file, `_projects/_n8n/webhook-secret.txt`, your operator record,
    not in any repo. I did **not** delete it: the vault is now the
    system of record, and deleting your only local copy is your call.

## Step 6 — Azure Policy

19. The guide's policy definition ID was a placeholder, so I picked a
    real built-in live: `az policy definition list` → **"Network
    interfaces should not have public IPs"**, definition
    83a86a26-fd1f-447c-b59d-e51f44264114. Confirmed with
    `az policy definition show`: fixed Deny effect, no parameters.
20. Assigned it in `terraform/policy.tf` as `deny-public-ip-on-nic` on
    rg-smartlead, enforcement on. Apply: 1 added (took about 2 minutes;
    policy assignments are slow).
21. Evaluation: `az policy state list` for the group already returns
    compliance rows for other definitions, so the engine is evaluating
    rg-smartlead. This assignment's own first rows were still pending
    at build time; new assignments evaluate within about 30 minutes.
    Recheck command is in notes.md.

## Step 7 — Close-out

22. Final `terraform plan`: **"No changes"**, saved as
    terraform/plan-day11.log.
23. Wrote the Day 11 section of notes.md (including the incident and
    the design-vs-built deltas), docs/secrets-handling.md (what is in
    the vault, who can read what, how rotation works), updated the
    README Day 11 line from planned to done, and filed
    drill-script-day11.md locally (drill scripts are not published).
24. Committed, scoped to Day 11 files only: **d3ab698** (rewritten from 5f426d1 in the 2026-12-04 history scrub).

## Still yours / still open

- The drill recording (drill-script-day11.md is filed locally). One line
  of the drill says "the secrets were deleted from local config": the
  accurate version is Step 18 above, so adjust when you record if you
  keep the .txt file.
- The five portal screenshots from the prep list: I have a capture run
  going in your Chrome; anything it cannot get, I will list plainly.
- Your call: delete `_n8n/webhook-secret.txt` now that the vault holds
  the secret, or keep it as the operator copy.
- Design deltas to know: the vault has no Private Endpoint (the design
  doc lists one), and the design's Day 11 policy was a different one
  ("Require Private Endpoint on PaaS", audit). What shipped today is
  the guide's Day 11, verified live.
