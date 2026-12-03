# Day 8 notes - Azure refresh + Terraform on Azure

Filled in after the run, 2026-11-27. Facts only as verified live.

- Subscription confirmed (name / id): Azure Subscription 1, id starts
  c6172d8a. My az default had been pointing at a different
  subscription; Step 0 of the Week 2 README set the right one.
- monthly-guard budget confirmed in Cost Management: yes. $10/mo Cost
  budget on this subscription, verified by API before the build and
  seen in the portal during the run. A second $10 budget named
  azure_user also exists on the subscription.
- rg-smartlead created or already existed: created by me this
  session, in eastus2.
- Storage account name used (stderektfstate or replacement):
  stderektfstate, as planned. Standard_LRS, TLS 1.2 minimum,
  StorageV2.
- tfstate container created: yes. Creating it printed a warning that
  no credentials were provided and the CLI would query for the
  account key; the create still returned {"created": true}. The
  cleaner pattern is --auth-mode login with RBAC instead of the
  account key; noted for later, not needed today.
- terraform init result (backend line as printed): succeeded on the
  azurerm backend, on the second attempt (see the difference note
  below). The state blob smartlead.tfstate exists in the tfstate
  container.
- terraform plan result (empty plan, or the finding): empty plan.
  "No changes. Your infrastructure matches the configuration." Muse
  re-ran plan from a fresh shell after the run and got the same
  result; that output is saved as terraform/plan-day8.log.
- Anything that differed from the session plan, and why: my first
  terraform init failed with SubscriptionNotFound even though every
  az command was correct and the resource group and storage were in
  the right subscription. Cause: cohort-era ARM_* variables exported
  in my .bashrc (a service principal's client ID and secret, plus
  subscription and tenant IDs for a cohort subscription). The azurerm
  provider reads those variables before it ever looks at the az CLI
  login. Fix: unset the four variables in the open terminal, and the
  whole ARM_* block in .bashrc is now commented out with a backup
  kept, so Terraform authenticates through my az CLI login. The
  Week 2 README preflight and Step 0 now carry this finding.
- Cost left standing after Day 8 (expected: tfstate storage only):
  the tfstate storage account only, pennies. Nothing else was
  created and left running.
- Still missing / carries to Day 9: the drill recording (script
  ready in drill-script-day8.md; recording is mine to make). The
  portal screenshots were captured during the run; see
  screenshots.md for the capture record. Day 9 opens with the
  network build and the internal vs external Container Apps
  environment decision.

## Day 9 - Network first (2026-11-30)

- Resource-group handling: IMPORT. rg-smartlead was created with
  the az CLI on Day 8; Day 9 opened by adding the
  azurerm_resource_group.main block and importing the group, so
  Terraform manages it and no plan tries to recreate it.
- Applied from terraform/network.tf: vnet-smartlead
  (10.30.0.0/16, East US 2); snet-infra 10.30.0.0/23 delegated to
  Microsoft.App/environments; snet-endpoints 10.30.4.0/24. The
  10.30 design was settled on 2026-11-29; the filed 10.0.0.0/16
  four-/24 design cannot host a Container Apps environment (the
  delegated subnet needs /23 or larger).
- NSGs: nsg-infra (no custom rules; Microsoft guidance is not to
  restrict the delegated Container Apps subnet, Azure defaults
  govern) and nsg-endpoints with one custom inbound rule,
  deny-internet-inbound (priority 100, source Internet, Deny).
  Both associated to their subnets; verified in the portal and
  by az CLI.
- Private DNS zone privatelink.postgres.database.azure.com
  created and linked to the VNet (link-vnet-smartlead, Completed,
  auto-registration disabled). The private endpoint itself is
  Day 12; the DNS records arrive with it.
- Verified after apply: terraform plan returns "No changes. Your
  infrastructure matches the configuration." Saved as
  terraform/plan-day9.log. Screenshots: see screenshots.md,
  Day 9 section. Cost: VNet, NSGs, and the DNS zone are
  effectively free; nothing paid appeared in any plan.
- Guide gaps found and patched the same day in both copies of
  week2-README.md: the Day 9 section still carried the stale
  "reconcile before building" CIDR warning after the 2026-11-29
  decision, and its sketch wrote the service_delegation block as
  a one-liner with two arguments, which is invalid HCL. Both are
  fixed.
- Still open after Day 9: the internal vs external Container Apps
  environment decision and its trade-off note for the repo README
  (Day 9 task in the guide, not yet decided); the repo
  architecture diagram still shows the superseded 10.0 design and
  needs its redraw to 10.30; the Day 9 drill recording (script
  ready in the Day 9 prep package; recording is mine to make).

## Day 10 - SmartLead onto Container Apps (2026-12-01)

- What stands now, all verified live after apply: registry
  acrdereksmartlead (Basic, admin disabled) holding
  smartlead:latest; environment cae-smartlead on snet-infra
  (external); user-assigned identity id-smartlead holding AcrPull
  on the registry; app ca-smartlead, provisioning Succeeded,
  revision ca-smartlead--72w3tb3 Running and Healthy with
  1 replica. URL:
  ca-smartlead.gentlesky-1de2e824.eastus2.azurecontainerapps.io
  (/docs, /openapi.json and /health all answered HTTP 200).
  Post-apply plan is empty; the log is terraform/plan-day10.log
  and the full az containerapp show output is
  terraform/day10-containerapp-show.json.
- The internal vs external decision left open on Day 9 is settled:
  external environment and external ingress. SmartLead has to
  receive public form submissions; an internal environment would
  need a gateway in front before anything could reach it.
- Step zero the guide did not plan: the app had no Dockerfile.
  The project (_crewsite-smartlead) had app/main.py and
  requirements.txt all along; what was missing was the Dockerfile
  and .dockerignore, added there on the day. smartlead.db rides
  inside the image for now (the app creates no tables at
  startup; seed/test data only) until Day 12 moves the data
  layer to PostgreSQL.
- First apply failed on the image pull (UNAUTHORIZED) and the
  failure taught the real pattern. Two causes: the app declared
  no registry block, so the platform never knew which identity
  to pull with; and a system-assigned identity cannot hold
  AcrPull before the app exists, while Azure checks the pull
  during creation. Fix: a user-assigned identity created first,
  AcrPull granted to it, and the registry block naming it.
  Verified: the assignment is on the registry and the revision
  went Healthy on the second apply.
- Post-apply plan then wanted to replace the environment (and
  by cascade the app) on every run: Azure assigns the
  environment an infrastructure resource group at creation and
  the provider treats that API-set value as ForceNew drift.
  Settled without recreating anything: a lifecycle
  ignore_changes on infrastructure_resource_group_name (the
  reason is commented in app.tf) and workload_profile_name
  "Consumption" pinned on the app, matching what Azure runs.
  Final plan: no changes.
- Guide gaps found and patched the same day in both copies of
  week2-README.md: the ./app-src placeholder (twice, Day 10 and
  Day 13), the "already runs in Docker" claim, the one-line
  traffic_weight block (invalid HCL), and the app.tf sketch
  itself, which now shows the user-assigned identity pattern
  that actually deployed.
- A CLI session's suggestion to bring stderektfstate under
  this configuration's management was rejected: the state
  storage is never managed by the configuration whose state it
  holds.
- Cost watch: ACR Basic is about $5 a month; the app at
  min_replicas 1 bills around the clock. Day 13 revisits
  replicas with load data.
- Still open after Day 10: Day 11 (Key Vault secrets via this
  same identity, plus the Azure Policy assignment); health
  probes and a pinned image tag, deliberately deferred to the
  Day 13/14 hardening; the Day 10 drill recording (script
  filed as drill-script-day10.md; recording is mine to make).
## Day 11 - Identity and secrets (2026-12-03)

Built by Muse at Derek's direction ("Build Day 11"), every step verified
live; Derek's part is the drill recording and the portal screenshots pass.

- Pre-change terraform plan empty? Yes. Baseline plan before any change:
  "No changes. Your infrastructure matches the configuration." App state
  confirmed first: ca-smartlead live, /health 200, identity UserAssigned
  only (id-smartlead, principal fee45394-cf3a-46c5-8ec4-665ebf76059d).
- Secrets inventory (taken before moving anything, per the session plan):
  the live container app had NO env vars and NO secrets configured. The
  app code reads exactly one environment value, DATABASE_URL
  (app/database.py), unset in Azure, so the app runs its SQLite default.
  The one real secret in the SmartLead system is the n8n webhook header
  secret (added 2026-11-29). Nothing else exists to move; the Day 12
  database and Redis secrets do not exist yet.
- Vault created: kv-derek-smartlead, Standard SKU, RBAC authorization ON,
  purge protection OFF (lab only; a production vault keeps it on).
  Terraform: terraform/keyvault.tf. Two adaptations to the guide block,
  recorded here: (1) the guide referenced the container app's
  identity[0].principal_id, but the app has no system-assigned identity;
  the Secrets User grant targets the user-assigned identity
  (azurerm_user_assigned_identity.smartlead), the same principal that
  holds AcrPull. (2) An operator grant was added (Key Vault Secrets
  Officer for the signed-in user): under RBAC authorization the vault
  creator gets no data-plane rights automatically, and the secret value
  was placed with the CLI after apply.
- Incident during the vault apply: the SSH connection dropped mid-apply
  (proxy pipe break). The vault existed in Azure but nothing was in
  state, and the state blob was left locked. Recovery, in order: checked
  Azure first (vault present, no role assignments yet), force-unlocked
  the state (lock 48427791), imported the vault into state, re-ran apply
  detached; it added only the two role assignments. No duplicates, no
  destroy. Later applies were run detached (nohup) for the same reason.
- Secrets moved to Key Vault: n8n-webhook-secret, set with
  `az keyvault secret set` (value read from the operator file in the
  command, never printed; first version 0f06db8239024362a217327818521054).
- App rewired: terraform/app.tf gained a secret block on
  azurerm_container_app.smartlead (name webhook-secret, versionless
  Key Vault secret ID, identity = id-smartlead) and a WEBHOOK_SECRET env
  var bound to it. Verified live after apply: az containerapp show lists
  the secret with its keyVaultUrl and the identity, env shows
  secretRef webhook-secret, no plain value anywhere, /health 200.
  Honest scope note: the app code does not yet read WEBHOOK_SECRET or
  validate the header (grep of app/*.py: no webhook/secret handling).
  The platform wiring is real and proven; teaching the app to validate
  the header is a code change for a later day.
- Secrets deleted from local config: the app never had a real .env
  (only .env.example, no values), so there was nothing to delete there.
  The webhook secret's VALUE exists in exactly one file on disk, the
  operator record _projects/_n8n/webhook-secret.txt (not in any git
  repo). It was NOT deleted: n8n's reconfiguration may need it, and the
  vault is now the system of record. Derek's call whether to delete it.
- Grep evidence (`git grep -i "password\|secret" -- ':!*.md'`):
  smartlead-on-azure: 9 matches, all identifiers and config (the app.tf
  secret block and comments, the vault URL, and day10 JSON's empty
  "passwordSecretRef": "" and "secrets": null). No values.
  _crewsite-smartlead: 1 match, a .gitignore comment. No values.
- Policy picked: built-in "Network interfaces should not have public
  IPs", definition 83a86a26-fd1f-447c-b59d-e51f44264114, fixed Deny
  effect, no parameters (verified with az policy definition show). This
  is the real policy behind the guide's "deny public IP" example; the
  guide's placeholder ID was replaced with this verified one.
  Assignment deny-public-ip-on-nic on rg-smartlead, enforcement on
  (terraform/policy.tf). az policy state list for the group returns
  evaluation rows for other definitions; this assignment's own first
  compliance rows were still pending at build time (new assignments
  evaluate within about 30 minutes). Recheck:
  az policy state list --resource-group rg-smartlead --filter
  "policyDefinitionName eq '83a86a26-fd1f-447c-b59d-e51f44264114'"
- Design-vs-built deltas against docs/architecture.md (target spec, not
  changed today): the vault has no Private Endpoint; the design's secret
  list (database string, Redis string, JWT key, email API key) does not
  exist yet and lands with Day 12; the design's policy line names a
  different policy ("Require Private Endpoint on PaaS", audit) than the
  one assigned today.
- Post-apply terraform plan: empty (plan-day11.log).
- Screenshots: the five portal/terminal captures in screenshots.md are
  the remaining item at commit time; CLI evidence for every claim above
  is in this note and plan-day11.log.

### Day 11 addendum (2026-12-03, later) — evidence pack completed by Muse

- Policy evaluation, settled: `az policy state list` filtered to the Day 11
  definition returns no rows because the assignment evaluates network
  interfaces and rg-smartlead contains **zero NICs** (verified:
  `az network nic list -g rg-smartlead` = 0). The assignment is live and
  enforcing; there is simply nothing in the group for it to evaluate yet.
  The first NIC created in the group is the first evaluated resource.
- CLI evidence filed beside the code (Day 10 pattern):
  terraform/day11-keyvault-show.json (vault + both role assignments),
  terraform/day11-containerapp-show.json (secret wired via keyVaultUrl),
  terraform/day11-policy-assignment.json.
- Screenshots: #4 of the prep list (terminal grep) is captured from the
  real output as screenshots/day11-03-terminal-grep.png. The four portal
  captures (vault overview, vault IAM, container app secrets, policy
  assignment) are still pending: the capture run stalled on the portal
  sign-in and Derek's Chrome then went offline; they will be taken in
  his Chrome when it is back, per his standing browser rule.
