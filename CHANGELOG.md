# Changelog

## v1.8 (in development)

### New capabilities

- **Packages can be published to and installed from an OCI registry.** A
  workspace declares its dependencies by package name and tag in `aer.yaml`
  (`ghcr.io/acme/core`, `v1.2.0`). `aer package get` adds a dependency, and
  `aer package install` resolves the whole graph and writes `aer.lock` with
  the digest of each package. A managed dependency loads as the package named
  by the last segment of its name, in the namespace its `namespace:` setting
  gives or, without one, in a namespace of the package's name, so several
  packages can share a namespace: `ghcr.io/acme/core` with `namespace: acme`
  loads as package `core` in namespace `acme`. A namespace that differs from
  the last segment only in case keeps its published spelling, `aer package
  get` writes `namespace:` for a new dependency whose published namespace
  differs from the last segment by more than case, and `namespace:` together
  with `unmanaged: true` is an error. Resolution reads only manifests, so it
  rejects a package required at two tags, a package loaded both managed and
  unmanaged, a cycle through a managed package, a managed package published
  under two names, and a tag published again after a package was built
  against it before downloading any package file. A version conflict lists,
  for each tag, a shortest dependency path from `aer.yaml` to each package
  that requires it; when every path requires the same tag but they load the
  package differently, the message says so, and for a package built
  unmanaged it names the `aer.yaml` entry and the packages to rebuild with
  the dependency declared unmanaged. Every command that loads
  packages, including `aer doc`, `aer deduce` and `aer lsp`, loads the locked
  ones, downloads a missing package by its digest into `aer-packages` in the
  user cache directory (or `AER_PACKAGE_DIR`), and stops when `aer.lock` does
  not match `aer.yaml`. `aer package publish` takes a
  `.pkg` file and a `name:tag` and refuses to move an existing tag without
  `--overwrite`; `aer package update`, `pull`, `deps`, `login` and `logout`
  complete the set, and `aer cache prune`, `clean` and `info` cover the
  downloaded packages. When a registry refuses access, the error says whether
  credentials are missing or were refused and gives the `aer package login`
  command to run. `aer package install`, `update` and `get` show their progress
  while they resolve and download packages. `aer package update` prints only
  the packages whose locked build or tag changed, and the packages it added to
  or removed from `aer.lock`. `aer package update <name>@sha256:<digest>` (or
  `<name>:<tag>@sha256:<digest>`) locks an earlier build of the tag `aer.yaml`
  declares, such as a build of `latest` that a later publish replaced; a build
  the tag does not name now requires `--force`. The build stays locked until
  `aer package update` is run for the package again. A package built by `aer
  package mock` is published the same way. A workspace names the package it
  builds in the `package:` section of `aer.yaml`, and `aer package name`
  prints that name, so a build workflow can publish the package under it. `aer
  package --help` lists the commands that work on `.pkg` files and the
  commands that use a registry under separate headings.
- **Unmanaged packages can depend on each other.** Org-dependent unlocked
  packages have no namespace and often reference each other in cycles. A
  `package:` section in `aer.yaml` with `unmanaged: true`, or
  `aer package create --unmanaged`, builds a package without a namespace and
  under any file name, type checked together with its unmanaged dependencies.
  A dependency cycle is allowed when every package in it is unmanaged.
  `aer server` and `aer check` load the unmanaged packages `aer.lock` pins.
  When two unmanaged packages, or a package and source, declare the same
  class, interface, enum or trigger with the same code, whitespace and
  comments aside, one copy is loaded and a warning lists it. When the code
  differs, the run fails, and the error for a class gives each package by the
  name and tag `aer.lock` pins it from, or by its package file, and a class of
  source by its file.
- **`aer test --chaos` runs tests under other time zones, locales, clocks and
  dates.** Each selected test class runs once with the configured settings
  and once in each of 25 scenarios: seven time zones, six locales (including
  `th_TH`, whose Datetimes carry the Buddhist era), a clock running at 0.001
  times real speed, five calendar dates (the 1st and 31st of a month,
  February 28 of a non-leap year, February 29, and December 31 at 23:59:59),
  one second before and after local midnight, and one second before three
  daylight saving transitions. After the usual summary, aer lists each test
  that passes with the configured settings and fails in a scenario, with the
  flags that reproduce the failure. `--chaos=<categories>` limits the run,
  `--help-chaos` describes each scenario, and the new `--clock-rate` sets how
  many simulated seconds pass per real second.
- **`aer test --parallel-warnings` finds tests that can fail with
  `UNABLE_TO_LOCK_ROW` in sfapex.** By default sfapex runs test
  classes in parallel without fully isolating their data, while aer gives
  each class its own database. An org can run them serially instead with the
  Disable Parallel Apex Testing setting (Setup > Apex Test Execution >
  Options), which avoids these conflicts. With the flag, aer records what each test method writes
  through Apex DML, flow saves and approval locks, including asynchronous jobs
  and the class's `@testSetup`, and after the run lists each value written by
  tests in more than one class: a `User.Username`, a unique field, a
  hierarchy custom setting's `SetupOwnerId`, a permission set or permission
  set license assignment, or an existing record the test updates, deletes or
  undeletes. Each entry names the classes and methods and how to avoid the
  conflict, and JSON output carries the list as a `parallelContention` event.
- **Manufacturing Cloud.** The objects of a Manufacturing Cloud org, with
  their fields, describe values, picklists and DML rules, are available when
  code or metadata references one of them. Sales agreements generate their
  schedules, totals and status; account forecasts, targets and periods are
  maintained; product stock, transactions, transfers, consumption and
  serialized products are tracked with the triggers the platform's DML
  fires. The standard Manufacturing actions run, including forecast
  generation, mass updates and CSV imports, and `aer server` serves the
  Manufacturing Connect REST resources and settings Tooling rows.
  `ConnectApi.ManufacturingSampleManagement` and `ManufacturingDeepClone` are
  available, and every ConnectApi property exists only at the API versions
  that define it. Multi-currency Manufacturing orgs carry `CurrencyIsoCode`
  where Salesforce does and refuse a currency change on a work order,
  opportunity, order or sales agreement that has child records.
- **Financial Services Cloud.** The standard Financial Services cloud objects
  are available when code or metadata references one of them, with the fields,
  describe values, picklists, key prefixes, auto-number formats and DML rules
  of a Financial Services Cloud org at API 68.0, and each object and field
  exists only at the API versions that define it. Insurance policy, insurance
  contract transaction, loan application and payment request totals are
  computed; `IsActive`, `IsPolicyholder`, `IsRoleActive` and the lookups that
  member and related records take from their parent are derived; and the party
  income, expense and asset rules, the residential loan application rules, the
  financial goal member and policy related object rules and the party role
  relationship rule of `AccountAccountRelation` and `ContactContactRelation`
  are enforced. Deal, interaction and custom object participants follow
  Compliant Data Sharing, and a complaint takes its `ComplaintCaseStatus` from
  its case. The `createFinancialRecords` action runs, record aggregation
  definitions run, and `aer server` serves the financial goal, mortgage, public
  complaint, household snapshot, retrieval summary, Ethoca alert callback and
  referral management Connect resources with the org's checks, messages and
  status codes. The `fschousehold`, `FSCCashFlow`, `fsccomplaintmanagement`,
  `fscwmgen` and `disputemanagement` Apex namespaces and the `ConnectApi`
  complaint, Ethoca alert and record alert methods are available.
  `RetrievalSummaryDefinition` and `ParticipantRole` metadata load from source.
- **Life Sciences Cloud.** The standard Life Sciences Cloud objects are
  available when code or metadata references one of them, with the fields,
  describe values, picklists, key prefixes, auto-number formats, delete
  constraints and DML rules of a Life Sciences Cloud org at API 68.0, and each
  object and field exists only at the API versions that define it. The
  platform's save rules are enforced for action plan templates and action
  plans, assessments, care programs, provider affiliations, territories and
  their availabilities, visits and visit tasks, identifiers, digital
  verifications and document checklist items, and the fields the platform
  fills on save are derived. Product batch items adjust their product items.
  The `evaluateAccess`, `buildProdTerrDtlAvlAction`,
  `getLifeSciCnfgFieldNmAndVal`, `getQualifiedProducts` and
  `cloneActvtyPlanTerritories` actions run, and `aer server` serves the Life
  Sciences commercial, care program enrollment, contact tracing, provider,
  advanced therapy management, benefits verification, patient, pricing
  waterfall and document automation Connect resources with the org's checks,
  messages and status codes. `careLimitTypes`, `careBenefitVerifySettings`,
  `careProviderAfflRoleConfigs`, `providerSampleLimitTemplates` and
  `actionableListDefinitions` metadata load from source as records of their
  objects. The Health Cloud and Actionable Lists objects that exist in orgs
  without Life Sciences Cloud load on their own when referenced, without the
  rest of the Life Sciences schema.
- **Energy and Utilities Cloud.** The standard Energy and Utilities Cloud
  objects are available when code or metadata references one of them, or with
  `--feature EnergyAndUtilitiesCloud`, with the fields, describe values,
  picklists, key prefixes, auto-number formats, delete constraints and DML
  rules of an Energy and Utilities Cloud org at API 68.0, and each object and
  field exists only at the API versions that define it. Objects such as
  `Account`, `WorkOrder` and `IndividualApplication` gain the fields the cloud
  adds to them, multi-currency orgs carry `CurrencyIsoCode` where Salesforce
  does, and a workspace's `.standardValueSet` files apply to the cloud's
  picklists. Time sheets total their entries' minutes and hours, and an
  `IndividualApplication` or `WorkOrder` under an entitlement process gets an
  `EntityMilestone` per milestone, with an `ObjectMilestoneCreatedEvent`
  published for an application. Flows and the REST Actions API can run
  `createCustomerAccount`, `resolveKnownCustomerAccount`,
  `setupEnergyAgreement`, `createEnergyAgreementFromQuote`,
  `computeCleanEnergyApplnBen`, `getFullyPricedProducts`, `getEnergyProducts`,
  `getTariffConfigurations`, `calculateRecipientPrices` and
  `sendMultiChannelNotification`, and Apex can invoke
  `computeCleanEnergyApplnBen`. `aer server` serves the `eu-program`,
  `eu-service` and `eu-sales` Connect resources, and `ConnectApi.EUProgram` and
  the `eucloudprogram`, `eusales`, `eutariffcomparison`, `eucommon` and
  `industriesintegrationfwk` classes Apex can name are available.
- **Currency amounts render as sfapex renders them for every locale.** In
  a multi-currency org an amount renders as the record's ISO code and the
  amount at the currency's decimal places, grouped for the user's locale
  (`EUR 1.234,50`); in a single-currency org it renders in the format of the
  org's Currency Locale for every user. This applies to HML and classic merge
  fields in email templates, SOQL `FORMAT()` (which appends the amount
  converted to the user's currency for a record in another currency),
  `apex:outputField` in Visualforce pages and email bodies, report detail
  cells and Sum, Average, Maximum and Minimum aggregates, the Analytics REST
  API, the server's report pages and dashboard tables, and the ConnectApi
  currency symbol. Previously amounts used a fixed `$`, en_US grouping, or no
  formatting at all. The new `--currency-locale` flag of `aer test`,
  `aer exec` and `aer server` sets a single-currency org's Currency Locale,
  and a `CurrencyIsoCode` or `DefaultCurrencyIsoCode` naming none of a
  multi-currency org's currencies is rejected with Salesforce's invalid
  currency code error.
- **Owner-based sharing rules write share rows.** After an insert, aer writes
  one share row with `RowCause` `Rule` per target group of each matching
  owner-based sharing rule, with the highest access the matching rules grant,
  and recomputes the rows when the record's owner, the owner's role, the role
  hierarchy or a group membership changes, as sfapex does within the same
  transaction. Rules may match and share with roles, roles and subordinates,
  public groups, queues, all internal users, portal roles, all customer
  portal users and all partner users. An Account rule writes every access
  level of `AccountShare` from the rule's account settings, and a
  with-sharing query on a private Contact, Opportunity or Case returns the
  records whose account is shared with the user at that object's level.
  Deleting a `Rule` row fails with `INVALID_CROSS_REFERENCE_KEY`. Merging
  records leaves the losing record's `Rule` and `GuestRule` rows in place, to
  be deleted with it, as sfapex does.
- **Invalid sharing rules are reported when the metadata loads.** A rule that
  names a group, queue or role nothing defines, a rule shared with a guest
  user that is not criteria-based, and a rule naming all customer portal or
  all partner users in an org without Experience Cloud fail `aer test`,
  `aer exec` and `aer server` at load, as Salesforce rejects them at deploy.
  `--skip-errors`
  drops such rules, and `aer check` lists the missing groups, queues and roles
  so they can be fetched.
- **`aer server` applies criteria-based sharing rules.** Salesforce writes a
  criteria-based rule's share rows after the transaction that inserts or
  changes a record commits, so a test never sees them. `aer server` now
  writes one `Rule` row per matching criteria-based rule once a request
  commits, whether the request is anonymous Apex, a REST or Bulk API call, a
  Connect resource, an action or an asynchronous job, and recalculates the
  `Rule` rows of every record when sharing rules are deployed or the server
  starts against an existing database. A rule that does not include records
  owned by users who cannot have access leaves out records owned by
  high-volume portal users and guest users. A rule whose criteria name a
  field the object does not have fails at load unless `--skip-errors` drops
  it, and `aer check` lists a criteria-based rule's missing groups, queues
  and roles.
- **Guest user sharing rules are applied.** Guest user sharing rules are read
  from source and applied as criteria-based rules are: after the commit and
  never inside a test. Each row has `RowCause` `GuestRule` and is shared with
  the site's guest user group, which is created with the site's guest user
  and counts among that user's groups for record access. Deleting a
  `GuestRule` row fails with `INVALID_CROSS_REFERENCE_KEY`. A guest rule
  shared with anything other than a guest user, a guest user no loaded site
  has, and an owner-based or criteria-based rule shared with a guest user
  fail at load.
- **A site's guest user cannot own records.** A save that makes a site's
  guest user the owner of a record fails with `FIELD_INTEGRITY_EXCEPTION`
  "Guest users cannot be record owners.", and a record that guest user
  creates belongs to the site's default record owner, the user who created
  the site. A user that a test inserts with a guest profile is no site's
  guest user and owns the records it creates.
- **`aer deduce` relates components to source files and directories.** New
  `sourceFile` and `sourceDirectory` facts record where each Apex
  declaration, trigger, Lightning and Visualforce component, and metadata
  component is defined, and new `usesType` facts record every type a method,
  field or trigger names, including in casts, `instanceof`, class literals
  and collection type arguments. Custom metadata types, big objects, external
  objects and knowledge article types are typed `CustomObject`. A new
  "Dependency cycles between source directories" example lists each pair of
  directories that depend on each other and the uses behind each dependency.
  An object folder that adds fields to an object no source or package
  defines is described under that object instead of being rejected.
- **`aer deduce` describes permission sets and custom permissions.** Each
  permission set and custom permission is a component with `sourceFile` and
  `sourceDirectory` facts, a new `grantsCustomPermission` fact links a
  permission set to each custom permission it enables, and a new
  `usesCustomPermission` fact links a Lightning page to each custom
  permission its visibility rules name
  (`{!$Permission.CustomPermission.Manage_Widgets}`), so a source directory
  that enables or checks another directory's custom permission depends on it.
- **`aer test --json --limits-usage` reports each test's governor limit
  usage.** Each test record gets a `limits` field with the usage of the test
  method and, when the method called `Test.startTest()`, of the block between
  `Test.startTest()` and `Test.stopTest()`: CPU time and the SOQL, query row,
  SOSL, DML statement, DML row, publish immediate DML, callout, email, future
  and queueable counts, each as a used and limit pair, plus the counts of each
  managed package namespace that used its own limits. Asynchronous jobs run by
  `Test.stopTest()` or after the method returns are not included.
- **`aer package list` shows more of a package.** `-t`/`--type` limits the
  listing to the given Metadata API types, and new sections list custom
  labels, named credentials, document, report and dashboard folders, sharing
  rules, duplicate and matching rules, Lightning message channels, and
  External Service registrations. `aer package unpack` writes back duplicate
  and matching rules, message channels and External Service registrations.
- **Packages carry more metadata.** `aer package create` stores duplicate and
  matching rules, Lightning message channels, Lightning pages, path
  assistants, quick actions, platform event subscriber configurations and the
  Security settings the package was built from, and loading the package
  applies them, so `Datacloud.FindDuplicates` finds a package's duplicate
  rules.
- **`aer check` reports everything `aer test` rejects.** It now reports the
  formula fields and validation rules of a loaded package that name a missing
  field, what a loaded package's flows use, permission sets a permission set
  group names that nothing defines, custom metadata types and records that
  are referenced but not defined, test suite members that name no class,
  Apex sharing reasons the code uses that the object does not define, and
  the lookup targets of package fields. A child relationship used as a list
  (`widget.Parts__r.size()`) is listed as a child relationship rather than
  as a lookup field on the same object. Components that a loaded package
  provides, including Apex types, Lightning web components, Aura bundles,
  flows and custom permissions, are no longer reported as missing.
  `--references` reports each reference's line and, for package code, the
  file inside the package.
- **Visualforce `$Component` resolves.** `$Component.pg:fm:pb:field` renders
  the id of the matched component, searching outward from the expression's
  position, including inside custom components and included pages. A
  binding with several subscripts (`cntr.s_objects[a][b]`) parses, an
  `apex:repeat` around table rows or select options renders its rows inside
  the loop, and a Visualforce tab renders the page in a frame inside the
  Lightning shell.
- **`aer exec` and `aer deduce` accept `--skip-errors`.** A source tree with
  one invalid class or one object without a label could not be run with
  `aer exec` or queried with `aer deduce`. With the flag, `aer exec` leaves
  out the classes with parse, semantic or type errors and the classes that
  use them, along with invalid metadata, flows and external services, as
  `aer test` does; the anonymous Apex must still compile, and fails if it
  uses a class that was left out. `aer deduce` leaves the metadata that
  cannot be loaded out of its facts. The tip printed with such an error
  suggests `--skip-errors` only for a command that accepts it, so
  `aer check` and `aer package create` no longer suggest it.
- **`--exclude-path` leaves part of the source out of a run.** `aer test`,
  `aer exec`, `aer server`, `aer deduce` and `aer package create` take it.
  It is the reverse of `aer test --path`, for source that cannot be loaded
  with the rest, such as test classes named like standard objects. A value is
  a path, which must exist, or a glob (`force-app/**/legacy`); a glob that
  matches a directory leaves out everything below it. Relative values are
  taken from the working directory, or, in `.aerrc`, from the file's
  directory, and `.aerrc` values are kept alongside the command line's.
  `aer server --watch` does not watch or reload the excluded files, and an
  `aer server --cluster` run does not send them to its nodes. The flag also
  applies with `aer test --debug` and `aer exec --debug`.
- **aer renders PDFs itself, without `ufo`.** A page with `renderAs="pdf"`,
  `getContentAsPDF()` and `Blob.toPdf` no longer need the separate `ufo`
  program, and `AER_UFO_PATH` is no longer read. The output follows
  Salesforce's renderer: the default page is 8.5in × 11in, lines break only
  at spaces, `opacity`, `transform`, `border-radius`, `box-sizing`,
  multi-column layout and declarations using `rgba()` or `linear-gradient()`
  have no effect, the PDF carries no title, author, subject or keywords, and
  an image given as a `data:` URL is not loaded. A page Salesforce cannot
  convert, such as one with an `:after` pseudo-element whose `display` is
  `table` or with text whose color is `transparent`, fails with Salesforce's
  message, "PDF generation failed. Check the page markup is valid." The same
  page produces the same PDF bytes on every run.
- **PDFs use the fonts of `@font-face` rules.** A page rendered by
  `renderAs="pdf"`, `getContentAsPDF()`, `Blob.toPdf()` or the PDF attachment
  of a Visualforce email template loads the TrueType or OpenType font an
  `@font-face` rule's `src` names: a `data:font/ttf` or `data:font/otf` URL, a
  static resource (`/resource/Name?font.ttf`, or a file inside a zipped
  resource), or a Salesforce File
  (`/sfc/servlet.shepherd/version/download/<ContentVersion Id>` or
  `/sfc/servlet.shepherd/document/download/<ContentDocument Id>`), by a
  relative URL or one on the org's domain. As in Salesforce, a `src` entry
  with `format()` is never fetched, a fetched file is read as a font only when
  its URL, query string included, ends in `.ttf` or `.otf`, and a
  `ContentVersion` inserted in the running transaction cannot be fetched.
- **`aer test` and `aer server` run flow tests.** Flow tests
  (`flowtests/*.flowtest-meta.xml`) of record-triggered flows that take their
  data from an Apex class were ignored. They now run with the Apex tests of
  the same source and are named as Salesforce names them,
  `FlowTesting.<Flow>.<Test>`, in the output, in JSON and JUnit results, and
  in `-f` and `--skip` patterns. Each test runs the data class's `@TestSetup`
  methods, selects the triggering record by the test's field values, runs the
  flow and evaluates the test's assertions. A flow test file can be given on
  its own, and aer loads the workspace around it. `aer server` runs the flow
  tests that `sf flow run test` and `sf logic run test` request, including with
  `--test-category Flow`, and includes flow tests in a run of all tests. It
  returns their results as `FlowTestResult` rows and accepts `FlowTest`
  components in deployments and destructive changes. A flow test that gives
  its triggering record's field values and names no data class runs too: aer
  saves the record without running its triggers or flows and runs the flow
  for it. As in an org, a lookup field of that record is saved as given, and
  the test ends with an error when the lookup names no record or the record
  sets an Id. A test that selects a scheduled path runs the flow from that
  path, and a test of a flow with scheduled paths that selects none runs the
  immediate path; a test that selects an asynchronous path or a path the flow
  does not have fails the run. With `--skip-errors`, a test aer cannot run is
  reported on its own and the flow's other tests run. `aer server` writes an
  `ApexTestResult` row for each flow test, with no `ApexClassId`, and the
  test's `FlowTestResult.ApexTestResultId` names it. When the flow ends with
  an unhandled fault, the test's assertions are evaluated against the
  interview, as in an org, and an assertion comparing a Create Records
  element or an action call with a Boolean compares the element's value as
  the org does: a Create Records element that ran equals neither `true` nor
  `false`, an action that ran is `true`, and an element that did not run
  equals neither.
- **`aer server` keeps the versions of each flow.** A deployed flow whose
  metadata differs from its latest version becomes a new version, a Draft
  deployed over a latest Draft keeps its version number, and deploying an
  Active version makes the other versions Obsolete. Deployments accept
  `<Flow>-<number>` members, `FlowDefinition` files, destructive changes that
  name a version, and `destructiveChangesPre.xml` and
  `destructiveChangesPost.xml`. The Tooling API objects `Flow` and
  `FlowDefinition` can be queried and described, a PATCH of a
  `FlowDefinition`'s `Metadata.activeVersionNumber` activates or deactivates
  a version, and a version other than the Active one can be deleted. As in an
  org, a Draft that cannot be activated, such as one that assigns a value of
  the wrong type or has nothing connected to its start, is stored as an
  `InvalidDraft`: activating it fails with the org's messages, and deploying
  it as Active fails. The tests of a flow with no Active version run on its
  latest version, a flow test runs only on the versions its
  `flowTestFlowVersions` lists, and each run records a `FlowTestResult` row
  per test and version. `sf apex mutation flow run` from the
  apex-mutation-testing plugin works against `aer server`.
- **`aer server` answers Test Discovery and Metadata API retrieve
  requests.** `GET tooling/tests` lists the Apex and flow tests, in pages of
  1 to 10,000 classes (1,000 when `pageSize` is not given), with the next page
  in `nextRecordsUrl`. The SOAP calls `retrieve` and `checkRetrieveStatus`
  return the components of every metadata type the server loaded from source
  or a deployment added, and leave out the components a deployment deleted.
  Each file is written as an org's retrieve writes it, with the elements in
  the Metadata API's order and the defaults an org adds for omitted
  elements. `readMetadata` reads flows and flow tests, and `cancelDeploy` is
  accepted. A deployment whose `package.xml` names a layout or another
  component the zip file does not hold now fails.
- **`aer deduce` describes where code runs and what values it holds.** New
  facts describe the SOQL queries, DML statements, method calls, property
  accesses, operators and loops in each method: their locations, the code
  they occur in and the loop that repeats them, the methods they invoke,
  their arguments and receivers, the fields they select or set, their access
  modes, and the bind variables of queries with the null checks that guard
  them. Each overload of a method has an entity of its own, linked by
  `overloadOf`. A value analysis runs each method in the calling contexts
  that pass it known argument and field values, and records which calls and
  operations can run in each context, null dereferences and where the null
  came from, bind variables that can be null (`nullBind`), are known
  (`knownBind`) or come from a queried record's field (`fieldBind`), and the
  schema describe checks (`isAccessible`, `isCreateable` and the others) that
  hold on every path to an operation (`DescribeCheck`). It follows field and
  collection values, the class of an object created with `new`, describe
  results, and String operations on known values, and evaluates
  `Test.isRunningTest()` as false. Only the facts a program and its queries
  read are generated, so a program that reads none of them runs as fast as
  before.
- **`aer server` defines design tokens and previews Lightning Experience
  themes.** Lightning web components that use SLDS design tokens
  (`var(--lwc-<token>)`) or the tokens of the org's `defaultTokens` Aura
  bundle (`var(--c-<token>)`) get their values on the LWC preview and embed
  pages, the Lightning shell, its modal pages and Aura app pages. The theme
  of a `LightningExperienceTheme` and `BrandingSet` in source colors the
  brand palette, buttons, toggles, active tabs, progress bars, check marks
  and links. Salesforce does not publish how it derives a theme's shades
  from its brand color; aer's shades approximate those captured from an org
  and are not exact. A Lightning page's render report and an LWC preview's
  header show the active theme, and clicking its name lists the themes in
  source to choose from.
- **`aer package why` lists the components of a dependency that source
  uses.** `aer package why ghcr.io/acme/core force-app` lists the components
  of the dependency the source uses, and then prints each use as a sentence,
  such as "Importer.regionCode calls AccountSelector.inYear (line 3)", under
  the file of the component that uses it. The lines are those of each call and
  each read or write of an SObject field. A dependency pinned in `aer.lock`
  may be named by the last segment of its name (`core`). `--from` prints the
  uses of another locked package instead, and `--from <name>:<tag>` reads
  both packages from the registry without a workspace. When nothing of the
  dependency is used, the command lists the other packages that use it.
  `--format tsv` prints one use per line. `aer deduce` has the facts behind
  it: a new `sourcePackage` fact names the package a component comes from,
  new `fieldRead` and `fieldWritten` facts locate each field access by file,
  line and column, and a new "Dependencies between packages" example lists
  the uses between every pair of packages. A picklist field whose values come
  from a dependency's global value set is a use of that set, and a new
  `recordOf` fact links each custom metadata record to its type.
- **`aer dap` takes a debug session's options from the launch request.**
  `aer dap` takes no arguments and serves the Debug Adapter Protocol over
  stdin and stdout, so an editor can use one adapter command for every debug
  session. When the launch request arrives, it runs `aer test --debug`, or `aer
  exec --debug` with `"program": "exec"`, reading `sourcePaths`, `args`, `cwd`,
  `stopOnEntry` and `noDebug`, and setting each other attribute as the flag of
  the same name in camelCase (`"skipErrors": true` sets `--skip-errors`). An
  attribute that names no flag, or has the wrong type, fails the launch request
  and runs nothing. The license limits of `aer test --debug` and `aer exec
  --debug` apply.
- **`aer.yaml` can replace a locked package with a local build.** A
  `replace` list in `aer.yaml` loads a package file, or a package published
  under another name or tag, in place of a dependency `aer.lock` pins, so a
  fix to a dependency can be tested before it is published:

  ```yaml
  replace:
    - name: ghcr.io/acme/core
      file: ../core/build/core.pkg
    - name: ghcr.io/acme/reports
      package: localhost:5000/acme/reports:fix-duplicates
  ```

  `aer.lock` is not changed, and every command that loads packages prints a
  warning naming each replacement. A replacement must load managed or
  unmanaged as the locked package does, and must depend only on packages
  `aer.lock` pins.
- **`aer package info` prints a package's details.**
  `aer package info <package-file | name:tag>` prints the namespace, package
  format and dependencies of a package file or a published package, and for
  a published package the digest its tag names, the revision it was built
  from (`aer package publish --revision`) and its source URL
  (`aer package publish --source`). `aer package list` prints the source URL
  too, and no longer prints a `Version`, which was 1.0.0 for every package.
- **`aer package show` prints any component of a package.**
  `aer package show <type> <package-file | name:tag> <name>` takes a Metadata
  API type in any letter case, such as `CustomObject`, `ValidationRule` or
  `PermissionSet`, and works on a published package as well as a file. Apex
  classes and triggers, flows, Lightning web components, Aura bundles,
  message channels, duplicate and matching rules and External Service
  registrations print as the source the package stores. Every other
  component prints as Metadata API XML, with its elements in the order
  Salesforce writes them and holding the values aer stores; a warning lists
  any stored value the XML has no element for. A Visualforce page or
  component, static resource or DataWeave resource prints both its XML file
  and its content file. A component of an object is named `<Object>.<Name>`,
  or `<Name>` alone when only one object has a component of that type and
  name, and a custom metadata record `<Type>.<Record>`.
  `aer package show class` still works and prints a warning: it will be
  removed in 1.10, and `aer package show ApexClass` replaces it.
- **`--auto-features=false` and `--feature <feature>=false` turn off feature
  detection.** aer turns on an optional feature or org setting when the
  source references schema that exists only with it: `Account.IsPersonAccount`
  enables Person Accounts, `User.CurrencyIsoCode` multi-currency. Code that
  must compile in orgs without a feature, such as a managed package, then
  compiled in aer where such an org rejects it. `aer test`, `aer exec` and
  `aer server` take `--auto-features=false`, which enables only the features
  named by `--feature` and the org settings a settings file turns on, and
  `--feature <feature>=false`, which keeps one feature off while the others
  are still detected. `--feature <feature>=true` is the same as
  `--feature <feature>`, and naming a feature both on and off is an error.
- **`aer deduce` describes field-level security.** New `grantsFieldRead` and
  `grantsFieldEdit` facts link each permission set and profile, of the source
  and of the packages `aer.lock` pins, to each field it makes readable or
  editable. Profiles are components, named as Salesforce names the profile
  (`Admin.profile-meta.xml` is `Profile:System_Administrator`), with
  `sourceFile`, `sourceDirectory` and `sourcePackage` facts. A new
  `fieldAttribute` fact marks a field `required`, `masterDetail` or
  `permissionable`, so a master-detail field can be told apart from a
  required one. A new example lists the custom fields that no permission set
  or profile grants read access to.
- **The VS Code extension runs tests and anonymous Apex from the editor.**
  Run Apex Test Class and Run Apex Test Method are on the editor's run
  button, the editor's and the Explorer's context menus and the command
  palette; Run Apex Test Method runs the test method the cursor is in.
  Execute Anonymous Apex and Debug Anonymous Apex run an `.apex` file or the
  selected Apex, in the desktop and the web extension: Execute writes the
  debug output, a compile error or uncaught exception, and how the run ended
  to the aer Anonymous Apex output channel, and Debug stops on the first
  statement. The Test Results view opens when a run starts, unless the
  `testing.openTesting` setting says otherwise. The extension works in an
  untrusted workspace with the language server only, and runs tests, debug
  sessions and anonymous Apex once the workspace is trusted. The Debug
  Console no longer fills with a trace of each debugger message, and the
  steps of loading the source and starting a session show as a
  notification.
- **`aer server` runs the tests of a deployment.** A Metadata API deployment,
  through SOAP or REST, runs the Apex tests its `testLevel` and `runTests`
  select against the deployed code and schema, and reports them in
  `deployResult` and `details.runTestResult` with code coverage: for
  `RunSpecifiedTests` and `RunRelevantTests` the coverage of the code the
  deployment saves, with a warning for each class below 75%, and for
  `RunLocalTests` the coverage of all of the org's own code. The tests run in
  a transaction that is rolled back, so a failed test leaves the org as it
  was and a `checkOnly` deployment keeps nothing. `RunRelevantTests` selects
  the changed test classes, tests whose `@IsTest(testFor)` names a changed
  class or trigger, tests within two dependency steps of a changed class,
  tests doing DML on the object of a changed trigger or using a class that
  does, and every test marked critical. As in Salesforce, an unknown `testLevel`, or `runTests` with a
  level other than `RunSpecifiedTests`, fails the deploy request, and a
  `runTests` name that names no test class is skipped.
- **`aer server` serves Lightning Out.** A page on another site can show the
  server's components. `/lightning/lightning.out.js` is the Lightning Out
  (Beta) library, with `$Lightning.use` and `$Lightning.createComponent`, for
  Aura and Lightning web components.
  `/lightning/lightning.out.latest/index.iife.prod.js` is the Lightning Out 2.0
  library, which follows version 2.2.8 of Salesforce's:
  `<lightning-out-application>` starts a session from `frontdoor-url` or uses
  the browser's session with `org-url`, and each component it lists becomes an
  element whose attributes, custom properties and events pass to and from the
  component. `design-system="none"` renders the components without SLDS.
  `LightningOutApp` metadata loads from source, and an app's allowed domains
  limit which sites can show its components. Experience Cloud sites
  (`site-prefix`) are not supported.
- **Pages on other origins can call `aer server`.** `CorsWhitelistOrigin`
  metadata loads from source, and the REST, Tooling, Apex REST, Bulk and OAuth
  endpoints answer an allowlisted origin with an org's CORS headers.
  `/services/oauth2/singleaccess` returns a frontdoor URL that can be used
  once, within a minute, `/secur/logout.jsp` ends a browser session, and the
  authorization code flow checks the PKCE `code_verifier`.
- **Visualforce pages can call `@RemoteAction` methods.** In `aer server`, a
  page whose controller, extensions or components declare remote actions gets
  the remoting library, and its script calls an action as
  `Class.method(args, callback)` or through
  `Visualforce.remoting.Manager.invokeAction` with
  `{!$RemoteAction.Class.method}`, which rendered blank. Arguments, results
  and errors are converted as in Salesforce: a Date arrives as milliseconds, a
  record has no `attributes`, and a Date or Datetime parameter is refused. Each
  call runs in its own transaction as the session's user, and a `@ReadOnly`
  action can query 1,000,000 rows and runs no DML.
- **Visualforce pages render the global variables Salesforce provides.**
  `$User`, `$Organization`, `$Profile`, `$CurrentPage`, `$System` and
  `$ObjectType` rendered empty, and `URLFOR($Action.Account.New)` failed the
  page. These, and `$UserRole`, `$Setup`, `$CustomMetadata`, `$Permission`
  and `$Site`, now render the org's values. `URLFOR` with `$Action` gives the
  classic URL Salesforce gives, and `aer server` answers that URL, opening the
  Lightning page of a record or object. A global or field that does not exist
  fails the page with "Field $Bogus.x does not exist. Check spelling." instead
  of rendering nothing.
- **Visualforce pages name components by namespace.** A page can name a
  component of its own namespace `<ns:Name>` as well as `<c:Name>`, and a
  component of an installed package `<pkg:Name>`, which runs with the
  package's controller and components. As in Salesforce, a page or component
  that names another namespace's component that is not `access="global"` is
  invalid metadata.
- **`aer server` serves the Console Integration Toolkit.** A Visualforce page
  that loads `/support/console/{version}/integration.js` can open, focus, list
  and close the workspace tabs and subtabs of a console app, from a Visualforce
  tab, a record page component or a quick action. Outside a console app the
  methods fail as Salesforce's do. A record the app's workspace mappings place
  under a parent opens as a subtab of the parent's tab, and Setup pages open in
  the Setup app.
- **`aer server` answers more of the UI API.** `object-info` (single and
  batch), `picklist-values` and `records` are served along with `list-ui` and
  `list-records`. Records can be read by fields or layout, singly, in a batch or
  with pages of their child relationships, and created, updated and deleted,
  including `POST records/batch` and an update with `If-Unmodified-Since`.
  Reads respect the user's sharing and field access, and saves run triggers,
  flows and validation rules.
- **Lightning components can be deployed to `aer server`.** A Metadata API
  deployment applies Lightning web components, Aura bundles,
  `LightningOutApp` and `CorsWhitelistOrigin` components, and a retrieve
  returns them. A deployed component replaces the source component of the same
  name until the server stops. With `--watch`, editing any file of an Aura
  bundle reloads the bundle.
- **Screen flows show record fields and run Roll Back Records.** In
  `aer server`, a screen field taken from a record variable renders with the
  object field's label, picklist values, dependent values and required setting,
  and the submitted value is written to the record. Geolocation, address, time,
  encrypted and formula fields are shown as unsupported. A Roll Back Records
  element undoes the records saved since the last screen.
- **Apex in `aer server` can call the server's own API.** With
  `--allow-callouts`, Apex that called the REST or SOAP API of the server it
  ran in waited until the callout timed out. The call now completes, and later
  queries in the same Apex return the records it saved. A callout to
  `URL.getOrgDomainUrl()` needs no Remote Site Setting, and the API accepts the
  session `UserInfo.getSessionId()` returns in anonymous Apex, Apex REST and
  asynchronous jobs.
- **`aer test` reports skipped tests.** When a run skips tests, its totals
  end with their number, as in "Ran 1 tests: 1 passed, 0 failed, 1 skipped",
  and the `test.summary` event of `--json` carries it as `skipped`. The
  count includes the tests that `--filter`, `--filter-path` or `--skip` did
  not select and the tests of the classes `--skip-errors` left out.
- **`aer server` serves records by external ID.** The REST resource
  `/sobjects/<object>/<field>/<value>` reads a record by an external ID field
  with `GET` and `HEAD`, upserts it with `PATCH` and deletes it with
  `DELETE`.

### Fixes and performance

- **`aer server` runs the listed methods of a test class with `@TestSetup`.**
  When a test run listed two or more methods of a class with `@TestSetup`
  (`sf apex run test --tests MyTest.first --tests MyTest.second`), the first
  method passed and each later one failed with "failed to rollback to
  @TestSetup savepoint". With source loaded into a namespace
  (`aer server <dir>@<ns>`), each listed method of such a class failed with
  "failed to create savepoint after @TestSetup". Each listed method now runs
  against the records the class's `@TestSetup` methods created.
- **`aer package create -o` creates the output directory.** Writing a package
  to a directory that did not exist failed; aer now creates the directory.
- **Compiling and running Apex resolve names the same way.** The compile
  check, the runtime and the language server each resolved names in their
  own order, so a program could compile under one rule and run under
  another. Every name and type is now resolved once, when the program
  compiles, and the runtime and the language server use that result. These
  now compile and run as in sfapex:
  - A `Map`'s `values()` whose values are records converts to a single record
    as a query result does, and raises the query result's `QueryException`
    when the map holds no entries or more than one.
  - An assignment inside a collection initializer
    (`new SObject[]{ holder.record = new Account() }`) is a value, and
    `Account.sObjectType.Name` is the Name field's token.
  - `StaticResourceCalloutMock` and `MultiStaticResourceCalloutMock` are
    `HttpCalloutMock`s.
  - The attributes of `Component.Apex.OutputText` and the other dynamic
    Visualforce component types have the types the component reference
    declares (an outputText's `escape` is Boolean and its `value` Object), and
    a custom component's attributes have the types its `apex:attribute`
    declarations give, so they select the matching overload.
- **Static overloads are selected from the nearest class.** With a subclass's
  static `describe(Object)` and its superclass's static `describe(String)`,
  `Child.describe('x')` calls the subclass's method. aer called the
  superclass's.
- **`getOrgDefaults()` works on a list custom setting.** It returned whichever
  record came first; it now returns the last record in creation order, or a
  record with no populated fields when the setting has none.
- **`SObject.put` rejects non-numbers for numeric fields.** Storing a
  Boolean, date or time value, Blob, record or Apex object into a numeric
  field raises `SObjectException` "Illegal assignment from <Type> to
  Decimal", as a String already did. The value was stored and the field's
  next read failed with an error Apex could not catch.
- **A `RowCause` naming an undefined sharing reason fails to compile.**
  `Schema.AccountShare.RowCause.Bogus__c`, where the object defines no such
  Apex sharing reason, raised "Variable does not exist: Bogus__c" only when
  the code ran. It is now a compile error, as in sfapex.
- **Invalid metadata fails the run.** `aer test`, `aer exec`, `aer server` and
  `aer check` report invalid metadata once the schema is ready, and
  `aer test --skip-errors` shows it as warnings. A formula field naming a
  field that does not exist is rejected, as Salesforce rejects it when the
  field is saved; under `--skip-errors` the field is kept without its
  formula. A joined report's custom summary formulas may reference other
  blocks with the `B0#`, `B1#` prefixes.
- **Errors aer used to discard now surface as sfapex reports them.**
  `System.equals` compares as `==` does; an email template render fails when
  a component controller throws; a JWT that does not parse is rejected; a
  non-numeric `Url` port reads as no port; a `LIMIT` or `OFFSET` too large for
  a number raises `QueryException`; a formula over a failed parent formula
  reads null; a flow's number literals are not rounded; describe reports null
  key prefixes; a failed required-field update names the record; and an
  exception thrown by a `hashCode()` override propagates from `Set` and
  `List` operations. A property's declaration line is covered only when the
  property is read or written, not when its instance is constructed.
- **Namespaced names never bind to bare ones.** Subscriber code read
  `Parent__r` on `pkg__Child__c` as `pkg__Parent__r`, `get('pkg__Score__c')`
  on a row queried with `Score__c` raised no exception, and a subscriber
  formula field on a package object read `Score__c` as `pkg__Score__c`.
  Names now resolve in the executing namespace and then as written, and the
  object's namespace never applies, as in Salesforce. A subscriber's field set
  on a managed object has no namespace, and `fieldSets.getMap()` is keyed by
  namespace-qualified names.
- **Dynamic SOQL resolves polymorphic paths as Salesforce does.** A field
  read through a name-pointing relationship (`What`, `Who`, `Owner`) resolves
  against the Name entity, and a field it lacks fails with "No such column
  'X' on entity 'Name'". `Owner.Type` through a single-target `Owner` fails
  with "No such column 'Type' on entity 'User'".
- **Flow text templates and custom notifications behave as in sfapex.** A
  `{!...}` span that the rich text editor split across formatting tags is
  literal text. A Send Custom Notification action faults with
  `MISSING_ARGUMENT` when it names no target and with `INVALID_FIELD` when its
  notification type does not exist, and an unhandled fault fails the
  triggering save with `CANNOT_EXECUTE_FLOW_TRIGGER`.
- **Standard list views carry the names the org shows.** A standard list view
  retrieved from an org, such as Task's `CompletedTasks`, was named by its
  developer name. `ListView.Name` now reads `Recently Completed Tasks`, as in
  the org, and the server's list view pages show that name instead of the
  encoded label.
- **A managed package's standard fields win on its own objects.** When a
  source folder or an unmanaged package added fields to a managed package's
  object, the package's auto-number Name was replaced by a text Name, and a
  record's Name defaulted to its Id.
- **Unmanaged package code is named by its file.** Stack trace frames in an
  unmanaged package named `missing.pkg.cls:23`; they now name
  `<pkg>/<Class>.cls`, and trigger frames end in `.trigger`. In `aer server`,
  an unmanaged package class's `ApexClass.Body` holds its source, and flow
  errors name an unmanaged package by its name and tag or its file.
  `--filter-path` naming the `.pkg` file, or a directory that holds it,
  selects the package's tests.
- **Unmanaged packages use the workspace image.** `aer test` and
  `aer server` parsed and type checked the whole program on every run when
  an unmanaged `.pkg` file was loaded; they now restore the cached workspace
  image.
- **Namespaced source loads all of its rules.** Duplicate and matching rules
  of a source directory loaded into a namespace load qualified with the
  namespace, `aer exec` loads them, and `--default-namespace` applies to Aura
  components and message channels.
- **PostgreSQL storage finds an exported org's Automated Process user.** The
  lookup failed with "nondeterministic collations are not supported for
  LIKE", and aer created a second Automated Process user.
- **`--faketime` applies to orchestration timestamps.** Orchestration runs,
  stages, steps, log entries and the `ReviewedDate` of approval work items
  followed the real clock.
- **Records owned by high-volume portal users have no `Owner` share row.**
  aer wrote an `Owner` row for a record owned by a high-volume portal user;
  Salesforce writes none.
- **Deleting a queue-owned record moves its share rows.** The delete gives
  the record to the deleting user, but the queue kept the `Owner` share row
  and an undelete restored it. The `Owner` row now moves to the new owner and
  the `Manual` rows are removed.
- **`FieldDefinition` and `EntityParticle` report master labels.**
  `FieldDefinition.Label` and `MasterLabel` and `EntityParticle.MasterLabel`
  of a standard field are the field's master label, as in Salesforce:
  `Account Owner` for `Account.OwnerId`, `Account Name` for
  `Contact.AccountId`, and `Billing Address` for the `BillingCity` particle.
- **`User.DefaultCurrencyIsoCode` exists only in a multi-currency org.** The
  field was defined in single-currency orgs too.
- **A `ContentDocumentLink` to a document that does not exist is rejected.**
  The insert fails with `INVALID_CROSS_REFERENCE_KEY` "invalid cross
  reference id"; it used to save.
- **Unrestricted picklists save values of up to 255 characters.**
- **`ORDER BY` on a field that cannot be sorted fails when the query runs.**
  The query raises the uncatchable `System.UnexpectedException`, as in
  Salesforce.
- **`aer test` imports a single `.site` file.** A `.site` file named on the
  command line is loaded as it is when its directory is given.
- **`aer deduce` follows relationship paths in formulas.** A formula field or
  validation rule reading `Contact.Account.Region__c` was recorded as
  referencing only the first lookup field, and some lookups were not found
  at all, so a source directory that read another directory's field through
  a lookup did not depend on it. `aer deduce` now records a reference to the
  lookup field of each hop and to the field the path ends at, and stops at a
  polymorphic lookup.
- **Currency roll-up summaries convert each child's amount.** In a
  multi-currency org a roll-up summed child amounts as they were stored. Each
  amount is now converted from the child's currency to the parent's at the
  `CurrencyType` rates and the total takes the field's scale, and a record
  whose update changes its currency has its currency roll-ups recalculated.
- **Unknown standard action names fail as in Salesforce.**
  `Invocable.Action` throws `TypeException` for a name that is not an action
  type, and a REST request for a standard action aer does not serve returns
  404 `NOT_FOUND` "Invalid Action Type: <name>".
- **`Address.SObjectType` and `Location.SObjectType` fail to compile.** They
  name System classes, and now report "Variable does not exist: SObjectType".
- **Deletes follow sfapex's constraints for every standard child
  relationship.** Whether deleting a parent with children is refused, clears
  the lookup or deletes the children no longer depends on which feature
  defined the objects, and the error names the blocking record by its
  15-character Id.
- **Platform events generated for Health Cloud are delivered.**
  `EventBus.publish` of `CareBnftVrfyRqstStsChgEvent` inserted the event and
  delivered nothing to its trigger.
- **Describe lists only the child relationships the org has.** A child
  relationship from an object behind a feature or setting the schema does not
  have was listed.
- **`Territory2` inserts default unset access levels to Edit.** An insert
  that set no access levels failed unless a `Territory2Settings` file was
  loaded.
- **A `.territory2Type` file named on the command line loads.**
- **A package that has not passed AppExchange security review shares the
  subscriber's governor limits.** In subscriber orgs other than Developer
  Edition orgs, only a security-reviewed package gets its own per-namespace
  limits; another package's queries, publish-immediate DML and other
  per-transaction counts are added to the subscriber's, so a package
  trigger's queries show in the subscriber's `Limits.getQueries()`. aer gave
  every package its own limits. `aer package create --non-certified` builds a
  package whose code counts against the subscriber's limits, and
  `aer package mock` marks a package non-certified when the installed version
  has not passed security review. `aer package list` prints whether a package
  is certified. A package file built before this release is treated as
  certified.
- **Field Service time sheet entries and service resources follow the
  platform's save rules.** A `TimeSheetEntry` takes its `DurationInMinutes`
  from its `StartTime` and `EndTime` on insert and update, and its
  `TimeSheetEntryNumber` is numbered within its time sheet (`TSE-0001`,
  `TSE-0002`, then `TSE-0001` again for the next sheet). An entry whose
  `EndTime` is before its `StartTime` is rejected with `UNKNOWN_EXCEPTION`
  "The Start Time must be earlier than the End Time.", and a `ServiceResource`
  whose `RelatedRecordId` another service resource already has is rejected
  with `DUPLICATE_VALUE`. aer saved these records without the derived values
  and checks.
- **An active flow that leaves out a quick action's required input is
  rejected.** A flow whose quick action call omits an input the action's
  layout requires fails to load with "field integrity exception: unknown
  (Enter a value for the Assigned To ID input parameter.)", as a deploy to
  an org fails, unless `--skip-errors` leaves the flow out. A required
  picklist input with a default value may be omitted.
- **Deleting a list of records keeps their share rows in the recycle bin.**
  Deleting several records at once deleted their manual share rows
  permanently, and undeleting the records restored none of them; the share
  rows now return with the records. Share rows also carry `LastModifiedDate`
  and `LastModifiedById` again.
- **`String` methods charge the heap once.** A `String` method that returned
  a `String` already counted against the heap, such as `String.valueOf(s)`,
  counted it a second time, and a `String` method's result passed to another
  `String` method stayed counted after the call. `Limits.getHeapSize()` now
  matches Salesforce in both cases.
- **`aer test` starts the longest test classes first.** aer records how long
  each test method takes and starts the classes expected to take longest
  first, instead of the classes with the most test methods, and gives a
  long-running class more VMs while others finish, which shortens parallel
  runs. While two or more classes run, at least one in four of them is the
  shortest class not yet started, so results are reported from the first
  seconds of a run.
- **A destructive deployment to `aer server` applies to every request.**
  After a deployment whose destructive changes removed an object, a field, a
  custom metadata record or a workflow rule, some requests still used the
  schema from before the deployment, and a query of a deleted object could
  return its rows. Every request now uses the schema without the removed
  components.
- **Apex runs with less CPU time.** aer no longer recomputes names, method
  signatures, overload choices and relationship lookups on every method call,
  query and statement.
- **Invalid `@AuraEnabled` fields and circular class hierarchies fail to
  compile.** A static `@AuraEnabled` field, or one whose type Lightning
  cannot pass, such as `Set<String>`, compiled. As in Salesforce, they now
  fail with "AuraEnabled fields cannot be static" and "AuraEnabled fields do
  not support type of Set<String>". A class whose superclasses include itself
  fails with "Circular definition".
- **A failed deployment to `aer server` keeps the org's triggers.** After a
  deployment failed and was rolled back, some triggers that were loaded
  before the deployment no longer ran.
- **`aer test` starts tests sooner.** A run over files an earlier run has
  seen reuses that run's prepared schema, its resolved program and its first
  test database, which already holds the program's `ApexClass`,
  `ApexTrigger` and `ApexTypeImplementor` rows. After an edit of class or
  trigger files, a run binds only the changed files and the classes that
  depend on them, and runs the test classes of the changed files first. Test
  classes whose code reads no records, schema or org settings start before
  the rest of the program has loaded. Source loaded into a namespace with
  `--default-namespace` or `<path>@<ns>` now uses the cached workspace image
  too, instead of being parsed and type checked on every run.
- **`aer exec` loads only what a block needs.** A block that reads nothing
  from an org runs with no schema and no database, and loads only the class
  files and methods it names.
- **`aer doc --path` reads only the classes a query names.** After the first
  query over a set of files, a query loads the class files named in it and
  the files those name.
- **`ApiVersion` has one decimal place.** `String.valueOf` of a queried
  `ApiVersion` of `ApexClass`, `ApexTrigger`, `ApexPage` or `EmailTemplate`
  returned `58`; it returns `58.0`, as in Salesforce. `ApexPage` rows take
  their `ApiVersion` and `MasterLabel` from the page's `-meta.xml` file;
  they had no API version and the page's name as label. In `aer test`, a
  Visualforce component has an `ApexComponent` row.
- **`ApexTypeImplementor` lists classes implementing an interface of a long
  namespace.** A class implementing an interface whose namespace has 16 or
  17 characters had no row, because the insert failed with `STRING_TOO_LONG`.
  As in sfapex, the row holds the whole namespace.  In `aer test --watch`,
  editing a class updates its `ApexTypeImplementor` rows and its
  `ApexClass.LengthWithoutComments`.
- **A field set without a description is invalid metadata.** A deploy
  rejects one with "Required fields are missing: [Description]". aer now
  reports it, and `--skip-errors` leaves it out.
- **A top-level enum named like a System enum hides it.** With an enum
  `LoggingLevel`, `Quiddity`, `AccessLevel`, `TriggerOperation`, `JSONToken`
  or `RoundingMode` in source, the bare name is the source enum and its
  constants, and the System enum is read as `System.<Name>`, as in
  sfapex.
- **Mocked packages whose global classes redeclare `Exception` methods
  load.** Salesforce leaves out the `override` keyword when it reports the
  body of a managed global class that redeclares a method of `Exception`,
  such as `getMessage()`, and such a package failed to load with "Method must
  use the override keyword". `aer package mock` adds the keyword, and a
  package mocked with an earlier release gets it when loaded.
- **More `ConnectApi` commerce methods.** `ConnectApi.CommerceStorePricing`
  declares `getProductPrice` and the `getProductPrices` overloads that take a
  `ConnectApi.PricingInput`; calls to it failed to compile.
  `ConnectApi.CommerceCatalog.getProducts` accepts an `excludePrices`
  argument after `excludeMedia`.
- **`Reports.ReportManager.runReport` returns row-level formula values.** It
  returned none; it now returns them. A formula of type `Double` is a number,
  returned by `ReportDataCell.getValue()` as a `Decimal` at the formula's
  scale and shown at that scale by `getLabel()`, and a formula of type
  `DateOnly` is a date. Both were evaluated as text.
- **A segment-triggered flow can read `$Input`.** A flow with trigger type
  `Segment` whose Get Records filter reads a field of `$Input` was rejected
  at load.
- **A dashboard folder without metadata loads.** A dashboard in a folder
  whose metadata file is not in source failed to load with a missing file
  error. It loads with the folder's developer name.
- **Two package files of one namespace and package name are an error.**
  `aer test` and `aer server` report them before type checking.
- **`AsyncOperationTracker.ReferenceEntityId` with B2B Commerce references
  `WebStore`.** The field has the relationship name `ReferenceEntity` and
  references `CreditMemo`, `Order`, `Product2`, `Quote` and `WebStore`,
  whichever the schema defines.
- **`aer test --cluster` workers use less memory and stop before running out
  of it.** A worker decodes a class's method bodies when one of its methods
  first runs. A worker takes another class only while one more test fits in
  its memory; when none fits, it stops, the coordinator runs the remaining
  classes on other nodes, and the node's outcome is `Stopped`. Ctrl-C on the
  coordinator ends its nodes' jobs before it exits.
- **Several aer runs started together on macOS use less memory while they
  load.** Until its tests start, a run on macOS limits its memory to half of
  the machine's physical memory divided by the number of aer runs on the
  machine, and lowers the limit as more runs start. Three runs started
  together on a 16 GB Mac had used 10–12 GB each while loading and written
  to swap; they now use about 5 GB each and finish sooner. `GOMEMLIMIT`
  replaces this limit, `AER_HOST_SHARE=off` gives a run the limit of a run
  alone, and `-vv` prints each limit a run sets.
- **`aer check --fetch-missing` retrieves the outer class of a missing inner
  class.** A reference such as `Outer.Inner` was reported as a missing class
  named `Outer.Inner`, and `--fetch-missing` failed with "Entity of type
  'ApexClass' named 'Outer.Inner' cannot be found". `aer check` now reports
  and retrieves `Outer`, and reports nothing when the source or a loaded
  package defines it. The retrieved metadata is written in source format when
  the directory already holds source format files, and in metadata format
  otherwise, as `force fetch -t` does; it was always written in metadata
  format, which left `objects/X__c.object` files beside `objects/Y__c/`
  folders.
- **A flow that names a package's Apex class without its namespace is
  rejected.** As in a subscriber org, a flow, active or draft, whose Apex
  action names a class of an installed package without the namespace fails
  with "We can't find the <Class> action", and an Apex-typed variable naming
  such a class fails with "`apexClass` is invalid". Naming the class
  `ns__Class` works.
- **Picklist values of a later API version stay hidden on cached runs.** A
  class saved at API 67.0 listed the `CalculationMatrix.UsageType` values
  first available at 68.0 when the run reused cached storage.
- **A component defined differently by two packages, or by the source and a
  package, is an error.** When two packages, or the source and a package,
  defined the same custom field, global value set, label, validation rule,
  static resource or other component in one namespace, a run kept one of the
  definitions, chosen by the order the packages loaded, and reported nothing.
  When the definitions differ, `aer test`, `aer exec` and `aer server` now
  stop before running any code and list each such component as "defined more
  than once with different definitions", with the packages that define it, as
  they do for an Apex class declared twice. Components that are defined alike
  are listed in a warning and the run goes on; a run that starts from the
  cached state of an earlier run prints the warning too. A queue is listed as
  the queue, without its list views unless they differ. `aer package create`
  reports a component that the package being built and one of its
  dependencies both define. The source directories of a run are one unit and
  do not conflict with each other. With `--skip-errors`, `aer test` and
  `aer exec` leave out every definition of such a component, and the fields
  and Apex that use it, and list it in the warning about ignored metadata.
- **`aer test` and `aer exec` exit codes tell failed tests from failed
  runs.** `aer test` exited with 1 both when a test failed and for most
  errors, and with 2 after a crash as for source that did not compile. It now
  exits with 1 only when a test failed, with 2 when the source was rejected
  before any test ran (including invalid metadata, a metadata file that does
  not load and a flow that does not convert), with 3 when the license stopped
  the run or did not let it start, and with 70 for any other error. `aer exec`
  exits with 1 when the anonymous Apex ends with an uncaught exception, 2 when
  it or the source it loads does not compile, and 70 for any other error, and
  `aer check` exits with 70 for an error in aer.
- **`--skip-errors` skips more metadata files that do not parse.** An org
  settings file (`.settings`), web link, Visualforce page or component, custom
  labels file or object hierarchy relationship that did not parse stopped the
  import even with `--skip-errors`. Each is now listed as a metadata failure
  and skipped.
- **`aer test --watch` fails a rerun on a type error.** After an edit that
  left a class with a type error, a watch rerun ran the tests anyway or failed
  each test with the error. The rerun now fails with the compile error, as a
  run without `--watch` does, and the `runCompleted` event of `--json` carries
  the error.
- **The debugger reports why it stopped and accepts more breakpoints.** Every
  stop was reported as a breakpoint; a stop is now reported as an entry, a
  step or a breakpoint. Continue after a stop on entry, or after a step onto a
  line with a breakpoint, no longer stops on that line again. Breakpoints can
  be set on instance field declarations and on constructor lines.
- **Test results report where a failed test failed and keep sub-millisecond
  durations.** A failed test's file and line were reported only with coverage
  tracking on; they now come from the innermost frame of the exception's stack
  trace that names a file. `durationMs` keeps its fraction, so a test that ran
  in under a millisecond no longer reports 0.
- **Go to definition and find references work on every segment of a type.**
  The language server found nothing on a type in a declaration
  (`Types.Rec record;`, `List<Types.Rec> records;`), and in a project opened
  with a namespace it found nothing for `Outer.Inner`. Each segment and type
  argument of a type reference now resolves.
- **Runs start faster and use less memory.** Each test VM's database read
  every trigger aer generates when it opened, over 10,000 for a large schema
  and about 100 MB of memory per VM; a trigger is now read when a statement
  first needs it. A cached run's schema is decoded, and the schema's formulas
  parsed, on several CPUs, and the running user's permissions are cached with
  the program instead of being loaded before the first test. A short test
  class no longer waits after its last method for a second VM it does not
  use. `aer deduce` and `aer package why` run faster and use less memory.
  Each test no longer scans every field of the schema on its first describe
  of an object, `aer test` loads unmanaged package files in parallel, a
  package's inline SOQL is parsed faster at load, and reading a System enum
  constant takes fewer lookups.
- **Apex rejects `RecordTypeId` on an object with no record types.** A
  reference to `RecordTypeId` or `RecordType` on such an object compiled and
  failed only when it ran. As in sfapex, it now fails to compile with
  "Field does not exist: RecordTypeId on Contact" in an SObject constructor,
  "Variable does not exist: RecordTypeId" or "Variable does not exist:
  RecordType" in Apex, and "No such column" or "Didn't understand
  relationship 'RecordType'" in inline SOQL.
- **`aer server` deploys only what `package.xml` lists and reports retrieves
  as the org does.** A deployment saved components its `package.xml` did not
  list and reported every component as changed. A class, trigger, object
  child, label, workflow or sharing rule missing from `package.xml` now fails
  with "Not in package.xml", other unlisted components are skipped, and a
  component is reported as changed only when the deployment changes it. The
  SOAP Metadata API answers `checkStatus`, which the force CLI polls deploys
  and retrieves with, and a retrieve starts as `Queued`. In a namespaced org
  a retrieve names the org's own components without the namespace and
  accepts a member named either way, and a retrieve naming `packageNames`
  fails with `INVALID_CROSS_REFERENCE_KEY`. `listMetadata` lists custom
  permissions, global value sets and permission set groups, and a retrieved
  global value set keeps its master label and sorted flag.
- **`aer server` serves the REST API versions Salesforce does.** Versions
  v31.0 through the latest and `latest` are served, v20.0 through v30.0
  return `410 GONE`, and any other version is `404`. A SOAP login's
  `userInfo` names the organization and the user's profile with 18-character
  Ids.
- **`User` has no `IsDeleted` field.** As in Salesforce,
  `SELECT IsDeleted FROM User` fails, and a describe of `User` does not list
  the field.
- **A flow condition "Is Changed" equal to false is evaluated.** A
  record-triggered flow's `$Record.Site` Is Changed `false` condition was
  evaluated as Is Changed `true`, so the outcome ran when the field had changed
  and not when it was unchanged.
- **A callout after starting a job is refused.** A callout made after
  `System.enqueueJob` or `Database.executeBatch` in the same transaction was
  sent. As in sfapex, it raises `CalloutException` "You have uncommitted
  work pending. Please commit or rollback before calling out".
- **Visualforce pages read static and inherited controller properties.** A
  static property rendered empty, and so did a property of the controller's
  superclass inside a function such as `UPPER`. Both now render their values.
- **An exception in a Visualforce controller's constructor fails the page.**
  The page rendered with its merge fields empty.
- **Child relationships render on a standard controller page.** An
  `<apex:repeat>` over `{!Account.Contacts}` rendered no rows in `aer server`.
  It now renders the record's children, and `first` and `rows` select which.
- **Element ids inside Visualforce components match Salesforce's.** The
  component's own tag now counts as a level of the id, so an element that was
  `j_id0:j_id1:op` is `j_id0:j_id1:j_id2:op`.
- **`UserInfo.getUiThemeDisplayed()` returns the Lightning theme.** On a
  Visualforce page shown inside Lightning Experience, it and `getUiTheme()`
  return `Theme4d`, or `Theme4u` in a console app. They returned `Theme3`.
- **Methods in an anonymous block read its variables in a namespace.** With
  `aer exec --default-namespace`, a method declared in the block read the
  block's variables as null, and so did an argument passed from one.
- **An error from a validation rule on the record lists no fields.**
  `Database.Error.getFields()` had one empty element for a rule whose error is
  shown at the top of the page; the list is now empty.
- **`FieldSetMember.getDbRequired()` is true for fields that cannot be null.**
  It was false for a field such as `CreatedDate`. It is false for a checkbox.
- **`ContentDocumentLink.LinkedEntityId` describes every object it can
  reference.** `getReferenceTo()` left out custom objects, `EmailMessage`,
  `CollaborationGroup`, `Entitlement`, `ServiceContract` and
  `ContractLineItem`.
- **A flow that names a Person Account field enables Person Accounts.** A flow
  reading `$Record.PersonEmail` or a `__pc` field ran without the Person
  Account fields unless something else in the source enabled them.
- **Read Account requires Read Contact in an org with Person Accounts.** As in
  Salesforce, inserting, updating or deleting `ObjectPermissions` rows outside a
  test so that a permission set has Read Account without Read Contact fails with
  `FIELD_INTEGRITY_EXCEPTION` "Permission Read Account depends on permission(s):
  Read Contact", and `aer server` refuses to deploy such a permission set or
  profile.
- **An active flow with a screen that hides both Back and Finish is
  rejected.** As a deploy does, aer reports "You can set either allowFinish or
  allowBack to false, but not both." `--skip-errors` leaves the flow out.
- **A Visualforce quick action without a width is invalid metadata.** aer
  reports "Required fields are missing: [Width]", as a deploy does.
- **The APIs of `aer server` no longer accept the browser's session cookie.**
  As in an org, the REST, Tooling, Apex REST, Bulk, user info and CometD
  endpoints read the session from the `Authorization` header, the
  `X-Sfdc-Session` header or `access_token`. A REST request without a session
  gets `401` with the error code `INVALID_SESSION_ID`; the error had a format
  of aer's own.
- **`aer server` pages load without network access.** Lightning web component
  previews and the server's own pages loaded the LWC engine, the syntax
  highlighter and fonts from public sites. They are now part of `aer`.
- **`Test.stopTest()` runs asynchronous jobs in sfapex's order.** It ran
  the pending jobs in the order they were enqueued, and ran each batch job's
  `start()`, `execute()` and `finish()` before the next job. As in
  sfapex, future methods now run first, in the order they were called, and
  the other jobs follow in the order they were enqueued. A batch job's scopes
  run after the jobs waiting when its `start()` finishes, and its `finish()`
  after the jobs waiting when the scopes finish, so two batch jobs run
  `start()`, `start()`, `execute()`, `execute()`, `finish()`, `finish()`.
- **A scheduled job that throws in `Test.stopTest()` stays scheduled.** A test
  that caught the exception `Test.stopTest()` threw and then aborted the job
  still failed. As in sfapex, the job runs again when the test method
  returns, and that run fails the test unless the test aborted the job.
- **Batch scopes leave out null elements.** A batch job whose `start()`
  returns an Iterable ran scopes that held its null elements, and ran a scope
  for an Iterable that held only nulls. The null elements are now left out, and
  no scope runs when none remain.
- **Exceptions built by a constructor of their own have the default message.**
  For an exception class that declares a constructor, `new OrderException(2)`
  had a null `getMessage()` and `new OrderException('label', 2)` took
  `'label'` as its message. As in sfapex, such an exception has the
  message `Script-thrown exception` and no cause until the constructor sets
  them; only the constructors every exception inherits read their arguments as
  the message and the cause.
- **Trigger coverage counts the methods and classes a trigger declares.** The
  declaration line of a method declared in a trigger, and the lines of a class
  declared in a trigger, were left out of the trigger's coverage. As in
  sfapex, they are now locations of the trigger, covered when they run.
- **SOQL binds of records a lookup cannot hold fail to compile.** As in
  sfapex, binding a list or set of records to a lookup that cannot point to
  their object reports "Invalid bind expression type of Contact does not match
  domain of foreign key", binding them to the `Id` field of another object
  reports "Invalid bind expression type of Contact for Id field of SObject
  Account", and binding a variable declared `SObject` with `=` to an Id field
  reports "Invalid bind expression type of SObject for column of type Id".
- **Future methods refuse collections of collections as parameters.** A
  parameter such as `Map<String, List<Integer>>` compiled. As in sfapex,
  it now reports "Future methods do not support parameter type of
  Map<String,List<Integer>>", and each such parameter of a method is reported.
- **An upsert fails when its external ID matches two records.**
  `Database.upsert` by an external ID field that is not unique succeeded when
  two stored records had the value. It now fails with `DUPLICATE_EXTERNAL_ID`
  "<field label>: more than one record found for external id field: [<Ids>]",
  as in sfapex.
- **Task and Event share the field permissions of the fields both have.** An
  org stores one permission for a field such as `Type`, `Description` or a
  custom Activity field as a `FieldPermissions` row on each object. Granting
  `Event.Type`, in a permission set file or with DML, left `Task.Type`
  without access. Inserting, updating or deleting one row now writes the other,
  a second row for a field fails with `DUPLICATE_VALUE`, and a filter on
  `FieldPermissions.Field` compares fields: `Field = 'Task.Type'` matches the
  `Type` rows of every object. Task and Event now have the
  `IsVisibleInSelfService` field.
- **A permission set that repeats another's name and label fails on the
  label.** The insert failed with `DUPLICATE_DEVELOPER_NAME`; it now reports
  `DUPLICATE_MASTER_LABEL` on `Label`, as Salesforce does.
- **The REST and Bulk APIs of `aer server` apply the session user's access.**
  The `query` and `queryAll` resources ran as the server's default user in
  system mode, the `describe` resource listed every field, a record `GET` read
  in system mode, and REST creates, updates, upserts and deletes and Bulk API
  1.0 and 2.0 jobs checked only whether a field was createable or updateable.
  Each now applies the user's object permissions, field permissions and
  sharing. A query reports an object the user cannot read with `INVALID_TYPE`
  and a field with `INVALID_FIELD`, `FIELDS()` leaves out the fields the user
  cannot read, and `WITH SECURITY_ENFORCED` is a `MALFORMED_QUERY`. A describe
  or record read leaves out the fields the user cannot read, and a record the
  user cannot read is `NOT_FOUND`. A write the user has no access for fails
  with the error code and message Salesforce returns. An upsert matches only
  the records the user can read, and an upsert by a field that is not unique
  requires View All on the object. Remote Objects on Visualforce pages report
  Salesforce's error messages, and a `JSON_PARSER_ERROR` gives the field's
  type and the position of the member in the body.
- **Debug sessions of the js/wasm build stop when the page ends them.** A
  debug session started with `aerDebugStart` or `aerDebugExec` that the page
  ended before sending `configurationDone` left its run waiting, so the next
  debug session never started. A session ended while aer loaded the sources
  and built the org stopped only after the current loading step finished.
  Such a session now ends its run, loading stops at the next class, batch of
  schema statements or metadata record, and `aerDebugSend` no longer waits
  for a run that has not started. Evaluating a method call on a frame
  variable, such as `prices.size()`, no longer builds the schema of every
  feature first.

## v1.6.54 — 2027-01-01

- **`hashCode()` returns sfapex's values.** `hashCode()` of a List, Set
  or Map, of a record, of an enum value and of field and object tokens
  returned values that differed from sfapex's, and so did the hash codes
  of collections holding Decimal, Id, Long or Double values. They are now
  computed as sfapex computes them, and `Time.hashCode()` is available.
- **`(?i)` in a regex folds only ASCII letters.** As in Java, a
  case-insensitive pattern matches other letters in either case only with
  the `(?u)` or `(?U)` flag, so `(?i)div` no longer matches `dİv` and
  `String.replaceAll` no longer replaces text that sfapex leaves alone.
  `\w` and `\d` match only ASCII characters, so
  `'aé'.replaceAll('\\w', 'x')` returns `xé`. Formula `REGEX()` follows the
  same rules.
- **`BatchApexErrorEvent.JobScope` lists the chunk's record Ids.** When a
  batch chunk of records failed in `execute()`, the event's `JobScope` held
  the scope list's string form (`(Account:{Id=001...})`). As in sfpaex,
  it now holds the records' Ids separated by commas, so a trigger that
  splits `JobScope` on commas and casts each item to an Id works.
- **A file published to a record that files cannot be linked to fails on
  `FirstPublishLocationId`.** Inserting a ContentVersion whose
  `FirstPublishLocationId` is a record such as a Pricebook2 stored the
  version and then failed with an error on `LinkedEntityId`. As in
  sfapex, the insert now fails with `FIELD_INTEGRITY_EXCEPTION` on
  `FirstPublishLocationId` and stores nothing, so code that retries without
  a publish location when the error is on that field saves the file.
- **`Id.getSObjectType()` fails for a key prefix no object has.** An Id such
  as `a0Z000000000000AAA` whose prefix belongs to no custom object resolved
  to a standard object, or to `CustomObject__c` or `CustomMetadata`. It now
  raises `Cannot locate Apex Type for ID`, as in sfapex.
- **Assigning `RestRequest.headers`, `RestRequest.params` or
  `RestResponse.headers` fails to compile.** As in sfapex, an assignment to
  `RestRequest.headers` or `params` fails with "Final members can only be
  assigned in their declaration, init blocks, or constructors", and one to
  `RestResponse.headers` with "Variable is not visible".
- **A method call on `true` or `false` fails to compile.** A call such as
  `true.hashCode()` compiled, and `aer exec` crashed when it ran it. As in
  sfapex, it now fails with "Variable does not exist: true".
- **`Metadata.CustomMetadataValue.field` keeps the name assigned to it.** In
  a namespaced org, a custom field name assigned without the namespace was
  read back with the namespace added. It now reads back as written, as in
  Salesforce.
- **String methods and method calls are faster.** `charAt()`,
  `substring()` and `length()` on long strings, calls to methods of classes
  with large hierarchies, and the start of each test method take less time.

## v1.6.53 — 2026-12-31

- **Flows that read person contact fields enable Person Accounts.** A
  record-triggered flow on Account that read a person contact field
  (`$Record.Sex__pc`) in a formula failed at startup with "Field Sex__pc
  does not exist" unless Apex code also used Person Accounts. A flow that
  reads a person account field or relationship (`__pc`, `__pr`,
  `PersonEmail`, `PersonContact`) now enables Person Accounts, in
  `aer test` and `aer server`.

## v1.6.52 — 2026-12-30

- **A record inserted from `clone()` stays a clone until its transaction
  ends.** As in sfapex, a later update, delete or undelete of the record in
  the same transaction is the save of a clone in its triggers (`isClone()`,
  `getCloneSourceId()`), whichever instance the save is given. aer treated
  the save as a clone only when it was given the instance `clone()`
  returned, so an update of a queried copy, of a new instance with the
  record's Id, or in a Queueable that `Test.stopTest` runs saved the record
  as an ordinary one.
- **Duplicate rules run when a roll-up summary updates its parent.** Saving
  a child of a roll-up summary updates the parent, and as in sfapex the
  parent's duplicate rules run on that update. A rule whose matching rule
  has a State item runs on every update, even one that changes none of its
  fields, and compares the records of one update call with each other, so
  inserting a child of an account that already has a duplicate fails with
  `DUPLICATES_DETECTED` on the child's row and rolls the child back. aer
  saved the child. `DuplicateRuleHeader.allowSave` applies to the roll-up
  update and to the updates a record-triggered flow makes during the save.
- **The Street matching method compares the parts of a street.** It scores
  the street number, name, suffix and suite separately. It compared whole
  addresses, so two addresses that differed only in the street number
  matched.
- **After triggers and after-save flows read saved state and country
  names.** When a save supplied only the state or country code, they read a
  blank name, and after an update of the code they read the old name. They
  now read the names and codes the save stored.

## v1.6.51 — 2026-12-30

- **Async jobs refuse callouts they may not make.** As in sfapex, a callout
  from a `@future` method without `callout=true` or from a Queueable that
  does not implement `Database.AllowsCallouts` raises
  `System.CalloutException`, and a callout from a Schedulable's `execute`
  raises `System.CalloutException`: "Callout from scheduled Apex not
  supported." A batch that does not implement `Database.AllowsCallouts` has
  a callout limit of 0: `Limits.getLimitCallouts()` returns 0, and its first
  callout raises the uncatchable `System.LimitException: Too many callouts:
  1`. A Queueable's Finalizer may make callouts whether or not the Queueable
  could. `Http.send` of a request without an endpoint raises
  `System.CalloutException: Endpoint can not be null`.
- **Async jobs outside a test run in transactions of their own.** A future
  method, a Queueable, a scheduled job and each phase of a batch job start
  with the initial values of static variables, as in sfapex, instead of the
  values left by the transaction that queued them or by an earlier phase.
  When a Queueable fails, its DML and the platform events it published are
  rolled back before its Finalizer runs, and the Finalizer's own work is
  kept, so a job the Finalizer enqueues now runs. The work of a Finalizer
  that throws is rolled back. In a test, async jobs still run within the
  test's transaction.
- **`aer exec` delivers platform events published by anonymous Apex.** Such
  events never reached their subscriber triggers. They are now delivered
  after the block commits, each delivery in a transaction of its own, before
  the queued async jobs run, and again whenever the triggers or jobs publish
  more events.
- **A failed batch scope is written to the debug log.** When a batch's
  `execute()` throws, the log reads "Async job <Id> scope <n> of <total>
  failed:" followed by the exception's type, message and stack trace.
- **Read-only trigger records raise `FinalException`.** Changing a field of
  a `Trigger.new` record in an after trigger, or of a `Trigger.old` record
  in any trigger, with an assignment or `put()`, raises
  `System.FinalException: Record is read-only`, as in sfapex. Assigning to a
  field of `Trigger.old[i]` with `=`, a compound assignment, `++` or `--`
  fails to compile with "Expression cannot be assigned".
- **Insert and upsert refuse a list holding the same record twice.** As in
  sfapex, insert, upsert, `Database.insert` and `Database.upsert` raise
  `System.ListException`: "Before Insert or Upsert list must not have two
  identically equal elements", before any row is saved.
- **Lead inserts require `Company`.** An insert of a Lead without
  `Company` fails with `REQUIRED_FIELD_MISSING`, "Required fields are
  missing: [Company]", unless the org has person accounts.
- **Set and Map fixes.** `Set.addAll` returns true when the set changed and
  false when it did not; it returned an unrelated value. A Set no longer
  finds a record whose fields changed after it was added: as in sfapex,
  `contains()`, `add()` and `remove()` look the record up by the field
  values it had when it was added, as a Map does for its keys.
  `new Map<Id, SObject>(records)` raises `System.ListException: Row with
  null Id at index: <n>` for a record without an Id, instead of leaving the
  record out.
- **Bare field names resolve through superclasses and enclosing classes as
  in sfapex.** A subclass reading a private field of its superclass by its
  bare name fails to compile with "Variable is not visible: Base.name", as a
  read through `this` already did. A nested class whose superclass has a
  private field, and whose enclosing class declares a field of the same name,
  reads the enclosing class's field by the bare name; it failed to compile
  with "Variable is not visible".
- **An inline query locator's access failure is reported as `tmpVar1`.**
  When `Database.getQueryLocator` runs an inline query with a bind in user
  mode (`WITH USER_MODE`, `AccessLevel.USER_MODE`, or no access mode from
  API 67.0) and the running user cannot read the query's object or one of
  its fields, the error is "Variable does not exist: tmpVar1", as in sfapex,
  including in a batch's `start()`. aer reported the object or field.
- **Debugger fixes.** Step In and Step Over, and the stop on entry, stop
  once on a line with a breakpoint; they stopped twice. A breakpoint in a
  loop body that is a single statement, or in a loop written on one line,
  stops on every iteration rather than only the first. With the Uncaught
  Exceptions breakpoint set, the debugger stops on an exception that ends a
  Queueable, a future or scheduled job, or a batch scope run after an
  anonymous block, and for a Queueable it stops before the Finalizer runs.

## v1.6.50 — 2026-12-28

- **`JSON.deserializeUntyped` and `JSONParser` raise `JSONException` for
  numbers out of range.** `JSON.deserializeUntyped` returned a Decimal for a
  whole number larger than the largest `Long` and for a number such as
  `1e9999999999`, and `JSONParser.getDecimalValue()` on `1e9999999999`
  stopped the run with an error Apex could not catch. As in sfapex, both now
  raise `System.JSONException` with sfapex's message and location, such as
  "Exponent overflow. at [line:1, column:2]". `JSON.deserialize` and
  `JSONParser` convert a number to the target type as sfapex does.
- **A number field can hold a NaN or infinite Double.** `put()` and JSON can
  store `Double.NaN` or an infinite Double in a number field. As in sfapex,
  reading such a value from the field, or passing it where a Decimal is
  expected, raises `System.MathException`. DML checks field values before any
  trigger runs and again after each before trigger, before triggers see a
  number as a Decimal with the field's scale and a text value already
  trimmed, and a field default is stored without a range check. The error for
  a number too large for its field prints the number as sfapex does.
- **A number field without decimal places keeps the scale of the saved
  value.** For a custom number, currency or percent field with no decimal
  places, `Trigger.old` now reads `2.0` for a value saved as `2.0`, as in
  sfapex. A query returns `2`.
- **An exception thrown by a trigger fails the records of its chunk.** As in
  sfapex, when a trigger throws during DML on more than 200 records, the
  `DmlException` lists every row of the chunk of 200 the trigger ran for,
  and the triggers of the other chunks still run. The error of each record is
  the one `addError()` added to it or the exception, as sfapex reports it for
  each DML operation. An undelete of records of several objects restores them
  in the order sfapex does.
- **Code coverage counts the same lines as sfapex.** A field token read from
  an object name (`Account.Name` passed as a `SObjectField`) is no longer
  counted as a line. The line of the opening brace of a `for`, for-each or
  `while` body is counted, and covered only when the body runs, and a
  `catch` clause is counted on the line of its body's opening brace.
- **More errors match sfapex.** A `GROUP BY` on a field that cannot be
  grouped raises the uncatchable `System.UnexpectedException`, and no
  `finally` block runs for an exception Apex cannot catch. An ordering
  comparison with a `null` literal (`x < null`) and a Decimal argument for a
  Double parameter of a standard library method fail to compile.
- **A query locator on a query with `OFFSET` returns no rows.** As in sfapex,
  `Database.getQueryLocator` accepts a query with `OFFSET`, even
  `OFFSET 0`, but the locator returns no rows, a `StandardSetController`
  built on it has no records, and `Limits.getQueryLocatorRows()` counts
  none. A batch job whose `start()` returns such a locator fails with
  `System.UnexpectedException`. `FOR UPDATE` combined with `OFFSET` is
  rejected. `Database.executeBatch` raises `System.AsyncException` and
  `System.enqueueJob` raises `System.SerializationException` for a job
  whose state holds a `Database.QueryLocator` or a `System.Savepoint`, a
  `Database.Stateful` batch that keeps one fails after that phase, and a test
  that schedules such a job fails with `System.SerializationException`, even
  when the job was aborted. The stack trace of a test failed by
  `Assert.fail` starts with "External entry point".
- **`Database.getQueryLocator` and cursors refuse queries sfapex refuses.**
  `getQueryLocator` raises `QueryException` for a query with `FOR UPDATE`
  ("You cannot lock records in Batch Apex using FOR UPDATE"), a `COUNT()`
  query ("use countQuery() for [select count()...] queries") and an aggregate
  query that returns rows. `Database.getCursor` and
  `Database.getPaginationCursor` refuse aggregate queries and `FOR UPDATE`.
  An inline aggregate query passed to the one-argument `getQueryLocator`
  fails to compile, and so do `ORDER BY` and a `COUNT()` query combined
  with `FOR UPDATE`; in dynamic SOQL these raise `QueryException`. A field
  the object does not have in `GROUP BY` was ignored; it is now reported as
  "No such column". An Id passed as the query string of `Database.query`,
  `countQuery`, `getQueryLocator`, the cursor methods and their `WithBinds`
  variants raised an error Apex could not catch.
- **Grouped and aggregate `FOR UPDATE` queries run on PostgreSQL.** With a
  PostgreSQL `--db`, a query with `GROUP BY` or an aggregate function that
  ends in `FOR UPDATE` failed with "FOR UPDATE is not allowed with GROUP BY
  clause". It now runs, as in sfapex.
- **Maps and Sets call `equals()` on the same key as sfapex.** A Map
  lookup (`get()`, `containsKey()`, `remove()`, `put()`) calls
  `equals()` of the argument. Once `keySet()`, `values()`, `toString()`,
  `hashCode()` or `equals()` has been called on the Map, or it has been
  rendered as text or compared with another Map, it calls `equals()` of each
  key it holds instead, as do its clones and copies. A Set does the same once
  it has been rendered as text. aer always called the argument's `equals()`,
  so a lookup returned the wrong result when the keys' `equals()` methods
  disagreed.
- **A session-activated permission set group's summary permission set
  requires activation.** For a permission set group inserted with
  `HasActivationRequired` true, the summary permission set now has
  `HasActivationRequired` true and `Type` Session, as in sfapex.
  `<hasActivationRequired>` in permission set group source is read, and only
  the first update that changes a group's `HasActivationRequired` is
  applied, as in sfapex.
- **`Integer`, `Long` and `Decimal` `valueOf` read Unicode digits.**
  `Integer.valueOf('\u0663\u0660')`, 30 in Arabic-Indic digits, raised a
  `TypeException` although `isNumeric()` returned true; it now returns 30,
  as in sfapex. `isNumeric()`, `isAlpha()`, `isWhitespace()`,
  `isAllUpperCase()` and the other String character tests classify
  characters as sfapex does: characters above U+FFFF fail every test, the
  no-break spaces are not whitespace, and `isNumericSpace()` accepts only
  U+0020 as a space.

## v1.6.49 — 2026-12-23

- **`===` and `!==` compare references.** `===` compared numbers, Booleans
  and Strings by value, so `(Object) 1 === (Object) 1` was true. As in sfapex,
  the operators now compare references. Two reads of the same List element or
  of the same field of a class return the same object, and each read of a
  number, Date or Id field of a record returns a new object. `===` on two
  primitives fails to compile.
- **An overloaded method is selected by the static type of its arguments.**
  `pick(values[0])` on a `List<Object>` that contains a String ran
  `pick(String)`; as in sfapex, it runs `pick(Object)`. A stub call passing
  `(Object) 'x'` was reported to the `StubProvider` as a call of the `String`
  overload. A query, a child relationship or the `values()` of a Map passed
  to a method with a record overload and an `Object` overload ran the
  `Object` one; `take(account.Contacts)` now runs `take(Contact)`. For such
  an argument the order is a list of the row's type, the record,
  `List<Object>`, then `Object`.
- **A record's `Type` field is a String in overload selection.** An
  expression reading a field named `type` was treated as a `System.Type`, so
  passing `opp.Type` to a method with `String` and `Type` overloads ran the
  `Type` overload.
- **A list of another object's records is not converted.** A
  `Database.query()` of Account assigned to a Contact variable was stored in
  the variable; it now raises `System.TypeException` ("Invalid conversion
  from runtime type List<Account> to Contact"). A list declared
  `List<SObject>` that contains Accounts raised "Invalid conversion from
  runtime type List<Account> to List<Opportunity>" only when it was assigned
  from a variable; a method result, a field, a list element, a cast, a
  conditional, `clone()` and `Database.query()` are now checked too.
- **Code that uses a list as a record does not compile.** aer accepted a cast
  of a list variable to a record, a field access on a list variable
  (`rows.LastName`), a path through a child relationship
  (`a.Contacts.LastName`), and calls such as `rows.get('LastName')` and
  `rows.add(1, new Contact(), 3)`. As in sfapex, only a query,
  `Database.query()`, a child relationship or the `values()` of a Map is
  converted to its one row, and a field of a child relationship can be
  accessed only after `?.`, parentheses or a space before the dot.
- **`Iterator` and `Iterable` conversions match sfapex.** An interface
  extending `Iterable<T>` was rejected where an `Iterable<T>` is expected.
  A cast of a List's `iterator()` to an `Iterator` of another type and an
  assignment of an `Iterator<Account>` to an `Iterator<Object>` compiled;
  both are now errors.
- **In a nested class, a name that is both an enum and an instance field of
  the enclosing class is the enum.** With `public enum Mode` and
  `public Mode mode` in the enclosing class, `Mode.FAST` in a nested class
  was evaluated as the field and raised `NullPointerException`. A bare type
  name is resolved in the same order as in sfapex: an inner type of the class
  and of the classes enclosing it, then of each superclass and the classes
  enclosing it, then of the superclasses of the enclosing classes, and last a
  top-level type.
- **`Decimal.longValue()` returns a `Long`.** It returned an `Integer`, so
  the result assigned to an `Object` was `instanceof Integer`, and a Decimal
  above 2^53 lost its last digits: `9007199254740993.7` returned
  `9007199254740994`.
- **`String.format` leaves a placeholder with no argument unchanged.**
  `String.format('a {0}', null)` returned `a null`; it now returns `a {0}`,
  as in sfapex. A malformed pattern such as `{}` or `{0,bogus}` was
  formatted or returned unchanged; it now raises `StringException`.
- **`Type.isAssignableFrom` applies assignment conversions.**
  `Long.class.isAssignableFrom(Integer.class)` was false. Integer to Long and
  the other implicit conversions of an assignment are now applied, to List
  elements and Map values as well, and a `Map<String, Integer>` is
  `instanceof Map<String, Long>`.
- **`Type.forName` returns null for an SObject with an unknown qualifier.**
  `Type.forName('Invalid.Class.Name')` returned the Name object and
  `Type.forName('System.Account')` returned Account. As in sfapex, an SObject
  is found only by its simple name, by `Schema.<name>`, or, for a custom
  object, by its namespace and local name (`ns.Widget__c`).
  `Type.forName('Schema.Account')` now equals `Account.class`,
  `Schema.Location.class.newInstance()` creates a Location record instead of
  a `System.Location`, `Type.forName('List<Bogus>')` is null, and
  `Type.forName('Iterable<String>')` is the `System.Iterable` Type instead of
  null. `String.valueOf(List<Object>.class)` is `List<ANY>`, and
  `Type.forName('ANY')` now returns the Object type. `String.valueOf` of a
  Set that contains the Type of an inner class is `{Outer.Inner}`; it was
  `{Outer$Inner}`.
- **`Test.createStub` raises `TypeException` for a class sfapex cannot
  stub.** That is a class with a non-private instance method whose signature
  uses `Exception` or a generic interface, or with an instance method that has
  no access modifier. aer created the stub.
- **The maps returned by `Schema.getGlobalDescribe()` and `fields.getMap()`
  are read-only.** `put` on either raises "System.FinalException: Collection
  is read-only". `String.valueOf` of a describe result lists the values of
  its getters. `System.assertEquals` of a describe result and a token, each
  assigned to an `Object` variable, passed; it now raises `TypeException`.
  `SObjectType.Account` is a `DescribeSObjectResult`, so assigning it to an
  `SObjectType` variable fails to compile.
- **A dynamic SOQL bind name can contain `$`.** `Database.queryWithBinds`
  failed with "unexpected token: '$'" on a bind such as `:var$0`. As in
  sfapex, the value comes from the `bindMap` key `var$0`.
- **Field lengths are counted in UTF-16 code units.** DML counted characters,
  so an 80-character field accepted 80 emoji, which sfapex rejects with
  `STRING_TOO_LONG` because each emoji is two code units, the unit
  `String.length()` returns. `EventBus.publish` counted UTF-8 bytes, so a
  Long Text Area field of length 32,768 rejected 10,923 euro signs.
  `AllowFieldTruncation` cut at a byte offset, which removed too much text
  and could leave part of a character. As in sfapex, the value quoted in a
  `STRING_TOO_LONG` message contains a decimal character reference such as
  `&#128512;` in place of each character above U+FFFF.
- **Field history is written for lookup changes and record creation.**
  Changing a tracked lookup failed with
  `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST` ("bad value for restricted
  picklist field"). The history row's `Field` is now the relationship name
  for a standard lookup, such as `Owner`, and the API name for a custom
  lookup, and the `Field` picklist has the same values. As in sfapex,
  inserting a record on an object with history enabled writes a history row
  with `created` in `Field` and no values.
- **A flow receives the unchanged input values of a custom screen
  component.** An attribute reached the flow only when the component
  dispatched a `FlowAttributeChangeEvent`, so a value the flow passed in was
  null after the screen unless the user changed it. On Next or Finish, the
  flow now receives the input value of each attribute that a visible
  component did not change. The changes a component dispatched are applied
  again when its screen is shown after a validation error or Previous.
- **`aer server` reports a loaded package as licensed.**
  `UserInfo.isCurrentUserLicensed('<namespace>')` returned false for a
  package loaded with `--package`; it now returns true, as under `aer test`.
  With a PostgreSQL `--db`, a job queued while a batch job ran waited for the
  batch to end; it now starts when a worker is free.
- **`aer lsp` loads the project of the opened file.** When the editor's
  workspace root contains several checkouts and has no `sfdx-project.json`
  or `package.xml`, aer loaded every checkout and ignored their
  `sfdx-project.json` files; it now uses the nearest directory above the
  opened file that has one. A class opened from a directory that
  `sfdx-project.json` does not list as a package directory, such as a
  separate test tree, is checked with the classes and objects beside it.

## v1.6.48 — 2026-12-17

- **`aer package create` packages classes that use `'''` text blocks.**
  Creating a package from a class containing a text block failed with "gob:
  type not registered for interface: ast.TextBlockLiteralExpression". The
  package is now created.
- **A failed `aer package create` leaves no partial package file.** A failure
  while writing the package left a truncated file that `aer package list` and
  other commands could not read. The package is now written in full before it
  replaces the output file, so a failed run leaves no file, or leaves an
  existing package file unchanged.
- **Formulas load as fast as before v1.6.45.** From v1.6.45, starting a run
  against a schema with many formula fields, and validating formula metadata,
  took longer than in earlier releases. Formula parsing is back to its earlier
  speed.

## v1.6.47 — 2026-12-16

- **`getValues` on a custom setting works in any letter case.** A call written
  `getvalues` or `GETVALUES` on a custom setting failed with "method not found",
  while `getAll`, `getInstance` and `getOrgDefaults` worked in any case. As in
  sfapex, the method name is now case-insensitive.

## v1.6.46 — 2026-12-16

- **A flow can read `$Record.RecordType` on an object whose record types are
  in source.** When the source defined record types for an object but not its
  `RecordTypeId` field, `RecordTypeId` had no relationship to `RecordType`,
  so a flow formula reading `$Record.RecordType.DeveloperName` failed with
  "Field RecordType does not exist" on runs that did not use the cached
  schema. `RecordTypeId` is now a lookup to `RecordType` on standard and
  custom objects alike.
- **`EventBus.publish` reports an enqueued publish.** As in sfapex, the
  `SaveResult` of each published platform event is successful and holds one
  `Database.Error` with status code `OPERATION_ENQUEUED` whose message is the
  event's UUID. `EventBus.getOperationId` returns that UUID, which is the
  `EventUuid` the subscriber receives, and returns null for a result with no
  operation id, such as one deserialized from JSON.
- **A `Database.SaveResult` deserialized with errors is not successful.** A
  result deserialized from JSON with `success` true and a non-empty `errors`
  list reported `isSuccess()` true. As in sfapex, it now reports false
  and keeps its id and errors, on its own or inside a list or an object.
- **Transform elements run on scheduled paths.** A flow with a Transform on an
  `AsyncAfterCommit` path, or on the immediate path of a flow that also has a
  scheduled path, failed to convert with "unsupported element type", and
  `aer test` refused the flow. Such flows now run.
- **An `AsyncAfterCommit` path with time-based attributes is rejected.** As a
  deploy does, aer reports an error for a flow, active or draft, whose
  `AsyncAfterCommit` path sets a label, `maxBatchSize`, `offsetNumber`,
  `offsetUnit` or `timeSource`.
- **Go to implementation works on classes and interfaces in `aer lsp`.** On a
  class or interface it went to the type's own declaration. It now lists the
  classes extending or implementing the type, directly or through another
  class or interface, and for a class the class itself.
- **`aer lsp` links nested types.** In a project opened with a namespace, go
  to definition on `Outer.Inner` found nothing. In any project, a nested class
  implementing a sibling interface named without its outer class
  (`implements InsertRecords`) was not linked to the interface.

## v1.6.45 — 2026-12-15

- **An Apex action whose invocable method takes an array receives its
  requests.** An `@InvocableMethod` declaring its parameter as `Request[]`
  rather than `List<Request>` received each flow value as a `String`. As in
  Salesforce, both spellings now receive instances of the request class, and
  a `T[]` return type works as `List<T>` does.
- **A flow resolves the Apex classes it names in their scope.** The class of an
  Apex action or Apex-typed variable, and the type of a class's field, were
  matched by simple name in every namespace, so a field typed `Item` resolved
  to the first class named `Item` in the source or any package. A class the
  flow names now resolves in the flow's namespace, and a type a class declares
  resolves as the Apex compiler resolves it: inner types of the class, of the
  classes enclosing it and of its superclasses first, then top-level classes
  of the class's namespace.
- **A flow formula naming a field its object does not have is rejected.** As
  in a deploy, a flow formula naming a custom field the flow's object does not
  define, or `RecordType` on an object with no record types, fails with an
  error such as "Field RecordType does not exist. Check spelling."
- **`SObjectType.<Object>.fields.<Field>` requires a field of the object.**
  `Schema.SObjectType.Account.fields.Bogus__c` and
  `SObjectType.Account.fields.Bogus__c` fail to compile with "Variable does
  not exist: Bogus__c", as in sfapex.
- **`ConnectApi.ItempricePriceOutputRepresentation.taxIncludedAmount` is a
  `ConnectApi.ItempriceAmount`.** The property held a number. aer adds
  `ConnectApi.ItempriceAmount` and the representation's `dutyFreeAmount`;
  `ItempriceAmount`'s `unit` and `value` and `dutyFreeAmount` require API
  version 68.0. Assigning a primitive to a standard library class, or a
  standard library class to a primitive, is reported as an illegal
  assignment.
- **A Minimum Access user has full access to `ObjectRelatedUrl`.** Access to
  `ObjectRelatedUrl` followed read access on its parent types (`Account`,
  `Contact`, `Product2`, `ProductCategory`), so a user with no grants could
  not read it. As in sfapex, such a user now reads, creates, edits and
  deletes it, whether Account and Contact are Read/Write or Private.
- **A formula can name an object or relationship spelled like a formula
  function.** `Case.Status` in a report's row-level formula failed to parse
  because `CASE` is a function. A word followed by a dot is now read as an
  object or relationship name.
- **`aer check` reports more missing metadata.** It reports the fields a
  flow's start filters and record elements name, on the object each element
  works on; the Apex class an external data source's custom adapter names;
  the test classes a test suite names; and the external data source an
  external object names. A custom field of Task or Event is reported as the
  Activity field that defines it, and field references in a flow's
  description are ignored.

## v1.6.44 — 2026-12-14

- **`AuthorizationFormText` has `IsActive`, `IsReadOnly` and
  `LastActivationDateTime`, and enforces Salesforce's default text rules.**
  Updating `IsActive` failed on PostgreSQL with "unable to encode true into
  text format" when the source tree held a stub for the field. A form's
  default text must now belong to that form ("This Authorization Form Text is
  already used as the default for another form. Select a different value and
  try again.") and be active ("Select an active Authorization Form Text and
  try again."). Activating a text sets `LastActivationDateTime`, an update
  that changes it is rejected with "You can’t edit Last Activation Date
  Time.", and deleting a form's default text clears the form's
  `DefaultAuthFormTextId`.
- **`aer package create` accepts calls through a packaged interface with a
  `Map` or `Set` parameter.** A top-level interface declaring a parameter such
  as `Map<WorkItem, Id>` was reported as "Method does not exist or incorrect
  signature" for a call passing a map of the package's own class, although
  sfapex and `aer test` compile it.
- **`aer package create` accepts list and map downcasts in a namespace.** A
  cast such as `(List<SubItem>) load()`, a `Map<String, SubItem>` cast or a
  `SubItem[]` cast was reported as "Incompatible types since an instance of
  List<ns.BaseItem> is never an instance of List<SubItem>", although
  sfapex and `aer test` compile it.
- **Anonymous Apex on `aer server` can call `Formula` methods.** A block
  calling `Formula.recalculateFormulas` or `Formula.builder()` failed to
  compile with "Method does not exist or incorrect signature".
- **A package's formulas reach its own fields through another package's
  lookup when the package is loaded from source.** With a package loaded as a
  source directory with `@ns`, a validation rule or formula field such as
  `pkga__Related_Job__r.Tier__c` authored in `pkgb` read a field the object
  does not have: the rule never fired and the formula was null when
  recalculated. On `aer server`, the member paths of a package file's field
  sets were left without their namespace in the same way. They now resolve to
  the package's field, as they do in a subscriber org with both packages
  installed.
- **A subscriber's protected custom metadata records are hidden from other
  packages.** A protected record authored in the subscriber org was returned
  to code of every namespace. As in sfapex, `getAll()`, `getInstance()`
  and SOQL now return it only to the org's own code and to the package that
  defines the record's type.
- **A flow on an object that several features provide uses the enabled
  feature's object.** A flow on `ContactProfile` in a run with Health Cloud
  enabled added Education Cloud's definition of the object. aer now takes the
  object from the enabled feature.
- **Enabling Scheduler adds only `ServiceAppointment` from Health Cloud.** When
  the schema had no `ServiceAppointment`, `--feature Scheduler` added every
  Health Cloud object.
- **A flow can add an Apex action's list output to a collection.** An Add of
  an invocable action's list output to a collection variable failed to
  compile; it now adds each element of the list, as in Salesforce.

## v1.6.43 — 2026-12-13

- **`JSON.serialize` no longer writes `@AuraEnabled` getter methods.** A
  zero-argument `@AuraEnabled` `getX()` method was written as a member `x` by
  `JSON.serialize`, Apex REST responses and queued job state. A class with a
  field `sObjectType` and a method `getSObjectType()` serialized both
  `"sObjectType"` and `"SObjectType"`, and deserializing the result raised
  "Duplicate field". As in sfapex, `JSON.serialize` now writes only fields
  and properties; the getters are written only in responses to Lightning
  components.
- **JSON deserialization reads members in document order and rejects
  repeated keys.** `JSON.deserialize`, `JSON.deserializeStrict` and
  `JSONParser.readValueAs` read a class's members in an order that varied
  between runs, so a document with two bad members raised either one's
  exception and property setters ran in a varying order. Members are now read
  in the order the document writes them. A key written twice for a field took
  the last value; as in sfapex, it now raises
  `System.JSONException: Duplicate field: Outer.Inner.key`.
- **A test method can do non-setup DML after `@TestSetup` did setup DML in
  `aer server` test runs.** With `runTestsSynchronous` and
  `runTestsAsynchronous`, a test method that inserted an Account after its
  class's `@TestSetup` inserted a PermissionSet failed with
  `MIXED_DML_OPERATION`. It now passes, as it does in `aer test` and in
  sfapex, which run `@TestSetup` in its own transaction.
- **`aer test` gives the running user the organization's time zone.** Under a
  `TZ` value without a slash, such as `UTC`, `GMT` or `Japan`, the
  organization took that zone while the running user stayed in
  America/Los_Angeles, and `--timezone UTC` gave the user "UTC" beside an
  organization in "GMT". The default user now gets the same zone as the
  organization in every case.
- **Standard value sets are numbered as in Salesforce.** A `LeadStatus`,
  `CaseStatus` or `TaskStatus` value set that keeps none of the org's existing
  values is numbered after them: a `LeadStatus` set of New and Converted gets
  `SortOrder` 5 and 6. A set that keeps any existing value is numbered from 1,
  and `aer server` deploys number their rows the same way. An
  `OpportunityStage` set keeps each stage it omits as an inactive row with a
  null `SortOrder`, listed after the numbered stages in the `StageName`
  picklist. `Database.convertLead` with a converted status the `LeadStatus`
  set does not contain raises `INVALID_STATUS`; aer no longer accepts 'Closed
  - Converted' when the set leaves it out. A standard value set file that cannot be parsed now fails the
  load instead of being skipped with a verbose-only warning.
- **Flows started with `Flow.Interview` run a package's Apex actions.** A
  subscriber flow that calls a packaged invocable action (`ns__Class`) failed
  with "class not found" when started from Apex; it now runs the package's
  global `@InvocableMethod`, as record-triggered flows already did.
- **Formulas reading `MiddleName` or `Suffix` through a lookup enable the
  field.** Without a NameSettings file, a formula such as
  `Manager__r.Suffix` on Account left the field off, and querying the
  formula failed with "No such column 'Suffix' on entity 'Contact'". A
  reference through a lookup now turns the field on, as a reference on Lead,
  Contact, Account or User already did.
- **`ConnectApi.CdpQuery` declares its methods.** Calls such as
  `queryAnsiSqlV2`, `nextBatchAnsiSqlV2` and `queryANSISql` compiled and then
  failed with an error Apex could not catch. They now return an empty result
  of the declared type, like other ConnectApi stubs.
- **Packages built by `aer package mock` keep their top-level enums.** A
  mocked package left out its global top-level enums, so a class of the
  package with a property or parameter of such an enum failed to load with
  "Invalid type".

## v1.6.42 — 2026-12-12

- **`SObject.put()` with a null field raises a catchable
  `NullPointerException`.** Passing a null String or a null `SObjectField` to
  `put()`, such as the result of `fields.getMap().get()` for a name the object
  does not have, failed with an error Apex could not catch, so a
  `catch (Exception e)` around the call never ran. As in sfapex, `put()`
  now raises `System.NullPointerException` with the message "Argument cannot
  be null.", as `get()` already did.

## v1.6.41 — 2026-12-12

- **A Datetime field keeps the Buddhist era of a value assigned to it.** A
  Datetime that a th_TH user constructs carries the Buddhist era, but
  assigning it to a DateTime field of a record, in the constructor, by
  assignment or with `put()`, dropped the era, so `yearGmt()` of the field
  read 543 years less than in sfapex. Code that rebuilt the value with
  `Datetime.newInstanceGmt` got an instant 543 years early.
- **Flow collections that are not inputs start out null.** A record-triggered
  flow gave every collection variable an empty list, so an Is Null decision
  guarding an action was false and the action ran. As in Salesforce, such a
  collection is now null until the flow assigns it, and a Create Records
  element on a null collection (including one a Get Records element that
  matched nothing left null) creates nothing and continues on its normal
  connector instead of failing the save with a `NullPointerException`.
- **Flow assignments support the Remove operators.** Remove All, Remove
  Uncommon and the other Remove operators were turned into plain assignments
  or into calls lists do not have, and `Flow.Interview` ignored them. All six
  now work as in Salesforce, matching elements as `List.contains()` does and
  raising Salesforce's errors for a position past the end, of 0, negative or
  null. Add At Start also works in flows that previously treated it as a
  plain assignment.
- **A flow's Add of a record variable to a collection adds a copy.** A loop
  that set fields on one record variable and added it on each iteration
  collected the same record several times; each Add now appends a copy of the
  record as it was at that point.
- **Flows read custom metadata through `$CustomMetadata`.**
  `$CustomMetadata.Type__mdt.Record.Field__c` references in flows now read the
  record's field, resolving the type and field in the flow's namespace.
- **More standard flow actions are supported.** Flows using these actions
  failed to load and now run in record-triggered flows and `Flow.Interview`:
  - `sendConversationMessages`, which checks its inputs in the order
    Salesforce reports their errors. From Apex, `Invocable.Action` fails every
    invocation with `UNKNOWN_EXCEPTION`, as in Salesforce.
  - Slack `sendNotification`, which checks `recipientIds` before `recordId`
    and reports "Missing required input parameter", "Missing parameter",
    "Invalid parameter value" and "bad id" as Salesforce does; a
    record-triggered save fails with `REQUIRED_FIELD_MISSING`,
    `INVALID_FIELD` or `MALFORMED_ID`.
  - `createOrderSummary`, which creates the OrderSummary of an activated
    order like `ConnectApi.OrderSummaryCreation.createOrderSummary`, and also
    runs in a test without `SeeAllData`.
  - `requestApproval`, which starts the named flow approval process with the
    action's inputs. The process's `recordId` and submitter inputs are now
    read when they hold an Id, so an ApprovalSubmission started with
    `$Record.Id` has its related record.
  - `runDecisionMatrix` and `decisionTableAction`, also from
    `Invocable.Action.createCustomAction` (`runDecisionMatrix` from API 55.0).
- **Invocable methods that return primitives or records can be mapped in
  flows.** Flow Builder names the single output of such a method `output`. aer
  rejected an `outputParameters` mapping of it and `Flow.Interview` assigned
  nothing; the returned element is now assigned to the mapped variable.
- **Decision matrices and decision tables.** `decisionMatrixDefinitions`,
  `decisionTables` and `decisionTableDatasetLinks` metadata now load, and the
  CalculationMatrix, CalculationMatrixVersion, CalculationMatrixColumn,
  CalculationMatrixRow, DecisionMatrixDefinition and
  DecisionMatrixDefinitionVersion objects are available, with the save rules
  Salesforce enforces.
- **Sharing sets grant record access.** `sharingSets` metadata now loads. For
  the users of a set's profiles, with sharing and user-mode queries,
  `UserRecordAccess` and DML access checks include the records each access
  mapping grants, through an Id, a lookup or a path of lookups on the object,
  matched to the user's Account, Contact, a lookup of either, or their
  Manager. A mapping naming an object or lookup the schema lacks is an error.
- **Conversation message definitions and messaging channels load.**
  `conversationMessageDefinitions` and `messagingChannels` metadata now load,
  and a conversation message definition enables MessagingSession. Each channel
  is a MessagingChannel row a test sees without `SeeAllData`. AiAgent and
  BotDefinition are available, and `SessionHandlerId` references them, Group
  and User.
- **Only a site's guest user is rejected as a record owner.** aer rejected
  every user of type Guest with "Guest users cannot be record owners".
  Salesforce rejects only the user a site names as its guest user, so a user
  a test inserts on a site's guest profile can now own an Account or a
  WebCart.
- **Updating a business account rejects person account fields.** An update
  of a business account that set a `Person*` or `__pc` field to a new value
  was saved. It now fails with `INVALID_FIELD_FOR_INSERT_UPDATE`, reporting
  `__pc` fields as "Account: bad field names on insert/update call:" and
  standard person fields alone as "Business Account may not use Person
  Account field".
- **Authorization form consents and texts require their content.** An
  AuthorizationFormConsent naming neither an authorization form text nor an
  information authorization request form, and an AuthorizationFormText with
  no content document, full form URL, summary text or detail text, now fail
  on insert and update with `FIELD_CUSTOM_VALIDATION_EXCEPTION`, as in
  Salesforce. AuthorizationFormText gains `DetailAuthorizationFormText`.
  `InfoAuthorizationRequest.SourceRecordId` and
  `AuthFormRequestRecord.RelatedRecordId` accept every custom object and the
  additional standard objects a Health Cloud org lists, and `ConsenterId`
  accepts an Applicant.
- **Health Cloud lookup and name corrections.** `AllergyIntolerance.Name` is
  an auto number, so an insert without a Name no longer fails.
  `CarePerformer.ParentRecordId`, `ClinicalServiceRequestDetail.DetailRecordId`
  and `PatientMedicationDosage.ParentRecordId` accept every object a Health
  Cloud org lists, `ClinicalServiceRequestDetail.DetailCodeId` accepts a
  CodeSetBundle, and the coded and unit lookups of PatientMedicationDosage
  reference CodeSetBundle and UnitOfMeasure. Inserts that failed with
  `FIELD_INTEGRITY_EXCEPTION` "id value of incorrect type" now succeed.
  AssessmentEnvelope is available.
- **`Site.isValidUsername` returns false for names that are not usernames.**
  It returned true for every argument; it now returns true only for a value in
  the form of a User's Username, so the test class Salesforce generates for
  the Lightning forgot password template passes.
- **`Auth.AuthConfiguration` reports username and password login as
  enabled.** `getUsernamePasswordEnabled()` returned false for a configuration
  built from a null network Id or a site URL, so the test class Salesforce
  generates for an Experience Cloud login template failed.
- **`aer server` deploys report component counts and accept REST deploys.**
  `checkDeployStatus` now reports `numberComponentsDeployed`,
  `numberComponentErrors` and `numberComponentsTotal`, so
  `sf project deploy start --json` no longer reports 0 deployed components.
  A deployed layout is named by its Metadata API name, so `sf` no longer
  warns that it is missing from the project or counts it twice, and a
  `package.xml` listing layouts no longer produces failed "not supported"
  components. The REST `deployRequest` endpoint accepts the multipart upload
  `sf` sends with REST deploys turned on and returns the REST Metadata API's
  response. A deploy carrying only conversation message definitions,
  decision matrices, decision tables or sharing sets is no longer ignored.
  With `--username`, `/services/oauth2/userinfo` for the
  `--seed-session-token` session reports that username.
- **A workspace image built with `--no-flow-conversion` is not reused by runs
  that convert flows.** Such a run restored the image and had no converted
  flows.
- **`aer license register` checks its input before contacting the portal.**
  A registration key that does not decode, is not signed, or is expired, and
  an email with a display name, are reported without contacting the portal,
  and a key that does not decode is reported as "not an aer license key",
  "not an aer registration key" or "not an aer license or registration key".
  Ctrl-C at the key prompt now restores terminal echo.

## v1.6.40 — 2026-12-10

- **`SObject.put` rejects an instance of an Apex class.** Putting an object
  of a user-defined class into a field such as a Currency field stored the
  object, and a later read of the field handed it to code expecting a
  Decimal. As in sfapex, the call now throws `SObjectException`
  ("Illegal assignment from Amount to Decimal").
- **Constructors taking an `Iterator<SObject>` accept `iterator()` results.**
  Passing `records.iterator()` from an `Iterable<SObject>`, `List<SObject>`
  or `Set<SObject>` to a constructor that takes an `Iterator<SObject>` failed
  with "no matching constructor found". Constructor arguments that are
  fields are now matched by the field's declared type, and conditional
  expressions by the type both branches convert to, so an
  `Iterator<SObject>` field holding the iterator of a `List<Account>` also
  matches.
- **Flows can use version 3.0.1 of the Send Email action, and the action
  sends to its CC addresses.** A source directory with active flows using
  `emailSimple` version 3.0.1 failed to load with "We can't find the
  emailSimple action". The action's `ccAddresses` input was ignored by both
  record-triggered flows and `Flow.Interview`; the email now carries those
  addresses, skipping invalid ones as the recipient lists do.
- **A flow's Create Records element can upsert by record Id.** Flow Builder
  saves the "Record ID" upsert option without naming a match field, and aer
  rejected such an element, so loading the workspace failed, or with
  `--skip-errors` the flow and every class referencing it were dropped. The
  element now matches records on Id: a record without an Id is inserted, and
  a record with the Id of an existing record updates it.
- **`aer test --watch` reruns faster after an Apex edit.** A rerun parsed and
  converted every flow, regenerated External Service classes, and processed
  every class again even when only one class changed. Results whose inputs
  have not changed are now reused.
- **Deploys to `aer server`, and `aer server --watch`, apply more metadata
  edits.** Duplicate rules were read only at startup and matching rules were
  not loaded at all; both now load and change with a deploy. Territories and
  territory assignment rules deploy without their territory model and update
  the stored rows. Deploys of External Service registrations, escalation and
  auto-response rules, navigation menus and Slack apps, which were rejected
  or ignored, are applied, and `aer server` and `aer exec` load Slack apps
  and views. Redeployed record types, apps, custom permissions, permission
  sets, permission set groups, standard value sets, labels, Visualforce
  component API versions and static resource cache control take effect. The
  watcher recognizes about 30 more metadata file types and deploys a changed
  file together with its `-meta.xml` file. A Territory2 or Slack file that
  fails to parse now fails the load instead of being skipped.
- **`aer test --cluster` workers and `aer server` cluster agents use less
  memory while loading the program.** A worker held the program file, a copy
  of it, and the decoded program in memory together until it finished
  loading; it now releases each encoded part once it is decoded.

## v1.6.39 — 2026-12-09

- **A picklist value saved outside the value set keeps its first casing.** A
  value saved to an unrestricted picklist that its value set does not list was
  stored as written, so after one Account saved Industry `'Repro Value'`, a
  second Account saving `'REPRO VALUE'` read back `'REPRO VALUE'`. As in
  Salesforce, a field keeps one casing per value, compared ignoring case: the
  second Account, and its before-insert trigger, read `'Repro Value'`. A
  rolled back save does not set the casing, and the casing remains after the
  record that set it is deleted.
- **A deploy to `aer server` renames picklist values on existing records.**
  A deploy that changed the casing of a picklist value replaced the value set
  and left records holding the old casing. Records now take the casing the
  deploy lists, including each selection of a multi-select picklist, and
  their `SystemModstamp` changes while `LastModifiedDate` does not, as in
  Salesforce. A value the deploy leaves out is removed from the value set, and
  a later save of it in another case takes the casing it had before.
- **`String.toLowerCase(locale)` and `String.toUpperCase(locale)` are
  supported.** A call passing a locale failed to compile with "Method does not
  exist or incorrect signature".
- **`HttpRequest.getEndpoint()` and `HttpResponse.getStatus()` return null
  when unset.** They returned an empty string for a request whose endpoint,
  or a response whose status, was never set.

## v1.6.38 — 2026-12-09

- **`aer license register` prompts for the license key.** The command
  required the key as an argument, so it appeared in the process list and the
  shell history. Run without an argument, it now prompts for the key at a
  terminal without echoing it, or reads the first line of standard input when
  that is not a terminal. A key that fails to register prints only the error,
  not the command's usage.
- **Runs that keep test databases on disk reuse the resolved program.** When
  `aer test` kept its test databases on disk, it did not cache the resolved
  program, so every later run, and every `--cluster` worker, resolved the
  program again before running tests.
- **`aer test --cluster` workers use less memory, and their messages name
  the node.** A worker held two copies of the schema while it ran tests; it
  now holds one. A worker's messages, such as a notice that it moved its test
  databases to disk, were printed without the node's name and read as the
  coordinator's. Each line now starts with the node's name.

## v1.6.37 — 2026-12-09

- **An empty custom label translation reads the label's master value.** A
  retrieved translation file writes an untranslated label as
  `<label><!-- master text --></label>`. aer stored that as an empty
  translation, so `System.Label.Name`, `Label.Name`, `$Label` and
  `{!$Label.Name}` returned `''` to a user of that language. As in sfapex, a
  translation that is empty, holds only a comment or holds only whitespace is
  ignored, and the master value is returned. This also applies to packages
  built with an earlier aer.
- **`$Label.Name` in a flow, formula or workflow rule resolves in a
  namespace.** In source loaded into a namespace, `$Label.Name` with a bare
  label name returned `''`. It now finds the label in the executing namespace,
  as `Label.Name` in Apex does.
- **A converted lead's `ConvertedDate` is the date in GMT.** aer used the date
  in the time zone of the machine running it, so a run in a zone a day ahead
  of or behind GMT stored a different date than Salesforce does. The date no
  longer depends on that time zone, the organization's or the running user's.

## v1.6.36 — 2026-12-08

- **Field labels, help text and custom labels are translated into the
  running user's language.** aer translated only picklist values, so
  `DescribeFieldResult.getLabel()` and `getInlineHelpText()` returned the
  master text to every user. They now return the `<label>` and `<help>` of a
  field translation, from decomposed source or from an `objectTranslation`
  file, for a user whose `LanguageLocaleKey` is the translation's language. A
  subscriber's translation takes precedence over one a package ships. Custom
  labels read through `Label.Name`, `System.Label.Name`, `Label.ns.Name`, the
  `$Label` global and `{!$Label.Name}` in a Visualforce page also return the
  translation, where before only `Label.get()` did. When the running user
  changes their own `LanguageLocaleKey`, labels keep the language the user
  started with until a new `System.runAs` block, as in sfapex.
- **A method can be declared `public protected`.** aer rejected a
  declaration that combined `protected` with another access modifier with
  "Declarations can only have one scope", while sfapex compiles it. Only
  `global`, `public`, `private` and `webService` count as scopes, so
  `public webService` is still an error. A declaration with two access
  modifiers has the access of the first of `global`, `public`, `protected`
  and `private` it carries, in whatever order they are written, so a
  `private protected` member is reachable from a subclass and an inner class
  and not from an unrelated class.
- **A class named after a standard object can be constructed with its own
  constructor.** A top-level class such as `Invoice` hides the object of
  that name, but `new Invoice('INV-1001', 249.99)` failed to compile with
  "Type requires name=value pair construction: Invoice". aer now uses the
  class's constructor; `Schema.Invoice` still names the object and still
  requires name=value pairs.
- **A String with the shape of an Id is `instanceof Id`.** aer returned true
  only when the value's key prefix belonged to a known object, so a value
  such as `'000000000000000001'` was not an Id. As in sfapex, a key prefix that
  names no object, or an 18-character value whose last three characters are not
  its checksum, is now an Id.
- **Fields assigned on `Database.LeadConvert` are read by its getters and by
  `Database.convertLead`.** A value assigned directly to a field
  (`lc.convertedStatus = 'Closed - Converted'`) was stored apart from the one
  the setter writes, so the getter returned null and `convertLead` failed
  with "convertedStatus is required". Fields and accessors now read and write
  the same value.
- **An `InstallContext` kept after `Test.testInstall` returns still works.**
  A handler that stored the context in a static, or passed it to a batch it
  started, failed with "method not found: InstallContext.installerID" when it
  called the context later, for example in the batch's `finish()` at
  `Test.stopTest`. The context's methods now remain callable, and
  `organizationId()` returns the same Id as `UserInfo.getOrganizationId()`.
- **`Contact.Gender` exists only in orgs with Life Sciences Cloud or Health
  Cloud.** Every org had the standard `Gender` picklist on Contact, so code
  that looks for a `gender` key in Contact's field map and otherwise uses a
  custom `Gender__c` field found the standard field. `GenderIdentity` and
  `Pronouns` on Contact and Lead are now hidden from describe, SOQL and the
  compiler in classes saved before API 57.0, as in sfapex.
- **An edited DataWeave script runs its new version.** A script redeployed to
  `aer server`, or edited while `aer test --watch` runs, kept running the
  first version loaded.
- **`LxScheduler` mocks and `Auth` session state no longer carry from one
  test to the next.** `LxScheduler.SchedulerResources` mocks, `Auth` access
  tokens, trust grants and the session level set in one test were seen by
  later tests and by tests running in parallel. Each test now starts without
  them. A change to an `Auth.AuthConfiguration` returned by one call no
  longer appears in the instance a later call returns.
- **Live callouts work in the browser build.** Every live callout from the
  js/wasm build failed with "dial tcp: lookup <host>", including callouts to
  an endpoint a Remote Site Setting allows. Callouts are now sent through the
  browser's Fetch API, and the browser follows redirects itself.

## v1.6.35 — 2026-12-07

- **No changes to aer's behavior.** This release corrects how aer's SQLite
  library passes memory addresses between Go and SQLite. Release builds were
  not affected.

## v1.6.34 — 2026-12-07

- **User-mode DML applies record sharing in `without sharing` classes.**
  sfapex applies record sharing to user-mode DML as it does to a
  user-mode query, whatever the class's sharing declaration. In a `without
  sharing` class, aer let user-mode DML update, delete, undelete, reassign,
  lock or add a file version to any record. It now checks the running user's
  access to the record. A trigger the DML fires keeps its own sharing
  context. DML that names no access mode in an API 67.0 class is user mode,
  and the same checks apply to it.
- **Adding a version to a file checks the user's access to the file.**
  Inserting a `ContentVersion` with the `ContentDocumentId` of an existing
  file added a version for any user who could see the file. As in
  sfapex, under enforced sharing only the owner, a user with a
  Collaborator or Inferred `ContentDocumentLink` naming them, or a user with
  an Inferred link to a record they can edit can add a version. A viewer gets
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY` with the "level of access"
  message, and a user who cannot see the file gets "insufficient access
  rights on cross-reference id".
- **A `ContentDocumentLink` to a record cannot have `ShareType` C.** An
  insert fails with "Invalid sharing type C", and an update to C fails with
  "The sharing type cannot be updated because updates are not currently
  supported for the linked Entity type.", both on `ShareType`. Updates
  between V and I are still saved.
- **The user who deleted a record can undelete it.** A deleted record's
  `LastModifiedById` and `LastModifiedDate` are now set to the user who
  deleted it and the time of the delete, and that user may undelete the
  record whatever their access to it, as in sfapex.
- **`aer test` uses less memory.**
- **aer uses less memory in the browser.** Safari on iPhone closes a page
  that uses more than about 1.5 GB, and a page that loaded the js/wasm build
  was closed while aer started. The build is now about 200 MB in place of
  363 MB, so the browser holds less compiled code, and each anonymous Apex
  run no longer adds about 40 MB.
- **A browser page that runs both tests and anonymous Apex starts faster.**
  On a first visit, the page prepared one database for anonymous Apex and a
  larger one for test runs. Both now use one database.
- **The js/wasm build can deliver its output as typed events.** A test run,
  anonymous Apex, check or debug request that includes `"events": 1` (and,
  optionally, a `requestId`) receives each piece of output through
  `aerEmitEvent` as a JSON object with a type, a severity, the request id
  and, where they apply, a code, the test, the source location, structured
  data and the text. The types are grouped into `apex`, `test`, `progress`,
  `project`, `runtime` and `license` (for example `test.result`,
  `apex.debug`, `runtime.notice`), so a page can show `System.debug` output
  without matching text to leave out progress lines and notices. Responses
  carry `errorInfo` with the codes `tests-failed`, `license-limit`, `busy`,
  `invalid-request` and `failed`, and a second request with events sent while
  one runs is answered with `busy`. `aerCapabilities` reports the event
  version. A request without `events` produces the same output as before.

## v1.6.33 — 2026-12-06

- **A flow's run-after-commit scheduled path does not run in tests.** In
  Salesforce, a record-triggered flow's path that runs asynchronously after
  the transaction commits never runs in an Apex test. This holds with or
  without `Test.startTest()` and `Test.stopTest()`, and after `@TestSetup`.
  aer ran the path at `Test.stopTest()` and after `@TestSetup`, so a test
  that asserted the path had not run failed. Also, an update flow's
  asynchronous path whose entry conditions use `IsChanged` never ran at all.
  It now runs after commit in `aer exec` and `aer server`.
- **`aer exec` saves the work of queued async jobs.** Jobs that an anonymous
  block queued ran after the block committed, outside any transaction. A
  job's updates and its `Completed` status were lost, and the SQLite file
  stayed locked. Each job now runs in its own transaction. A job that fails
  is rolled back, and its failure is recorded. When `aer exec --db` cannot
  open the SQLite file, it now fails. Before, it printed a warning and ran
  against an empty in-memory org, and the block's writes were discarded.
- **Flow formulas that other formulas reference more than once keep their
  type.** `DATETIMEVALUE` of such a Date formula returned the Date unchanged.
  Adding 0.5 to the Date formula, or subtracting a Number formula from a
  Date, failed to compile with "Date expressions must use Integer or Long".
  `TEXT` of such a Number formula kept the trailing zeros of its scale.
- **`EventBus.publish` reports `REQUIRED_FIELD_MISSING` for a blank required
  field.** A platform event with a blank required field returned an error
  with the status `FIELD_CUSTOM_VALIDATION_EXCEPTION`, the message "required
  field X is missing" and an empty `getFields()`. It now returns
  `REQUIRED_FIELD_MISSING` with "You must enter a value: Field__c" and lists
  the field in `getFields()`, as sfapex does. When several required
  fields are blank, the one error names only the first in describe order.
- **Field service records get their `ParentRecordType` and work order.** A
  `ServiceAppointment`, `WorkPlan`, `WorkStep` or `ProductRequired` had a null
  `ParentRecordType`, so a query filtering on `ParentRecordType =
  'WorkOrder'` found nothing. The field is now set to the object of
  `ParentRecordId` on insert, upsert, and records a work type creates.
- **`ServiceAppointment` fills in `EarliestStartTime` and `DueDate`.** An
  appointment inserted without them failed with `REQUIRED_FIELD_MISSING`.
  As in sfapex, a missing `EarliestStartTime` is now the insert time, and
  a missing `DueDate` is the insert time plus seven days. A date that the
  insert sets is kept, and before insert triggers still see null dates.
- **Data capture flows and `DynamicDataCapture` are checked as in
  Salesforce.** Every `DynamicDataCapture` insert fails with "Select a valid
  Action Definition.". Deploying a flow of type Data Capture Flow reports
  Salesforce's errors for an `InputField` screen component, for a missing
  Text input variable named `parentRecordId`, `recordId` or
  `parentObjectType`, and for a run-time API version.
- **Quote line items get their price book entry's selling model.** With
  Revenue Cloud, sfapex sets `QuoteLineItem.ProductSellingModelId` on
  insert from the line's price book entry, before the before insert triggers
  run. aer left it null, so `ProductSellingModel.SellingModelType` and
  `PricingTermUnit` read as null. An `OrderItem`'s field stays null, as in
  sfapex.
- **`IndustriesPricing` and `RevenueManagement` settings are read.** With
  `enableSalesforcePricing` true in `IndustriesPricing.settings`, a price
  book entry naming a `ProductSellingModelId` fails with
  `FIELD_INTEGRITY_EXCEPTION` unless a `ProductSellingModelOption` links its
  product to that selling model. The setting is off by default, as in a new
  org. Revenue Cloud is turned on when `enableCoreCPQ` is true in
  `RevenueManagement.settings`, or when code references a field Revenue
  Cloud adds to another object, such as `QuoteLineItem.ProductSellingModelId`
  or `Quote.CalculationStatus`.
- **`Product2.BasedOnId` is a lookup to `ProductClassification`.**
  `getReferenceTo()` returned `Product2`. Inserting a `Product2` whose
  `BasedOnId` is a `ProductClassification` Id failed with
  `FIELD_INTEGRITY_EXCEPTION` "id value of incorrect type". The field exists
  only with `--feature RevenueCloud`, which defines `ProductClassification`.
- **`RevSalesTrxn.PlaceSalesTransactionExecutor.execute` reports why it
  failed.** It returned `isSuccess=false` with an empty `errorResponse`
  whatever the request held. aer runs no pricing procedures, so it now
  behaves as an org without a default pricing procedure.
- **Quote and order line items require a `Quantity`.** A `QuoteLineItem`
  insert without a `Quantity` fails with `FIELD_INTEGRITY_EXCEPTION`
  "Quantity must be a whole number.", and one with a zero `Quantity` fails
  with "Quantity must be nonzero". A `QuoteLineItem` with neither
  `PricebookEntryId` nor `Product2Id` fails with `REQUIRED_FIELD_MISSING`. An
  `OrderItem` insert without a `Quantity` fails with `REQUIRED_FIELD_MISSING`,
  and a zero `Quantity` is accepted.
- **`Context.IndustriesContext` methods are implemented.** `queryTags`,
  `addRecordsToContext`, `updateContextAttributes` and the other methods
  failed with "Method recognized but not yet implemented". aer has no Context
  Service contexts, so each method now behaves as sfapex does for an
  unknown context. It checks its input in sfapex's order and raises the
  same exception, such as `NoDataFoundException` naming the id or
  `InvalidParameterValueException`, or ends the transaction where sfapex
  does. `getContext` returns the read-only Map Salesforce returns, with
  `isSuccess=false`. Changing that Map raises `FinalException` "Collection is
  read-only", and serializing it to JSON returns null.
- **Immediate and asynchronous DML on `AssetStatePeriodAttribute`.**
  `Database.insertImmediate` failed with "DML operation INSERT not allowed on
  AssetStatePeriodAttribute" in user mode, and `Database.deleteImmediate`
  with "DML operation DELETE not allowed" in every mode. They now behave as
  in sfapex.
- **`AssetStatePeriod` and `AssetStatePeriodAttribute` are read-only in user
  mode.** Every user, administrators included, can only read them, unless
  the user holds Access Lifecycle-Managed Assets (`CalmSobjectAccessUser`).
  User mode DML by a user with Modify All Data was allowed. A
  `FieldPermissions` row naming `AssetStatePeriodAttribute` or a field of
  `AssetStatePeriod` is rejected, as in sfapex.

## v1.6.32 — 2026-12-05

- **`aer server` serves more of the SOAP, REST and Tooling APIs.** The SOAP
  Apex API answers `compileClasses`, `compileTriggers` and `compileAndTest`,
  which returned `UNKNOWN_OPERATION`. The REST API adds `/composite`,
  `/composite/graph`, `/composite/batch`, `/composite/tree`, the sObject
  Collections resources, `/limits` and `/limits/recordCount`, and record reads
  return `ETag` and `Last-Modified` and honor `If-Match`, `If-None-Match` and
  `If-Unmodified-Since`. The Tooling API adds `/tooling/composite`, its batch
  and tree resources, `MetadataContainer`, `ApexTriggerMember` and
  `ContainerAsyncRequest` records, and saving triggers through
  `sobjects/ApexTrigger`. Class and trigger reads report a `SymbolTable`.
- **Compile errors report the line and column the sfapex compiler gives.** An
  error points at the name of a declaration, method or field, or at the start
  of the offending code, as in an org.
- **More code that sfapex rejects fails to compile.** These compiled and now
  report sfapex's message:
  - a constructor that calls no `super(...)` or `this(...)`, or a class with
    no constructor, when the superclass has no constructor without
    parameters: "No default constructor available in super type: Parent"
  - `new`, `super(...)` or the implicit `super()` reaching a constructor that
    is not visible: "Method is not visible: void Parent.<init>(Integer)". A
    private constructor, or one with no access modifier, is visible only in
    its top-level class, and a protected one also in subclasses.
  - a call to a protected method from a class that does not extend the
    method's class, and a call to a method with no access modifier from
    another top-level class. Source loaded with `@ns` or
    `--default-namespace` could also call another class's private methods
    and constructors.
  - a cast or `instanceof` between two unrelated standard library classes,
    such as `System.Url` and `System.Pattern`
  - `@Override` on a method of a class whose superclass does not exist, which
    is reported beside "Invalid type"
  - `new X()`, `FROM X` and `Schema.SObjectType.X` for a standard object the
    org does not have: "Invalid type: Schema.X", "Didn't understand
    relationship" for a subquery, and "Variable does not exist"
  - constructor arguments of exception classes, collection copies,
    `valueOf(null)`, `Object` operands of arithmetic and boolean operators,
    missing static members of System classes, `@future` and `webService`
    method rules, interface and enum visibility, nesting depth, SOQL bind
    types and DML on values that are not SObjects
- **More code that compiles in sfapex is accepted.**
  - `??` accepts operands when either can be assigned to the other and when
    both are `String` or `Id`. `DMLMock` and `TestingUtils` in
    apex-dml-mocking failed with "Incompatible types in null coalescing
    operator: Id, String".
  - `record ?? [SELECT ... LIMIT 1]` with a query of the record's object
    compiles and assigns the queried row. It failed with "Incompatible types
    in null coalescing operator: Organization, List<Organization>".
  - A `testMethod` method in a class without `@IsTest` compiles in a class
    saved before API 28.0. From 28.0 the error is reported once, not twice.
  - `Schema.SObjectType.class` no longer reports "Variable does not exist".
- **`ZipReader` entries return their content, and `ZipWriter` keeps each
  entry's settings.** `getContent()` of an entry from `getEntries()`,
  `getEntriesMap()` or `getEntry()` returned null, and now returns the
  uncompressed bytes; an entry that cannot be read raises
  `Compression.ZipException`, and a CRC-32 mismatch is not an error.
  `ZipWriter.getArchive()` deflated every entry and dropped its comment and
  modification time. It now writes each entry's method, comment and last
  modification time, and `setLastModifiedTime` and the five-argument
  `addEntry` raise "modTime may not be null" for a null time. As in sfapex,
  the list `getEntryNames()` returns is not equal to a `List<String>` of the
  same names, and its `contains()` and `indexOf()` do not find them.
- **`SObject.get` with a field token returns the Integer that `put` stored.**
  `put()` of an Integer into a Number, Currency or Percent field made
  `get(Account.AnnualRevenue)` return a Decimal, so comparing it in a
  `List<Object>` failed with "Expected: (10), Actual: (10)". A field name or
  a field read still returns a Decimal. A Decimal assigned to a field with no
  decimal places keeps its scale (`10.0` reads back as `10.0`), and records
  holding `10.0` and `10.00`, or an Integer and a Decimal put into the same
  field, are not equal.
- **`JSON.deserialize` rejects an object or array read into a primitive.** A
  JSON object or array read into a `String` member became text such as
  `"map[text:hello]"`; it now raises `System.JSONException`: "Illegal value
  for primitive", for every primitive type. Into an SObject text field it
  raises "Cannot deserialize instance of string from START_OBJECT value ..."
  or "... from START_ARRAY value ...", where an object was stored as a map and
  an array ignored.
- **Collection copies check the runtime type of the source list.** Copying a
  `List<SObject>` returned by `Security.stripInaccessible` with
  `new List<Account>(...)` produced a list whose only element was the source
  list. The List copy constructor and `Set.addAll()` now copy records of the
  target object and raise "Collection store exception adding all
  List<Account> to List<Opportunity>" for records of another object, and the
  Set copy constructor and `Set.add()` raise "Collection store exception
  adding Account to Set<Opportunity>", where one raised an error Apex could
  not catch.
- **The heap limit exception is raised at 50 MiB.** "Apex heap size too large"
  was raised only past eight times the synchronous heap limit. As in sfapex,
  it is now raised once `Limits.getHeapSize()` passes 50 MiB, in synchronous
  and asynchronous code. Improve heap accounting for collections, and in
  test methods, triggers and async jobs.
- **`Test.getEventBus().fail()` fails events a failure callback publishes on
  the next call.** An event republished from `onFailure` was dropped, so the
  callback ran once however many times `fail()` was called. It now stays
  pending for the next `deliver()` or `fail()`.
- **Email activities respect record access, and Enhanced Email can be
  turned off.** With `setSaveAsActivity(true)`, `Messaging.sendEmail` saved a
  Task on a `whatId` the sender could not read. With Enhanced Email on,
  sharing-enforcing code now gets `INSUFFICIENT_ACCESS_OR_READONLY` and no
  Task, and a flow's Send Email action with `logEmailOnSend` faults.
  `enableEnhancedEmail` in `settings/EmailAdministration.settings` is read
  (on by default); with it off, `EmailMessage.RelatedToId` and `Source` are
  removed, and `EmailMessage` and `EmailMessageRelation` exist only when
  `enableEmailToCase` in `Case.settings` is on.
- **Owners must be visible under a Private User sharing model.** An insert or
  owner change naming a user the running user cannot read fails with
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`.
- **A flow's Send Email action checks its sender and recipients.** A
  `senderType` of `OrgWideEmailAddress` naming an address the org does not
  have faults with "Org-Wide Email provided is not valid. Please fix and try
  again.", where the email was sent. A `senderType` other than
  `CurrentUser`, `DefaultWorkflowUser` or `OrgWideEmailAddress` faults with
  "Invalid sender type". The address lookup no longer counts as a SOQL query.
  `emailAddresses` is split at commas when the flow runs, invalid addresses
  are skipped, and the action faults only when no recipient is left.
- **Flows are checked at deploy as Salesforce checks them.** aer refuses a
  Send Email action with no recipient in an active flow, an action version
  the org does not know, an Auto-Layout element that no path from Start
  reaches, and a matching Create Records element with invalid operations or
  no filter, and reports one error per flow in the org's order. Draft flows
  get the Decision label, Wait label, End and What/Who checks too. A fault
  connector to an End element is accepted, as in an org.
- **Custom Error elements connected to another element run it.** The flow
  continued no further than a Custom Error, and an element reached only
  through one was rejected as unreachable. The flow now runs the connected
  element, so of two Custom Errors in turn the save reports the second's
  message.
- **`aer server` converts flows that call Apex actions or use automatic
  screen component outputs.** A flow calling an Apex action was skipped with
  "could not find @InvocableMethod", and a flow reading an attribute of a
  screen component such as `flowruntime:address` (`{!property_address.city}`)
  failed with "Variable does not exist: city".
- **`Test.calculatePermissionSetGroup` copies every setup entity access.** A
  group's summary permission set got only its permission sets' custom
  permissions. It now gets their Apex class, Visualforce page and other
  `SetupEntityAccess` rows, and loses the rows no permission set grants any
  more.
- **`ApexTypeImplementor` records the namespace of system interfaces.**
  `InterfaceNamespacePrefix` was null for a class implementing `Schedulable`
  or `Queueable`, and an interface such as `Auth.RegistrationHandler` had no
  namespace. It is now `System`, `Auth` and so on, also for an interface
  inherited from an abstract parent.
- **`MetadataComponentDependency` lists type and object references.** A
  class's rows include every class, interface and enum it names and every
  object it names as a type, through an `SObjectType` token, or by reading a
  custom setting or custom metadata type. Custom objects and fields are named
  by their developer names, with the namespace in
  `MetadataComponentNamespace` and `RefMetadataComponentNamespace`. Queries
  apply `=`, `!=`, `IN`, `NOT IN`, `AND`, `OR`, `NOT` and `LIMIT`, where `!=`
  returned every row and `OR` acted as `AND`, and return Salesforce's errors
  for unsupported filters.
- **`aer package mock` works on Windows and with more nested types.** A
  package mocked on Windows added no methods for system interfaces such as
  `System.Callable`, and failed to load with "Class X must implement the
  method". A mocked class implementing or extending `Outer.Inner` whose
  `Outer` body is hidden or lacks `Inner` gets a stub. A package file written
  by an earlier mock with a long outer class name failed to start with
  `STRING_TOO_LONG` on `NamespacePrefix`, and now loads.

## v1.6.31 — 2026-12-03

- **More code that sfapex rejects fails to compile.** These compiled and now
  report sfapex's message:
  - `-`, `*` and `/` on Strings, and arithmetic on Id, Boolean, Object, Blob,
    List and SObject values: "Arithmetic expressions must use numeric
    arguments". `Id + 1` is an error, and `Id + String` still concatenates.
  - `return new List<Account>();` from a method declared to return `Account`:
    "Illegal conversion from List<Account> to Account". A SOQL query still
    returns its single row.
  - an increment of an increment, such as `++++i`, in a `for` loop's update
    clause: "Expression cannot be assigned"
  - a `final` `for` loop variable: "Unexpected token 'final'."
  - `System.CustomizationType`, `System.OrgMetricPublishTypeEnum`,
    `System.OrgMetricServiceEnum` and `System.OrgMetricTypeEnum`: "Type is not
    visible"
- **A `for` loop's update clause can be any expression.** An update such as
  `i + 1`, a field read, a cast or a conditional failed at run time with
  "unsupported statement". It now runs with its value discarded, as in sfapex.
- **Writing to a `final` variable that holds a value raises
  `System.FinalException`.** A `++` on a final local, parameter or field
  changed the variable. As in sfapex, writing to a final local, parameter,
  catch variable or field whose value is not null now raises "Final variable
  has already been initialized". A final variable that holds null can still be
  assigned.
- **An interface nested in one class no longer matches a same-named interface
  nested in another.** A class implementing `BeforeInsert.Populator` was an
  instance of `BeforeUpdate.Populator`, and a cast to it succeeded. The
  `instanceof` is now false and the cast raises `System.TypeException`.
- **`List.sort` raises `ListException` when a comparison returns null.** A null
  from `compareTo` raises "One or more of the items in this list is not
  Comparable.", and a null from a `Comparator`'s `compare` raises "One or more
  of the items in this list cannot be compared." The list was sorted anyway.
- **Standard enum constants are spelled, listed and ordered as in an org.**
  `name()`, `String.valueOf()` and `values()` of ConnectApi and other standard
  enums returned uppercase constants (`ADDRESS` where an org returns
  `Address`), and `values()` listed many enums in a different order, with
  constants missing or extra. `ordinal()` of `System.AccessType` and
  `System.TriggerOperation` disagreed with `values()`. ConnectApi types are
  also named `ConnectApi`, not `ConnectAPI`, in `Type.getName()` and in error
  messages.
- **JSON rejects the ConnectApi types sfapex does not serialize.**
  `JSON.serialize`, `serializePretty` and `JSONGenerator` raise "Only output
  types from ConnectApi support serialization" for a ConnectApi enum constant
  or input object, and `JSON.deserialize`, `deserializeStrict` and
  `JSONParser.readValueAs` raise "Only top-level input types from ConnectApi
  support deserialization" for any target other than a top-level input type.
- **`Context.IndustriesContext` is available.** It compiles and constructs as
  in an org with Revenue Cloud, also in a namespace that declares a class named
  `Context`.
- **`VisualEditor.DesignTimePageContext` has its `entityName` and `pageType`
  fields.** A dynamic picklist that read either field failed.
- **More governor limits are counted and enforced.**
  `Limits.getAggregateQueries()` counts each parent-child subquery and raises
  "Too many SOQL aggregate queries" past 300 (600 in asynchronous Apex).
  `Limits.getQueryLocatorRows()` counts the rows of `Database.getQueryLocator`
  and raises "Too many query locator rows" past 10,000, with 50 million
  allowed in a batch job's `start()`. Inline SOSL counts toward
  `getSoslQueries()`. `Messaging.PushNotification.send` counts toward
  `getMobilePushApexCalls()`, raises "Too many Mobile Apex push calls" at the
  11th call, and raises `System.NoAccessException` "Invalid connected
  application" as sfapex does. The aggregate, query locator and push counters
  always returned 0 before.
- **`System.enqueueJob` rejects a delay above ten minutes.** A delay of more
  than 10 minutes, given as an Integer or through
  `AsyncOptions.MinimumQueueableDelayInMinutes`, raises
  `System.InvalidParameterValueException`: "Delay must be less than or equal
  to 10 minutes".
- **`QueueableDuplicateSignature.Builder` rejects null and over-length
  components.** `addId`, `addInteger` and `addString` raise
  `System.InvalidParameterValueException` for null and
  `System.DuplicateMessageException` when the signature would exceed 32 bytes.
- **`without sharing` code can abort jobs without Modify All Data.**
  `System.abortJob` required the permission in any code. It is now required
  only when the calling code enforces sharing.
- **The default `BusinessHours` record is open 24 hours a day.** Without a
  `BusinessHoursSettings` file, the Default record was open weekdays 09:00 to
  17:00 in America/Chicago, so `BusinessHours` methods gave results that
  depended on when the tests ran. It is now open 24 hours on all seven days in
  America/Los_Angeles, as in a new org. `BusinessHours.nextStartDate` also
  drops seconds and milliseconds from its result.
- **`Security.stripInaccessible` removes fields the describe reports as not
  writeable.** `CREATABLE` removes fields that are not createable, and
  `UPDATABLE` and `UPSERTABLE` remove fields that are not updateable, such as
  `Event.IsRecurrence`.
- **Revenue Cloud: Asset lifecycle fields are writeable, and standard child
  relationships resolve.** With `--feature RevenueCloud`,
  `Asset.CurrentQuantity`, `HasLifecycleManagement`, `LifecycleStartDate`,
  `LifecycleEndDate` and `TotalLifecycleAmount` can be set in a constructor and
  inserted. Subqueries such as `QuoteLineItem.QuoteLineItemAttributes` and
  `Product2.ProductCategoryProducts` compile, and so do child relationships
  that need no feature, such as `Account.AccountContactRoles` and
  `Product2.Attachments`. `Case.IsClosedOnCreate` is rejected as a constructor
  argument, as in sfapex.
- **`NoteAndAttachment`, `AttachedContentDocument` and `CombinedAttachment`
  subqueries return rows.** They returned none; they now list a record's
  notes, attachments and linked files.
- **`Database.insertImmediate` and the other immediate and async DML methods
  accept the standard objects Salesforce accepts.** A class passing a
  `List<AssetStatePeriodAttribute>` to `insertImmediate` was rejected with
  "Argument must be of virtual sObject type."
- **Share objects have the fields an org describes.** A share no longer has
  `CreatedDate`, `CreatedById`, `SystemModstamp`, `Name` or `OwnerId` fields,
  and in an org with divisions every share except `IndividualShare` has a
  read-only `Division` field.
- **Record collections with the `ConversationInsights` feature.** The feature
  adds `VideoCall`, `SharingRecordCollection`, its items and members, and its
  share object, and maintains the collection's group, sharing, record count
  and 100-item limit as an org does. A reference to any of the objects turns
  the feature on. Without it, `VideoCall` is no longer defined.
- **`PermissionSetTabSetting` and `MutingPermissionSet` are setup objects for
  mixed DML.** Inserting either after a `PermissionSet` failed with
  `MIXED_DML_OPERATION`, and DML on them beside `Account` DML passed. Both now
  behave as in sfapex.
- **`ObjectPermissions` accepts `UserExternalCredential`.** An insert naming
  it, or permission set metadata granting it, failed with
  `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST`.
- **`CartExtension.CartTestUtil` works without state and country picklists.**
  `getCart` failed with an unknown column in such an org.
- **More flow formula functions convert.** `ABS`, `CEILING`, `FLOOR`,
  `MCEILING`, `MFLOOR`, `MAX`, `MIN`, `SQRT`, `EXP`, `LN`, `LOG`, `TRUNC` and
  `^` were reported as unsupported; they now give the values an org gives,
  including its blank results. Subtracting `MOD`, `VALUE`, `ROUND` or a
  numeric `IF` from a date, and `ROUND` of an Integer, failed to compile.
  `DATETIMEVALUE` of a Date returned the Date, so adding a fraction of a day
  kept whole days; it now returns midnight GMT of the date.
- **Flows read typed SObject outputs of Apex actions.** An action output typed
  by the action's data type mappings, such as `Get_Account.record.Name` or a
  loop over a `List<SObject>` output, failed the generated flow class's type
  check with "Variable does not exist", and no tests ran.
- **Tooling API: `ManageableState`, saved API versions and `classId` test
  runs.** Tooling queries on `ApexClass` and `ApexTrigger` return
  `ManageableState`, the saved API version, `IsValid` and `BodyCrc`, and apply
  every `WHERE`, `ORDER BY` and `LIMIT`, including to the classes of `.pkg`
  files. A query with `columns=true`, which `sf data query --use-tooling-api`
  sends, returns column metadata. `runTestsSynchronous` and
  `runTestsAsynchronous` accept a test class named by `classId`,
  `RunLocalTests` leaves out installed packages' tests, and both return the
  result fields and errors Salesforce returns. A class saved through the API
  into a namespaced org got a second `ApexClass` row, and a check-only or
  failed deploy changed the loaded class; neither happens now.
- **Saving a class through the Tooling API or under `aer test --watch` no
  longer breaks unchanged classes.** With an empty cache, a method of a class
  the change did not touch could fail with "add() called on non-list object".
- **`aer package mock` fixes**
  - An interface the mock inferred inside an outer class was created as
  a top-level type, and loading failed with `STRING_TOO_LONG` when the outer
  class's name was longer than 15 characters.
  - Interface method stubs no longer collide with a parent class's methods, now
  cover overloads, give a batch class a matching `start()`, and include
  interfaces of other installed packages.
  - A flow's custom trigger object was stored as its `01I` Id, and the flow
  failed with "Invalid type".
- **Calls through a package's nested interface that extends a same-named
  interface succeed.** A call failed with "not accessible" when the method
  came from an extended interface of the same simple name nested in another
  class.
- **Visualforce: `and`, `or` and `not` as variable names, and markup that
  matches Salesforce.** `{!or.Name}` under `<apex:repeat var="or">` failed to
  parse. `apex:pageBlockSection` renders its cells, labels and collapse image,
  panels and links no longer add their ids to the client ids of the components
  inside them, and whitespace before a component tag is dropped, as in an org.
  Scripts that looked up the longer client ids must use the shorter ones.

## v1.6.30 — 2026-12-01

- **Queries and triggers on the Location and Address objects compile.** A
  bare `Location` or `Address` names the compound value type, so reading a
  field off a single-row query such as
  `[SELECT Description FROM Location WHERE Id = :id].Description`, or off
  `Trigger.new[0]` in a trigger on either object, failed with "Variable does
  not exist". These now read the object's fields, as in sfapex. A flow on
  either object, or one that gets either object's records, also failed to
  load with the same error, and now runs.
- **An Address can be inserted without a Name.** `Address.Name` was a
  required text field that code could not set, so every Address insert
  failed. It is now an auto-number (`A00000001`, `A00000002`, ...), and
  setting it raises "Field Name is not editable", as in sfapex.
- **An auto-number value carried by a record is discarded on insert.** A
  record built with `JSON.deserialize` or `clone(..., preserveAutonumber)`
  kept its auto-number value when inserted. As in sfapex, the before
  insert triggers now see null, the after insert triggers and the stored
  record get the next number, and the caller's record keeps the value it
  carried.
- **Changing a record's currency converts its amounts.** In a multi-currency
  org, an update that changes `CurrencyIsoCode` left the record's currency
  fields unchanged. As in sfapex, each currency field the update does not
  set is now converted to the new currency at the org's rates and rounded to
  the currency's decimal places (USD 100 becomes EUR 90.00 at a rate of 0.9),
  and the before update triggers see the converted amounts.
- **A service appointment takes its parent's account, contact, subject and
  address.** With Field Service, an appointment under a work order or work
  order line item now gets the parent's `Subject`, `Description` and
  `WorkTypeId`, the work order's `AccountId` and `ContactId`, and the
  parent's address when it has none of its own. An appointment under an
  account gets that account, and one under an asset, case or opportunity
  gets the parent's account. The values are set after the appointment's
  before insert triggers and validation rules run, as in sfapex. A work
  order inserted with a country given by name, such as `Country = 'Canada'`,
  in an org with a default country no longer fails with "Mismatched
  integration value and ISO code".
- **Exceptions and nested `HttpRequest`s print as in sfapex.** An
  exception constructed from a cause alone had a null message; its message is
  now "Script-thrown exception". A standard exception outside the `System`
  namespace, such as `Canvas.CanvasRenderException`, prints under its simple
  class name. An `HttpRequest` held in a field or collection of an object
  printed as `System.HttpRequest:[endpoint=...]`, and as "(already output)"
  the second time; it now prints as the request each time.
- **`getDmlId()` of a failed upsert row is null for a record the upsert
  would have created.** It returned an empty string; it now returns null, as
  for an insert.
- **`@AuraEnabled` methods read SObject parameters by Salesforce's rules.** A
  generic `SObject` parameter sent from a component without an `attributes`
  key failed. The type is now read from a `sobjectType` key, or else from the
  record's Id. A record with neither, or one that carries an `attributes`
  key, fails the action with "Unable to read SObject", and the component
  receives that message alone, as in Salesforce.
- **Callouts from source loaded into a namespace are authorized by its remote
  sites.** Source loaded with `--default-namespace` or `path@ns` lost its
  remote site settings and external credentials, so every callout it made
  was refused as unauthorized.
- **Flows saved at API 68.0, which end each path with an End element, run.**
  aer failed to load such flows. A fault connector to an End element handles
  the fault. The deploy errors Salesforce gives for End elements in a
  free-form flow and for a fault connector that goes directly to an End
  element are reported.
- **A flow aer cannot translate fails the run.** An element aer could not
  translate was dropped, and the flow ran without it. `aer test` now fails on
  such a flow unless `--skip-errors` is given, and an `aer server` deploy of
  it fails. A flow that Salesforce would reject at deploy is also no longer
  available to `Flow.Interview` under `--skip-errors`, `--reference` or in
  `aer server`.
- **Create Records elements that check for matching records or upsert run.**
  An element that checks for matching records creates the record when none
  matches, and skips it or updates the match (the most recently modified one
  when several match) as configured. An element that upserts saves its
  records on their external ID field or Id, all-or-none only when
  `doesUpsertAllOrNone` is true. `$Flow.FaultMessage` and the flow's
  exception report each failed and rolled-back record in the form Salesforce
  uses for the flow's API version, and an unhandled failure in a
  record-triggered flow fails the triggering save with the first error's
  status code.
- **A flow that saves a value too long for its field fails with
  `STRING_TOO_LONG`.** aer skipped the length check for DML that a flow ran.
- **Before-save flows that assign a read-only field follow the flow's API
  version.** A flow that assigned a read-only field such as
  `WorkOrder.DurationInMinutes` failed with an uncatchable "Field is not
  writeable". As in Salesforce, a flow saved at API 65.0 or earlier now
  stores the value it assigns, and one saved at 66.0 or later fails the save
  with `INVALID_FIELD_FOR_INSERT_UPDATE`, "Invalid target field for field
  update.", which `catch (DmlException e)` catches. In other elements the
  field is treated as a formula field: an Assignment skips it, and a Create
  or Update Records element fails with "Unable to create/update fields". An
  after-save flow that assigned one previously stopped the whole run.
- **Flows with duplicate component names or split metadata elements are
  rejected.** A flow in which two elements, outcomes, variables, formulas or
  other components share a name, compared without regard to case, fails to
  load with "Duplicate developer name: <name>". Any metadata file whose
  same-named elements are not adjacent fails with "Error parsing file:
  Element variables is duplicated at this location in type Flow", as a
  Salesforce deploy reports it.
- **Flow type specifiers follow Salesforce's rules.** A Get Records result
  read through `Owner` with a type specifier, such as
  `Get_Lead.Owner:User.LastName`, read null and now returns the value. A
  reference through `What`, `Who`, `RelatedTo` or `RelatedRecord` with a type
  specifier is rejected with the org's message, such as `Set_Value
  (Assignment) - The field relationship "$Record.What:Account.Name" isn't
  supported.` Other relationships, such as FeedItem's
  `$Record.Parent:Custom__c.Id`, are accepted. In a namespaced org, a type
  specifier that names a custom object without the namespace
  (`Parent:Widget__c` for `ns__Widget__c`) is rejected, as the org does not
  apply its namespace there.
- **Flows can call quick actions.** A flow's quick action call, and
  `Invocable.Action.createCustomAction` of type `quickAction` from Apex,
  perform the action, with each input parameter but `contextId` setting a
  field of the record it saves. The global and object-specific actions every
  new org has (`NewTask`, `LogACall`, `NewContact`, `Case.NewChildCase`,
  `Task.Defer` and others) are available without being in the source,
  including to code of a package loaded with `path@ns`.
- **Quick action describe and template calls read the org's actions.**
  `QuickAction.describeAvailableQuickActions` and `describeQuickActions`
  returned placeholder actions, and `retrieveQuickActionTemplate(s)` guessed
  an action's type and target from its name. They now describe the actions
  defined in the source and the standard ones: each action's type, label,
  target object, parent field, record type, default values and layout, and a
  template's default values hold the layout's fields, the context record in
  matching lookups and the predefined values. `describeAvailableQuickActions`
  of an unknown object raises `SecurityException` "sObject type '...' is not
  supported". A literal predefined value on a field type Salesforce rejects
  fails schema preparation, or removes the action under `--skip-errors`.

## v1.6.29 — 2026-11-30

- **An update of a person account's contact saves the person account.**
  Updating the Contact of a person account ran the Contact triggers and left
  the Account's person fields unchanged. As in sfapex, the update statement,
  `Database.update`, upsert, a flow's Update Records element and a REST PATCH
  now save the person account: the Account triggers run, the Contact
  triggers do not, and the Account's person fields (`Person<Field>`,
  `<Field>__pc`) take the contact's new values. `Database.update` and
  `Database.upsert` return the Account's Id for the row. A Contact field the
  Account has no counterpart for, such as `ReportsToId`, fails the row with
  `INVALID_FIELD_FOR_INSERT_UPDATE`. Account now has the `PersonDoNotCall`,
  `PersonHasOptedOutOfEmail` and `PersonHasOptedOutOfFax` fields.
- **An Opportunity split inserted without a type is a Revenue split.** A
  split inserted without a `SplitTypeId` had no type, so its percentage was
  not taken from the owner's Revenue split. It is now a Revenue split, as in
  Salesforce.
- **Opportunity split totals are checked after every row of an update is
  saved.** An update that moved percentage between two splits failed on its
  first row, because the 100% total of the split type was checked after each
  row. As in Salesforce, the total is now checked once, after every row of
  the statement is saved.
- **`--feature AddTeamMembersWhileEditingSplits` lets a split add its user to
  the opportunity team.** It models the Setup setting "Let users add members
  to opportunity teams while editing splits" and turns on Opportunity
  Splits. With it, a split for a user who is not on the opportunity team is
  accepted, and the user is added to the team with Read access. The setting
  is not in the Metadata API, so when a test fails because a split was
  rejected for a user who is not on the team, aer prints a tip naming the
  feature.
- **The Revenue Cloud fields of Quote, Order, Contract and other objects are
  defined.** With `--feature RevenueCloud`, standard fields such as
  `Order.QuoteId`, `OrderItem.QuoteLineItemId`, `QuoteLineItem.NetUnitPrice`,
  `Quote.CalculationStatus` and `Contract.IsPricingContract` were missing, so
  Apex, flows and formulas that used them did not compile or load. 151 fields
  are now defined on Quote, QuoteLineItem, Order, OrderItem, Asset,
  AssetRelationship, Contract, Product2 and other objects, along with the
  `SalesTransactionType` object. As in Salesforce, a System Administrator
  reads most of them only once assigned the Revenue Cloud permission set that
  grants them; `--assign-perms` assigns them to the default user. A renewal
  term without its unit, a unit without its term, or a term that is not a
  positive whole number is rejected on Contract with
  `FIELD_INTEGRITY_EXCEPTION` and on Asset with `INVALID_INPUT`.
- **Missing standard Case, Contact and Opportunity fields are defined.**
  `Case.ProductId`, `Case.IsClosedOnCreate`, `Case.IsSelfServiceClosed`,
  `Case.IsVisibleInSelfService`, `Contact.CanAllowPortalSelfReg`,
  `Contact.DepartmentGroup`, `Contact.TitleType`, `Opportunity.LastSyncTime`
  and `OpportunityLineItem.LastSyncTime` are now defined, so Apex that
  references them compiles. `LastSyncTime` is available to code saved at API
  68.0 or later. `IsClosedOnCreate` is set on insert to whether the case has
  a closed status, and `IsSelfServiceClosed` reads back false while the case
  is open. Deleting a product that a case looks up fails with
  `DELETE_FAILED`.
- **Field Service sets durations from work types and creates service
  appointments.** A work order or work order line item saved with a work type
  and no `Duration` takes the work type's `EstimatedDuration` and
  `DurationType` before its before triggers run. When the work type has
  `ShouldAutoCreateSvcAppt` set, a service appointment is created for the
  record, starting at its `CreatedDate` and due seven days later; an
  appointment that fails to save fails the record's save. A service
  appointment inserted without a `Duration` under a work order or line item
  takes the parent's duration, and `DurationInMinutes` is computed on work
  types, work orders, line items and service appointments.
- **Flows with a Decision or Wait element that has no default outcome label
  are rejected.** Salesforce refuses to deploy such an active flow, with
  "<name> (Decision) - Enter a label for the default outcome." or "Required
  field is missing: defaultConnectorLabel". aer ran the flow, so a test
  could pass for a flow that could not be deployed. `aer test` and
  `aer exec` now treat the flow as invalid, and an `aer server` deploy of it
  fails. An `aer server` deploy also rejects an active flow whose Start
  element is not connected to another element.
- **Formulas in flows saved at API 64.0 or later read Time fields as Time.**
  aer read a Time field as Text in every flow formula, so it rejected a flow
  that called `TEXT()` or `HOUR()` on the field. From API 64.0, as in
  Salesforce, `TEXT()` of 9:30 is `"09:30:00.000"`, `HOUR()` returns the
  hour, and `ISBLANK()` of a set field is false. Flows saved below 64.0 still
  read the field as Text. `TEXT()` of `TIMEVALUE()` or `TIMENOW()` no longer ends
  in `Z`.
- **A blank operand of `&&`, `||` or `!` in a flow formula is false.** A
  formula such as `true && CONTAINS({!BlankText}, "Done")` threw a
  `NullPointerException`, and the flow ran its fault path. It now
  evaluates to false, as `AND()`, `OR()` and `NOT()` already did and as in
  Salesforce.
- **A flow passes a Text value to an `Id` invocable variable as an Id.** When
  a flow passed a Text variable or a lookup field read by Get Records to an
  `@InvocableVariable` declared `Id` (or `List<Id>`), the action received a
  String, and a call such as `input.recordId.getSObjectType()` failed. The
  value is now converted to an Id; a value that is not an Id raises
  "Invalid id" and the flow takes its fault path.
- **`JSON.deserialize` sets the members of standard classes in every test.**
  Deserializing an object of some standard classes, such as
  `Messaging.InboundEmail.TextAttachment`, left its members unset in some
  tests of a run and not in others, so `headers` could be null.

## v1.6.28 — 2026-11-30

- **A subclass of an inner class can use the static members of the
  superclass's enclosing class by their bare names.** In a class such as
  `AccountBuilder extends BaseKit.Builder`, a call to a static method of
  `BaseKit` like `label('account')` failed with "Method does not exist or
  incorrect signature", a static field of `BaseKit` like `PREFIX` failed with
  "Variable does not exist", and every test class that depended on the
  subclass was skipped. As in sfapex, these names now resolve to the static
  methods and fields of each superclass's enclosing classes and of their
  ancestors. When the subclass's own enclosing class declares a member of the
  same name, that member is used.

## v1.6.27 — 2026-11-29

- **An exception thrown by a static initializer can be caught after `new`.**
  When a constructor call was the first use of a class and the class's static
  initializer threw, the caller's `catch` block did not run and the test
  failed with "failed to initialize static fields for <Class>". As in
  sfapex, the exception now reaches the caller with its own type and
  message, as it already did when a static method call was the first use.
- **`JSON.deserialize` raises `System.TypeException` for an abstract class or
  interface.** `JSON.deserialize`, `JSON.deserializeStrict` and
  `JSONParser.readValueAs` created an instance of an abstract class or an
  interface when a JSON object was deserialized into one, as the target
  type, a member, a list element or a map value. They now raise
  `System.TypeException` with "Cannot deserialize JSON as abstract type:
  <Type>", as sfapex does. A null or absent member still deserializes.
- **A subscriber field on a packaged platform event keeps the event's publish
  behavior.** When subscriber source added a field to a packaged platform
  event (`objects/ns__Event__e/fields/`), the event lost the package's
  `PublishImmediately` behavior, and `EventBus.publish` counted as a DML
  statement instead of a publish immediate DML. An `object-meta.xml` in a
  second source directory also did not set an object's publish behavior.
  Both now keep the publish behavior that is declared.
- **Flow output variables can be read as properties of a typed interview.**
  Code such as `interview.greeting` on a `Flow.Interview.<Flow>` compiled but
  failed at runtime with "undefined field: Flow.Interview.greeting". It now
  returns the variable's value, typed from the flow's definition, for String,
  Boolean, Number, Date, record, record collection and Apex-defined
  variables. Reading an input-only variable, a variable that is neither input
  nor output, or an undeclared name is the compile error "Variable does not
  exist: <name>", as in sfapex.
- **`Datetime.now()` no longer moves backward during a test.** Small
  differences between clock readings could make `Datetime.now()` return an
  earlier time than a previous call, so code that waited for a new
  millisecond could reuse a timestamp and fail intermittently with a
  duplicate value on a unique field.

## v1.6.26 — 2026-11-27

- **Test runs on macOS no longer slow down when other programs hold memory.**
  aer capped its own memory use at 80% of the memory macOS reported as
  available, and macOS does not count the memory of other programs that it
  can compress or swap. With another program holding 10 GB of a 16 GB Mac,
  the cap was under 2 GiB, aer spent most of the run reclaiming memory, and a
  run took more than twice as long. aer no longer sets this cap on macOS;
  it still follows `GOMEMLIMIT`, and it decides how many tests to run at once
  from the memory pressure level as before.
- **`-vv` performance diagnostics are printed when tests fail.** A run with a
  failing test ended before the diagnostics were printed, so `-vv` showed the
  VM count, the memory budget and the refusals to add a VM only when every
  test passed.
- **Tests that query custom metadata run faster when test databases are on
  disk.** With `--spill-to-disk=always`, a low memory budget, or memory
  pressure, each test that queried a custom metadata type with an
  `EntityDefinition` or `FieldDefinition` relationship rewrote those
  definition rows into its database.
- **A missing `--bootstrap-db` file is reported by name.** `aer test` failed
  with "unable to open database file: out of memory (14)" when the bootstrap
  database did not exist. `aer test`, `aer exec` and `aer server` now stop
  before loading anything with "bootstrap database X does not exist", and
  reject a directory passed as the bootstrap database.

## v1.6.25 — 2026-11-27

- **`Security.stripInaccessible` keeps only the Id of a record the user
  cannot access.** With `enforceRootObjectCRUD` set to false, the records of
  an object the running user lacks the object permission for came back with
  every field. As in sfapex, a `READABLE` strip now removes every field
  except `Id`, child relationship lists included, and a `CREATABLE`,
  `UPDATABLE` or `UPSERTABLE` strip removes the fields the record sets.
  `getRemovedFields()` reports the removed fields.
- **`EmailMessage.Name` is computed from `Subject`.** The field read as null
  for every email message. It now holds the `Subject`, or "[No subject]" when
  the subject is blank, and can be used in a query filter.
- **Each flow has a `FlowVersionView` row.** A query for the version that a
  `FlowDefinitionView` row's `ActiveVersionId` or `LatestVersionId` names
  returned nothing. Each flow now has a `FlowVersionView` row whose
  `ApiVersion`, `ApiVersionRuntime`, `RunInMode`, `Status`, `ProcessType`,
  `Label` and `Description` come from the flow's metadata, and tests can query
  it without `SeeAllData`. A packaged flow's `FlowDefinitionView` row is now
  active and names its active version. As in sfapex, an Id or an
  18-character String compared with `DurableId` matches the 15-character value
  it holds.
- **`@future` methods and batch jobs can enqueue one queueable job.**
  `Limits.getLimitQueueableJobs()` returned 50 in a `@future` method and in a
  batch job's `execute` method, and `System.enqueueJob` accepted up to 50
  jobs. As in sfapex, the limit is now 1 in both, and `System.enqueueJob`
  enforces it.
- **Scheduled jobs run by tests get the synchronous governor limits.** A job
  scheduled with `System.schedule` and run by `Test.stopTest()` or at the end
  of a test method got the asynchronous limits. As in sfapex,
  `Limits.getLimitCpuTime()` now returns 10,000 in such a job and
  `Limits.getLimitHeapSize()` the synchronous heap limit.
- **`node_modules` and hidden directories are skipped when loading source.**
  A project with an npm-installed `node_modules` under a UI bundle loaded
  slowly, most of all on Windows, and each `npm install` invalidated the
  cached schema. aer no longer reads these directories when loading a project,
  `aer server` no longer registers the LWC modules that npm packages ship as
  the org's components, and the language server and `aer test --watch` no
  longer scan or watch them. A static resource folder is still zipped with
  everything in it, `node_modules` included, as Salesforce deploys it.
- **Guest users cannot own records.** An insert or update that set `OwnerId`
  to a site's guest user succeeded. It now fails with
  `FIELD_INTEGRITY_EXCEPTION` "field integrity exception (Guest users cannot
  be record owners.)", as in sfapex. A record a site's guest user inserts
  is owned by the site's guest record default owner, which aer reads from
  `<siteGuestRecordDefaultOwner>` in the site metadata, or by the default user
  when the site names none; `Site.GuestRecordDefaultOwnerId` holds that user.
  A site whose default owner is a username the org's users do not include
  fails the guest user's insert with an error naming the site and the
  username.
- **`Auth.CommunitiesUtil` reports guest and external users.**
  `isGuestUser()` always returned false and `isInternalUser()` always returned
  true. `isGuestUser()` now returns true for a site's guest user, and
  `isInternalUser()` returns false for a guest user and for portal and
  community users.
- **Signed `when` values, `merge as user` and `merge as system` compile.**
  A `when` value with a plus sign or more than one sign (`when +-5`,
  `when - -5L`) and the `merge as user` and `merge as system` statements were
  syntax errors. They now compile and run as in sfapex: the signs apply
  to the value, and the merge statements run as `Database.merge` with
  `AccessLevel.USER_MODE` and `AccessLevel.SYSTEM_MODE`. A `switch` on a Long
  now matches an Integer `when` value.
- **A merge requires Delete access to every record it merges.** A merge
  deleted losing records the running user could not delete. In user mode,
  under `with sharing`, and in `System.runAs` from a class that declares no
  sharing, a merge without Delete access to the master and every losing
  record now fails with `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`. In
  user mode, a user who cannot read the object gets a `SecurityException`,
  and a user who can read it but lacks Delete on it gets
  `INSUFFICIENT_ACCESS_OR_READONLY` "Merge requires delete permissions on the
  standard object", where `Database.merge` threw a `SecurityException`.
- **SOSL `RETURNING` accepts a field after `TOLABEL()`, `CONVERTCURRENCY()`
  or `FORMAT()`.** Such a field list was a syntax error. An unaliased
  `FORMAT()` in a SOSL search now puts the formatted text in the field, as
  Salesforce does, where aer put the field's own value.

## v1.6.24 — 2026-11-26

- **Record-triggered flows run on every save that meets their criteria.** A
  flow that had been considered for a record was skipped on later saves of
  that record in the same DML statement, even when its entry criteria had
  been false. So when an after-update trigger and an after-save flow each
  updated a record, a second flow whose criteria the later update met did not
  run. As in Salesforce, a before-save or after-save flow now runs for each
  save of a record whose entry criteria are met.
- **A failed flow DML element names the records it failed.** A DML element
  with no fault connector reported only its first error. The save now reports
  each failed record as "The flow tried to update these records: <Id>. This
  error occurred: ...", joined by "---", as Salesforce does whenever the save
  holds more than one record or is a partial save. In a partial save
  (`allOrNone` false), a flow fault failed every row with
  `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY`; now only the rows that started an
  interview of the failing flow fail, with the flow's own status code and
  message, and the other rows are saved. A partial update now fails a record
  that an after-save flow's Custom Error element marked, as a partial insert
  already did.
- **Workflow rules do not run for an update made during the record's own
  save.** An after insert trigger that updated the records being inserted
  ran workflow rules for that update, and their field updates fired the
  update triggers again, which could exceed the SOQL limit. The rules now run
  once, for the outer save, against the record as saved.
- **Case milestones and after-save flows run in the order of the flow's API
  version.** An after-save flow saved at API 54.0 or later now runs before the
  milestones of a case entering its entitlement process are created, and one
  saved at 53.0 or earlier runs after them. In both cases the flow's `$Record`
  now carries the `SlaStartDate` the process set.
- **A Lead inserted with a blank `Status` is blank to validation rules.** An
  insert that set `Status` to null or `''` got the default lead status before
  triggers ran, so a rule testing `ISBLANK(TEXT(Status))` never fired. Before
  insert triggers and validation rules now see the blank value, and the
  record is saved with the default status, which after insert triggers see.
- **Record type picklist defaults apply to fields defined in other folders.**
  A record type's picklist values were dropped when the field was not defined
  in the record type's own object folder, as with a person account record type
  naming Account fields or a record type naming a standard field such as
  `Industry` that the source does not include. Records of those record types
  now get the record type's default value. An entry that names no picklist
  field is invalid metadata: aer reports every such entry in one run, along
  with the tip about `aer check` and `--skip-errors`, and skips them under
  `--skip-errors`. `Contact.Gender` now exists, sharing its values with
  `Account.PersonGender`.
- **`QuoteLineItem` takes `Product2Id` from its price book entry.** A quote
  line inserted with a `PricebookEntryId` and no `Product2Id` kept a null
  `Product2Id`, so formulas reading the product through the line were blank.
  An explicit `Product2Id` is kept, as in sfapex.
- **Asset participants default `UsageType` to Automotive.** An
  `AssetContactParticipant` or `AssetAccountParticipant` inserted without
  `UsageType` failed with `REQUIRED_FIELD_MISSING`. The insert now stores
  Automotive.
- **An overload with a subtype parameter is a separate method.** A method
  such as `apply(Integer, AccountBuilder)` beside an override of an abstract
  `apply(Integer, Builder)` failed to compile with "Method must use the
  override keyword". As in sfapex, an override must match the parameter
  types exactly, so the overload needs no `override` keyword.
- **`hashCode()` and `toString()` work in any case.** A call to
  `hashcode()` in a class that does not declare it failed with "method not
  found", and a `toString()` override declared as `tostring()` was not used by
  string concatenation or `String.valueOf`.
- **`ApexTypeImplementor` lists only public and global classes.** A class is
  listed only when it and its top-level class are declared public or global,
  so a stub implementation nested in a private `@IsTest` class is not listed.
  Code that looks for the single implementor of an interface no longer finds
  the test stubs too.
- **Savepoints block callouts and end with their transaction.**
  `Database.setSavepoint` and `Database.rollback` marked uncommitted work, so
  a callout after a savepoint failed with "You have uncommitted work pending"
  even after a rollback. These calls now count one DML statement and no DML
  rows, and a callout made while a savepoint is active raises
  `CalloutException` "All active Savepoints must be released before making
  callouts." Savepoints are released at `Test.startTest()` and
  `Test.stopTest()` and at the start of each batch phase, queueable, finalizer
  and test method; a rollback to one raises "Savepoint does not exist in this
  context".
- **Async job state is serialized.** A `Database.Stateful` batch's state is
  now serialized after `start()` and each `execute()`: a `Savepoint` in it
  fails the job with "System.SerializationException: Not Serializable:
  System.Savepoint", which `Test.stopTest()` throws. Transient fields read as
  null in the next phase and in a batch or queueable started by
  `Database.executeBatch` or `System.enqueueJob`, even when they have an
  initializer.
- **The string form of a package object shows only accessible fields.**
  `String.valueOf` and string concatenation of a managed package object, and
  of an exception, listed its private and public fields to subscriber code.
  They now list only the fields the calling code can access.
- **`@JsonAccess` is enforced across namespaces.** `sameNamespace` was never
  checked, and a class with no annotation could be serialized and deserialized
  from any namespace. A class with no annotation saved at API 49.0 or later
  now behaves as `sameNamespace`. One saved earlier can be deserialized from
  any namespace, and serializing a package class from another namespace raises
  "Cannot serialize type from package: ns.Class".
- **Classes called from a trigger run at their own API version.** A class
  method called from a trigger ran with the trigger's API version. The
  trigger's version now applies only to the trigger body.
- **Apex saved at older API versions behaves as it does in an org.** At
  runtime, aer now applies these version rules:
  - Before 54.0, `isAccessible()` of a custom setting or custom metadata type
    is true without access.
  - `Date.valueOf(Datetime)` keeps the time of day before 34.0, and before
    54.0 for a Datetime from `newInstance`, `valueOf` or (before 35.0) JSON.
  - Before 53.0, `getId()` of a failed `Database.update` result is null; from
    53.0 a failed `Database.upsert` of an existing record returns the Id.
  - Before 51.0, `String.format` treats a single quote as the start of quoted
    text, so `"it's {0}"` formats as `"its {0}"`.
  - From 41.0, `new URL(String)` rejects a bracket in the path and reports a
    bad percent escape as "Malformed escape pair at index N"; before 41.0 it
    accepts both.
  - Before 35.0, deserializing JSON into an SObject throws "No such column"
    for an unknown attribute, `JSON.deserialize` into `Id` gives the
    15-character form, and `Pattern.split` keeps a leading empty item.
  - Before 32.0, `null instanceof T` is true. Before 28.0, `JSON.serialize`
    includes fields a query returned as null. Before 26.0, a batch's
    `finish()` cannot start a batch.
  - From 28.0, `VLOOKUP` in a validation rule sees only test data in a test
    without `SeeAllData`; the version of the class issuing the DML decides.
  - Before 17.0, a Decimal quotient takes the dividend's scale, decimal
    literals pass through Double, and Number and Percent fields read as
    Double. From 17.0, `HttpResponse.getBody()` decodes a byte body with the
    charset its `Content-Type` names, and raises `CalloutException` "Could not
    parse HTTP response body to string" for one Java does not support.
  - Before 15.0, DML cuts an over-long text value to the field's length
    instead of failing with `STRING_TOO_LONG`.
  - Apex saved at 21.0 or earlier can insert and delete a `FeedPost`, which
    creates and removes its `FeedItem`.
  - Below 34.0, `fields.getMap()` keys a field of the executing namespace
    without its prefix.
- **Compile errors that depend on API version.** aer now reports these as
  Salesforce does:
  - Two `@AuraEnabled` methods of the same name: "Overload of AuraEnabled
    method: both overload is not permitted", from 55.0.
  - A `@ReadOnly` REST method without `@RemoteAction` or `webService`, before
    49.0.
  - `@NamespaceAccessible` inside a class that is neither global nor
    `@NamespaceAccessible`, from 50.0 only, once per error and with the org's
    message.
  - A `FeedItem` query without an `Id` filter, before 23.0: "Implementation
    restriction: FeedItem requires a filter by Id".
  - `EventBus.ChangeEventHeader.changedFields` before 47.0 and
    `BatchApexErrorEvent` before 44.0.
  - Any annotation on an interface method is a syntax error, an
    `@InvocableMethod` method accepts no annotation but `@Deprecated`, and
    `@NamespaceAccessible` with `@AuraEnabled` reports "AuraEnabled methods
    cannot be NamespaceAccessible".
  - A trigger on `FeedPost` fails with "SObject type does not allow triggers:
    FeedPost".
  - A local declared with an invalid type reports "Invalid type" once, and a
    later use of the variable reports "Variable does not exist".
- **`Messaging.sendEmailMessage` and Case email messages follow the org's
  rules.** `sendEmailMessage` requires `enableDraftEmails` in `Case.settings`
  and raises sfapex's exceptions without it, for a null list, for a sent
  email ("Email status must be draft.") and for a draft without a Case
  parent. An `EmailMessage` inserted on a Case with `Status` 5 fails with
  `INVALID_OPERATION`, and one without a `Status` gets 3.
- **DataWeave `dw::Runtime::version()` returns "2.12"**, and the `F` date
  pattern letter is the aligned week of the month, as in Salesforce.
- **Instance initializer blocks count toward coverage.** Their statements
  were run and marked covered but left out of the class's total, so a class
  with one reported fewer lines than Salesforce.
- **Flows that format values load alongside unmanaged package flows.**
  Loading source flows together with an unmanaged package's flows failed with
  "duplicate class declaration: AerFlowFormat", and in `aer server` every save
  through a flow that formats a value failed with "identifier AerFlowFormat
  not found in binding". A duplicate class, interface or enum is now reported
  at the second declaration and names the file of the first.
- **`aer server` honors API versions.** A Metadata API deploy now saves each
  class and trigger at the API version in its `-meta.xml` file, and reports
  Salesforce's `ApexApiVersionRetirement` notification for classes saved
  below 20.0. The Tooling `apexCompileResults` resource exists from v68.0, and
  REST and Bulk API 1.0 requests below v31.0 get Salesforce's "The requested
  resource no longer exists." responses.
- **`aer package mock` types custom metadata relationships.** A Metadata
  Relationship field to `EntityDefinition` or `FieldDefinition` was mocked as
  a plain string with no `__r` relationship, so a package validation rule
  reading through it stopped the command with "the package's metadata
  references fields the package does not contain".
- **Parallel test runs size themselves from available memory on every
  platform.** aer stopped adding test VMs once 80% of physical memory was in
  use, counting every other program, so on a busy machine a run could stay at
  one VM. It now keeps a reserve of 1 GiB or 5% of memory, whichever is
  larger, free. On Windows it also reads the low-memory notification and job
  object limits and keeps clear of the commit limit; on Linux it reads memory
  pressure stall information and `memory.high` cgroup limits, which a
  `MemoryHigh=` slice previously ignored until systemd-oomd killed the run.
  The `-vv` performance diagnostics show the readings behind each refusal to
  add a VM.

## v1.6.23 — 2026-11-24

- **More tests run in parallel on macOS when memory is available.** On macOS,
  `aer test` counted the memory that idle programs keep resident as used, so
  aer was overly conservative about scaling up to make use of available memory.
  aer now decides from the memory pressure level that macOS reports: it adds
  VMs while the pressure level is normal and swap use is not growing, moves
  test databases to disk at the warning level, and releases VMs at the warning
  and critical levels. The `-vv` performance diagnostics show this rule in
  place of the 80% memory ratio. Linux and Windows runs are unchanged.

## v1.6.22 — 2026-11-24

- **A flow that exceeds a governor limit fails the save with a catchable
  `DmlException`.** A record-triggered flow that exceeded a limit such as the
  DML rows limit raised an uncatchable `System.LimitException`. As in
  sfapex, the save now fails with a `DmlException` whose status code is
  `LIMIT_EXCEEDED` and whose message begins "CANNOT_EXECUTE_FLOW_TRIGGER". A
  failed DML statement no longer leaves counted the queries, DML statements
  and DML rows its triggers and flows used.
- **DML and queries use CPU time.** Saving records and running queries
  charged no CPU time, so a test that saves many records read about 1 ms of
  CPU time where an org reads hundreds. Each DML statement, DML row, query and
  query row now charges synthetic CPU time.
- **Flow Get Records queries run once per trigger batch.** A Get Records
  element ran one query per record unless its filter was a single equality
  with a field of the triggering record, so a bulk insert could fail with
  "Too many SOQL queries: 101". Elements with several conditions, OR or
  custom logic, `Contains`, range operators, `In`, values from other
  elements, and the filter queries of Update Records and Delete Records
  elements now run once for the whole batch, as in the Flow runtime.
- **Update Records on a parent of the triggering record updates it.** An
  Update Records element on `$Record.Account`, `$Record.Account.Parent` or a
  custom parent relationship updated nothing. It now saves its field
  assignments to the parent record, as in Salesforce. An element on a
  polymorphic relationship such as `$Record.What` still updates nothing, as in
  Salesforce. Such an element that assigns a field the `OldValue` of a history
  record no longer fails to compile with "Illegal assignment from Object to
  String".
- **Flow formula arithmetic follows the formula engine.** `+` was always text
  concatenation, so `TEXT(1 + 1) & TEXT(2 + 2)` gave `6` instead of `24`, and a
  Date plus `7.5` was concatenated as text. Operators are now typed by their
  operands; a fractional day count added to a Date is truncated; `TEXT()` of a
  number drops trailing zeros and `TEXT()` of a date/time is the GMT time with
  a `Z` suffix; division keeps 39 significant digits; and a Number or Currency
  formula is rounded to its declared scale. An Assignment element's Add or
  Subtract on a Date moves it by whole days, treating a blank Date as today.
- **Flows with formulas Salesforce rejects fail to load.** A flow whose
  formula applies `+ - * /` to the wrong operand types, `MOD()` to a non-Number
  or `TEXT()` to Text loaded and ran. It now fails `aer test` and `aer exec`
  with Salesforce's deploy error, and is skipped with a warning under
  `--skip-errors`. A Time field reads as Text in a flow formula, as in
  Salesforce: arithmetic on it and `TEXT()`, `HOUR()`, `MINUTE()`, `SECOND()`
  and `MILLISECOND()` of it are rejected, and at run time a formula that reads
  it is blank unless every read is inside `ISBLANK()`, `ISNULL()` or
  `TIMEVALUE()`. `aer test --reference` and `--verify` now deploy such flows
  and report them at the end of the run instead of stopping before the deploy.
- **`Decimal.valueOf` and `Decimal.divide` round as sfapex does.**
  `Decimal.valueOf(String)` kept every digit; it now keeps 33 significant
  digits, rounding half to even. `Decimal.divide(divisor, scale)` lost digits
  past the 33rd before rounding, and `DOWN` and `HALF_DOWN` at a negative
  scale truncated at the wrong place.
- **Chatter and entitlement objects follow their settings.** `FeedItem`, the
  Chatter group objects, `Entitlement`, `ServiceContract` and the milestone
  objects are present unless `Chatter.settings` sets `enableChatter` or
  `Entitlement.settings` sets `enableEntitlements` to false, as in a new org.
  With either set to false, aer has none of that setting's objects and fields,
  including Case and WorkOrder's SLA and milestone fields. Deploying a settings
  file that turns off Chatter, entitlements, Surveys, Enterprise Territory
  Management, Forecasting, contacts to multiple accounts, account or
  opportunity teams, Omni-Channel, Communities or tagging to `aer server` now
  removes that feature's objects, and a deployment that carries only a
  Survey, OmniChannel, Communities, Search or Language settings file no longer
  fails with "no supported metadata components found in deployment".
- **Inserting a Quote requires an `OpportunityId`.** As in a new org, a Quote
  inserted without an `OpportunityId` fails with `REQUIRED_FIELD_MISSING`
  unless `Quote.settings` sets `enableQuotesWithoutOppEnabled` to true.
- **Opportunity Splits.** Inserting an Opportunity created no split. With
  splits enabled (by a `ForecastingSettings` forecast naming a split type, or
  by Apex or source referencing `OpportunitySplit` or `OpportunitySplitType`),
  aer now has the Revenue and Overlay split types, gives the owner a 100%
  split of each type that must total 100%, sets `IsSplit`, computes
  `SplitAmount`, moves percentages between the owner's split and other team
  members' splits, and handles owner changes, with sfapex's errors for a
  split owner who is not on the team and for totals that leave 100%. Without
  splits enabled, `OpportunitySplit` and `OpportunitySplitType` no longer
  exist.
- **`Database.convertLead` matches sfapex more closely.** Lead field
  mappings now apply to the opportunity. Converting into an existing account,
  contact or opportunity fills only its blank fields. `setOpportunityId` and
  `setOverwriteLeadSource` take effect, the lead's tasks, events and campaign
  members move to the contact, and the opportunity closes on the last day of
  the current fiscal quarter. Invalid requests report sfapex's errors
  instead of converting or raising an error Apex could not catch, and
  `allOrNone` rolls back rows already converted. A user-mode update of a
  converted lead fails with `CANNOT_UPDATE_CONVERTED_LEAD` for a user without
  View and Edit Converted Leads. `aer exec` and `aer server` applied no lead
  field mappings when they started from a cached database; they now do.
- **Fields the platform sets are no longer required on insert.** Inserting a
  Solution with only `SolutionName` failed with `REQUIRED_FIELD_MISSING` for
  `TimesUsed`, and other standard fields were wrongly required. aer now
  skips fields Apex cannot set on a new record and fills the values sfapex
  gives them. Inserts of `ApexTestQueueItem`, `CollaborationInvitation`,
  `FeedComment`, `FeedSignal`, `RecommendationResponse`, `VoiceCall`,
  `QuoteDocument` and several other objects report sfapex's errors, and
  `new CreditMemo(BillingAccountId = id)` and similar constructors fail to
  compile with "Field is not writeable", as in sfapex.
- **Quote, Order Product and Communication Subscription Timing numbers are
  auto-numbers.** `Quote.QuoteNumber`, `OrderItem.OrderItemNumber` and
  `CommSubscriptionTiming.Name` read null after insert. They are now
  auto-numbers, eight digits for quotes and ten for order products, and
  `isAutoNumber()` returns true.
- **Contact duplicate rules ignore person accounts.** In an org with Person
  Accounts, a business contact sharing a person account's name, email and
  phone was flagged as a duplicate. Contact rules and
  `Datacloud.FindDuplicates` now compare only business contacts, as in
  sfapex. The Phone matching method now matches 11-digit numbers that do
  not start with 1, such as UK numbers, by their sections.
- **Live callouts return redirects and header names as the server sent
  them.** With `--allow-callouts`, `Http.send()` followed a 302 and returned
  the destination's response. It now returns the 3xx response with its
  `Location` header, as sfapex does. `HttpResponse.getHeader` matches the
  header name in the case the server wrote it, so a server that sends
  `location` answers `getHeader('location')` and not `getHeader('Location')`.
- **Remote site settings and external credentials load in every command.**
  Only `aer exec` loaded them. `aer test` and `aer server` now load them too,
  `ConnectApi.NamedCredentials.getExternalCredential` returns a deployed
  external credential, and a query of `ExternalCredential`,
  `ExternalCredentialParameter` or `RemoteProxy` raises "sObject type 'X' is
  not supported.", as in sfapex.
- **`aer test`, `aer exec` and `aer server` load a project the same way.**
  Custom share objects and feature objects could get different key prefixes
  in each command; they now get the same ones. `aer server` failed to load
  a project with a flow whose async path re-queries a field, and `aer exec`
  with a default namespace failed type checking.
- **LWC preview UI API wires return Salesforce's data.** `getObjectInfo`,
  `getObjectInfos`, `getListUi`, `getListInfoByName` and `getRecord` now
  return what Salesforce sends, built from the object's describe and list
  views, formatted in the user's locale, time zone and currency, and reject
  objects and fields with the org's errors. The navigation shows only the
  custom tabs the user can see.
- **LWC preview renders `lightning-datatable` row actions and `lwc:if`
  loops.** A datatable column of type `action` now shows its row action menu,
  filled from `rowActions`, and fires `rowaction`. A disabled
  `lightning-menu-item` no longer fires `select`. A template that combines
  `lwc:if`, `lwc:elseif` or `lwc:else` with `for:each` or `iterator:name` now
  repeats its content for each item instead of rendering once with blank
  values.

## v1.6.21 — 2026-11-22

- **Tests enforce the Apex CPU time limit.** A test with an endless loop ran
  until `--timeout` (300 s by default) and then failed with "Apex CPU time
  limit exceeded". Tests now run under the 10,000 ms limit (60,000 ms in
  asynchronous Apex), as in an org. As in an org, the `LimitException` is
  raised when CPU time reaches 5,000 ms past the limit, while
  `Limits.getLimitCpuTime()` still returns the limit. A test that runs past
  `--timeout` now fails with a `TestTimeoutError` ("test did not finish
  within the 5m0s timeout") instead of a CPU limit exception. aer's CPU time measurements now match
  current orgs, which report less CPU time for the same work than aer did.
  During a test, the clock advances by at least the CPU time used between two
  readings, so a loop that waits for the clock to move uses about as much CPU
  time as it would in an org, and records stamped after it carry the time the
  test reads.
- **`@BeforeClass` methods run in integration tests.** An `@IntegrationTest`
  class with a `@BeforeClass` method failed to parse. The method now runs once
  before the class's test methods, in its own transaction, which is committed
  when it completes; when it fails, every test method of the class fails. A
  class with two `@BeforeClass` or two `@TearDown` methods fails to compile
  with "Only one method per type can be defined with: BeforeClass".
  `Test.commitTestOnly()` raises a `StringException` outside an integration
  test and in a `@BeforeClass` or `@TearDown` method, with Salesforce's
  messages.
- **Anonymous Apex accepts `return;`.** A `return` statement in anonymous Apex
  was rejected. `return;` now ends the block and commits the work done before
  it, and returning a value from anonymous Apex or any other void method fails
  to compile with "Void method must not return a value".
- **Tests saved before API 24.0 see the org's data.** Test classes saved at
  API 23.0 or earlier see existing records without
  `@IsTest(SeeAllData=true)`, and `SeeAllData=false` does not hide them, as in
  sfapex.
- **A test filter on a namespaced method runs only that method.**
  `-f ns.WidgetTest.creates` also ran every method whose name starts with
  `creates`, such as `creates_many`. It now runs only the named method.
- **`aer test` on a single file loads its dependencies when they are named
  only as types.** A class file whose dependencies appeared only in type
  positions failed with "Invalid type" for each of them. The surrounding
  workspace is now loaded in that case too. A file in a Metadata API tree
  (with its own `package.xml`) inside an SFDX project now loads that tree
  rather than the project's package directories.
- **User-mode queries check field-level security in every clause.** A
  `USER_MODE` query checked only the fields of its `SELECT` and `WHERE`
  clauses, and skipped functions. It now also refuses an unreadable field read
  by `toLabel()`, `DISTANCE()` or an aggregate function, in `ORDER BY`,
  `GROUP BY` (including inside `ROLLUP()`, `CUBE()` and date functions) and
  `HAVING`, in a path prefixed with the queried object's name
  (`SELECT Contact.Phone FROM Contact`), and in `TYPEOF`: the lookup it reads
  through, each `WHEN` object and field, and the `ELSE` fields. The errors use
  sfapex's messages, such as "Invalid field: '<path>'" for an aggregate
  in the `SELECT` clause and "No such column" for one in `ORDER BY`.
- **A denied `COUNT()` query `WITH USER_MODE` raises `SecurityException`.** A
  `SELECT COUNT()` query written `WITH USER_MODE` over an object the running
  user cannot read raised `QueryException` "sObject type '<object>' is not
  supported". It now raises `System.SecurityException` "Access to entity
  '<object>' denied", as sfapex does; only a count run with
  `AccessLevel.USER_MODE` raises the `QueryException`.
- **`Who`, `What` and `Owner` fields read every kind of related record.**
  `Who.LastName` read only contacts, so a filter on the last name of a lead
  matched nothing; `What.RecordType.DeveloperName` matched only records of one
  object and could fail with "Didn't understand relationship 'RecordType'";
  and an Event related to a case read `What` as null. These fields now read
  the related record of any object. As in sfapex, a Name field that only
  users carry, such as the `Email` of a contact through `Who`, reads null, and
  a field no related object supplies, such as `Owner.RecordTypeId`, reads null
  rather than failing with "No such column". `Who.RecordTypeId` is available.
- **Name entity fields are withheld from users who cannot read them.**
  `What.ProfileId`, `What.UserRoleId`, `What.RecordTypeId` and paths through
  them were readable in a `USER_MODE` query and kept by
  `Security.stripInaccessible` for a user without access to them. They are now
  refused and stripped, as the describe already reported.
- **The Name entity cannot be queried directly.** A query `FROM Name` now
  fails with "entity type Name does not support query", at compile time for
  inline SOQL and as a `QueryException` for dynamic SOQL, as do queries on the
  other objects Salesforce does not allow to be queried.
- **Unaliased aggregates in `GROUP BY ROLLUP` and `CUBE` queries work.**
  `SELECT COUNT(Id) FROM Account GROUP BY ROLLUP(Rating)` failed with an
  internal error, and other unaliased aggregates were returned under a
  malformed key. They are now returned as `expr0`, `expr1` and so on.
- **A subquery with `WITH USER_MODE` reports sfapex's error.** A child
  subquery with `WITH USER_MODE` or `WITH SYSTEM_MODE` was a syntax error. It
  now fails with "WITH USER_MODE clause is only supported on top-level
  queries".
- **`Type.forName` resolves a bare name in the caller's namespace order.**
  `Type.forName` of a bare name returned a System class whenever an object
  shared its name. In code with no namespace it now returns
  `System.Location` and `System.Address` first, then an object the org has,
  then a declared type or System class; in namespaced code it returns the
  namespace's own type first, then the System class, then the object. A
  class, interface or enum named like an object is no longer treated as the
  object by class literals, `instanceof` and `isAssignableFrom`.
- **The `Network` object exists only with Experience Cloud.** An org without
  Experience Cloud has no `Network` object, and aer now matches it; a
  reference to `Schema.Network` or the `Network` type enables the feature,
  while calls to `System.Network` methods do not.
- **Custom Address fields require the custom address field setting.** As in
  Salesforce, a custom field of type Address is an error unless
  `CustomAddressField.settings` turns on `enableCustomAddressField`. With
  `--skip-errors`, the field is dropped.
- **Inserting a care plan goal assignment works.** Inserting a
  `GoalAssignment` whose `ParentRecordId` is a `CarePlan` could fail with
  "id value of incorrect type", depending on which features the run had
  loaded.
- **A duplicate-Id update or upsert counts toward DML limits.** An update or
  upsert listing the same Id twice throws "Duplicate id in list"; as in
  Salesforce, it now still counts one DML statement and the list's rows in
  `Limits.getDmlStatements()` and `Limits.getDmlRows()`.
 **Reading an unselected field from an inline query raises
  `SObjectException`.** `[SELECT Id FROM Account].Name` raised an error Apex
  could not catch; it now raises `SObjectException`, as reading the field
  from a variable does.
- **Constructing a standard library type without a callable no-argument
  constructor reports sfapex's error.** `new T()` reported "Constructor
  not defined" for every such type. It now reports "Method is not visible:
  void T.<init>()" or "Type is not visible" where Salesforce does.
- **`Test.invokeContinuationMethod` runs the callback.** It required three
  arguments and ran nothing. It now takes the controller and the
  continuation, runs the method the continuation names, and returns its
  result, raising sfapex's exceptions when the controller has no such
  method or the continuation names none.
- **`XmlStreamWriter` no longer declares a namespace twice.**
  `writeStartElement` and `writeEmptyElement` wrote a declaration for their
  namespace URI, so a following `writeNamespace` declared the prefix again.
  With a null prefix, they now use the prefix bound to the URI, and raise
  `XmlException` when none is bound.
- **ConnectApi additions.** The `ConnectApi.Payments` and
  `ConnectApi.EinsteinLlm` methods compile, returning objects whose properties
  are null. The `ConnectApi.ChatterFeeds` methods that have a `setTest`
  method return the registered result in tests without `SeeAllData`.
  `ConnectApi.ContentHub.getRepositories()` raises `NoAccessException`
  "Insufficient Privileges" outside a test, as in an org without Files
  Connect.
- **WireMock mappings can use the state extension.** Mappings using the
  WireMock state extension's `recordState` and `deleteState` listeners,
  `state-matcher` request matcher and `state` template helper now load and
  work in `aer server`. `/dev/mocks/state/contexts` lists and resets the
  stored contexts. In a server cluster, scenario states and contexts are
  shared by every server, so a callout's response no longer depends on which
  server handles it. The `jsonPath` helper accepts `default=`.
- **`-vv` test diagnostics report memory throttling.** The performance
  diagnostics printed after a run now show the memory budget and its source,
  whether memory limited how many tests ran at once, whether VMs were
  destroyed or databases moved to disk to save memory, and how to raise the
  budget.

## v1.6.20 — 2026-11-19

- **aer starts faster in the browser.** A page embedding the js/wasm build
  took about 28 s to become ready on a first visit with the default schema and
  12 to 13 s on a later visit, because the first anonymous Apex run and the
  first test run each prepared their own database and every page load read the
  schema of every optional feature to decide which features the source uses.
  Anonymous Apex runs and test runs now share one prepared database, and the
  feature lookup ships with the build instead of being computed at page load,
  so a first visit takes about 16 s and a later visit about 9 s.

## v1.6.19 — 2026-11-19

- **Queries on `User` return only the users the running user can read.** A
  query on `User` returned every user to any running user, including a
  site's guest user under `with sharing`, and a relationship field such as
  `Manager.Email` exposed users the running user cannot read. As in sfapex,
  a query under sharing now returns the running user's own record and the
  users that View All Data, View All Users, Manage Users, the User org-wide
  defaults, the role hierarchy, `UserShare` rows and Manage External Users
  let it read. When `objects/User` sets no defaults, the internal default is
  Public Read Only and the external default is Private. Portal, site and
  guest users read the users shared to them and the users of their account
  and sites that the Portal User Visibility and Site User Visibility
  settings in `settings/Sharing.settings` (off by default) and each
  network's member visibility settings allow.
- **A user's field visibility preferences apply to portal, site and guest
  users.** A user's `UserPreferencesShow<Field>ToExternalUsers` and
  `UserPreferencesShow<Field>ToGuestUsers` preferences decide which of its
  `Email`, `Phone`, `MobilePhone`, `Fax`, address, `Title` and `Manager`
  fields portal, site and guest users read. A `USER_MODE` query reads null
  for each field the preference hides from the viewer; a `with sharing`
  query in system mode reads null only for `Email`, and only for a portal or
  site viewer; a `without sharing` query reads every field. A new user's
  `UserPreferencesShowTitleToExternalUsers` defaults to true.
- **REST query results list fields in `SELECT` order.** Query records,
  record GET responses and query envelopes listed their keys in alphabetical
  order. As in Salesforce, a query record now lists `attributes` first and
  then the fields in the order of the `SELECT` list, with a parent
  relationship's fields together and a subquery's records as `totalSize`,
  `done`, `records`; a query envelope lists `totalSize`, `done`,
  `nextRecordsUrl`, `records`; and a record GET lists every field in describe
  order, or the fields the `fields` parameter names in that order. Tooling
  API query results follow the same order, with the envelope as `size`,
  `totalSize`, `done`, `queryLocator`, `entityTypeName`, `records`.
- **REST query column metadata names a parent column by its relationship.**
  The column metadata of a Contact query selecting `Account.Name` named the
  column `Contacts`, the child relationship name, so a client that laid out
  the result from the metadata found no values under it. The column is now
  named `Account`.
- **Test runs in the browser can print debug output.** The js/wasm build
  ran every test at verbosity 0, so a page embedding aer could not show the
  `System.debug` output of tests. A test run request now accepts `verbose`,
  which prints debug output as `aer test --verbose` does, and test and
  anonymous Apex requests accept `allExceptions`, which logs every caught
  exception as `--all-exceptions` does.

## v1.6.18 — 2026-11-18

- **Visualforce component controllers are constructed for each component
  instance.** A custom component with a controller in an email template got
  a controller whose constructor and field initializers had not run, and
  every component using the class shared that one object across a
  template's renders. As in sfapex, each component instance now gets its
  own controller, built with its constructor and field initializers, and a
  constructor's exception is reported as the template render exception
  sfapex raises. Every component of a page or of both email bodies is
  built in markup order, with its attributes evaluated and `assignTo`
  setters run, before any of them renders, and the setters run again as each
  component renders; a postback restores the controllers from the view state.
  A page component is now written in a `span`, or a `div` for
  `layout="block"`, carrying the tag's client id, and nothing for
  `layout="none"` or in an email template. Saving a view state or a queued
  job no longer runs property getters. An email template whose markup names
  a component that is not `global` is rejected on insert with
  `FIELD_INTEGRITY_EXCEPTION`, and fails to load from source unless
  `--skip-errors` is given.
- **Deleting an email's recipient keeps the email's Task.** Deleting the
  Contact or Lead that a `Messaging.sendEmail` call with
  `setSaveAsActivity(true)` sent to deleted the Task the send created and the
  `EmailMessageRelation` naming the recipient. As in sfapex, the Task is
  kept with its `WhoId` cleared, which undeleting the recipient does not
  restore, and the relation is kept with a null `RelationId`, which undelete
  restores. A Task with the same `WhoId` that no email created is still
  deleted. Deleting the record an email relates to now deletes the
  `EmailMessage`, its relations and its Task, and undelete restores them.
  Under `ALL ROWS`, a deleted Task or Event reads null `WhoId`, `WhatId`,
  `Who.Name` and `What.Name` in the select list and in `WHERE`, and an
  `EmailMessage` reads a null `ActivityId` while its Task is deleted.
- **`StandardController.getId()` keeps the Id it first returned.** For a
  controller built on a record with no Id, `getId()` returned the `id`
  parameter of whichever page was current at each call, so a call after the
  current page changed returned null or another record's Id. As in
  sfapex, the first Id read from the page is kept; a call that finds no
  `id` parameter still leaves a later call free to read one.
- **Packaged record types are distinct from subscriber record types of the
  same name.** A package's record type and a subscriber's record type with
  the same developer name on one object were treated as one, and a profile
  that named a packaged record type as `Contact.ns__Rt` matched nothing, so
  its default was ignored, an insert stored a null `RecordTypeId`, and the
  record type was not available to the profile. Packaged record types are
  now identified by namespace and developer name, `DeveloperName` stays
  bare with the namespace in `NamespacePrefix`, and a package's own profiles
  and permission sets that name its record types bare apply to them.
  `getRecordTypeInfosByDeveloperName()` and `getRecordTypeInfosByName()` are
  keyed by the bare developer name or label, and a key two record types share
  returns the one in the executing namespace.

## v1.6.17 — 2026-11-18

- **Standard fields retrieved from an org keep their standard definition.** A
  standard field file such as
  `objects/Opportunity/fields/StageName.field-meta.xml` carries a type and
  settings like history tracking but no `<required>`, and aer built the field
  from the file alone. `StageName` became nillable and subject to field
  permissions, so a user with object Read and Create and no field
  permissions saw it as neither createable nor accessible. As in Salesforce,
  the field now keeps its standard definition, and the file changes only the
  attributes it can set: inline help text, history tracking, a lookup filter,
  Data Cloud attributes, the value set's controlling field, dependent value
  settings, named value set, and the values and restricted flag of an inline
  value set. This also applies to the fields that optional features, Person
  Accounts, State and Country Picklists and multi-currency add.
- **`DomainCreator` returns enhanced domain hostnames.** Hostnames were built
  from the placeholder My Domain name `test-domain` in legacy formats
  (`test-domain.force.com`, `test-domain.site.com`), did not match
  `URL.getOrgDomainUrl()`, and were rejected by `DomainParser.parse`. They
  now use the My Domain name of the org domain URL in the enhanced domain
  formats (`.my.salesforce-sites.com`, `.my.site.com`, `.file.force.com`,
  `.my.salesforce-setup.com`, the `.salesforce-experience.com` builder and
  preview hostnames, and `<myDomain>--<package>.vf.force.com` and
  `.container.force.com`, where a null package names the org's namespace or
  `c`). `DomainParser.parse` accepts these hostnames and returns their domain
  type and package, and still rejects legacy hostnames and other namespaces
  with "Hostname must belong to this org".
- **Async jobs can update and insert users without Manage Users.** A future
  or queueable job enqueued inside `System.runAs` by a user without Manage
  Users failed with `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY` when it
  updated another user or inserted a user. As in sfapex, a future,
  queueable, batch or scheduled job whose classes declare no sharing or
  inherited sharing runs without sharing and the DML succeeds; a
  `with sharing` job is still restricted.
- **SObject Datetime fields read from JSON keep their milliseconds.**
  `JSON.deserialize`, `deserializeStrict` and `JSONParser.readValueAs` into an
  SObject truncated each Datetime field to whole seconds. As in sfapex, the
  milliseconds are kept on the record and dropped only when it is saved.
- **`@AuraEnabled` methods accept ConnectApi classes.** A method taking or
  returning a ConnectApi class, alone or in a `List`, failed to compile with
  "AuraEnabled methods do not support return type of
  ConnectApi.NamedCredential". These types now compile, as in sfapex;
  `Database.SaveResult`, `Exception`, `Schema.SObjectType` and the other
  unsupported types are still rejected.
- **Anonymous Apex in `aer server` runs as the session's user from the first
  statement.** Until a `UserInfo` call loaded the default admin user, a block
  ran with no current user, so a describe call reported a field the user's
  profile withholds as accessible, and the same call returned false after
  the `UserInfo` call. The Tooling REST and SOAP `executeAnonymous` requests
  and the debug console now run the block as the session's user, and a
  Tooling REST request whose token names no user gets 401.
- **The server rejects a wire to an Apex method that is not cacheable.** As
  in sfapex, a component wiring a method not declared
  `@AuraEnabled(cacheable=true)` receives the error "Apex methods that are to
  be cached must be marked as @AuraEnabled(cacheable=true)" and the method
  does not run. Imperative calls are unchanged.
- **A Home Lightning page is shown only when an assignment names it.** With
  no app, profile or org default assignment, the server rendered the first
  HomePage Lightning page in the source. The page assignment screen now lists
  such a page as not applying, with the reason. `/lightning` opens the app's
  first navigation item, and opens Home only when the app has none.
- **WireMock mappings support scenarios, priority, delays, body files and
  templates.** Mappings with `scenarioName`, `requiredScenarioState` and
  `newScenarioState` answer a sequence of requests in order, and
  `/dev/mocks` shows each scenario's state with reset buttons, also available
  at `GET /dev/mocks/scenarios`, `POST /dev/mocks/scenarios/reset` and
  `POST /dev/mocks/scenarios/{name}/reset`. Stubs are ordered by `priority`.
  The `matchesJsonPath`, `doesNotMatch`, `doesNotContain`, `absent`,
  `caseInsensitive`, `ignoreArrayOrder`, `ignoreExtraElements`, `and`, `or`
  and `not` matchers, `fixedDelayMilliseconds` and `delayDistribution` (a
  delay longer than the callout's timeout fails with "Read timed out"),
  `bodyFileName` from the `__files` directory, `base64Body`, and the
  `response-template` transformer are supported. A mapping using a field or
  template helper aer does not implement now fails to load instead of being
  answered differently from WireMock.
- **The LWC preview supports `lightning/treeGrid`, datatable custom types and
  `getObjectInfos`.** A component importing `lightning/treeGrid` or
  `getObjectInfos` from `lightning/uiObjectInfoApi` failed to load. The tree
  grid renders nested rows from `_children` with expand toggles and supports
  `expandedRows`, `expandAll`, `collapseAll`, `getCurrentExpandedRows` and the
  `toggle` and `toggleall` events. A `LightningDatatable` subclass's
  `customTypes` render with their templates, and a `date-local` column no
  longer shows the previous day in time zones behind UTC.
- **The LWC preview assigns only the properties a user sets.** The property
  form was filled with each property's initializer source text and assigned
  every value to the component as a string, so a property initialized from an
  import received the identifier's name. Inputs now start from a query
  parameter of the property's name, or empty, only properties set by a query
  parameter or typed in the form are assigned, and the other inputs show the
  value the component holds.

## v1.6.16 — 2026-11-17

- **`$Label`, `$Setup` and `$Permission` render in Visualforce email
  templates.** `{!$Label.Name}` and expressions using it, such as
  `{!LOWER($Label.Name)}`, rendered as an empty string in the subject and the
  body, as did `$Setup` and `$Permission` references. A label now renders its
  value, a hierarchy custom setting field its value for the running user, and
  a custom permission whether the running user has it. An unknown label and a
  failing body expression are errors rather than blank or error text in the
  rendered email.
- **Visualforce email templates referencing `$CustomMetadata` are rejected.**
  As in Salesforce, loading such a template from source fails with "Field
  $CustomMetadata.Type__mdt.Record.Field__c does not exist. Check spelling.",
  and inserting it as an `EmailTemplate` fails with that message as a
  `FIELD_INTEGRITY_EXCEPTION` on `Markup`. aer accepted both.
- **Email Id setters reject a String that is not an Id.** `setWhatId`,
  `setTargetObjectId`, `setOrgWideEmailAddressId` and `setTemplateId` of
  `Messaging.SingleEmailMessage`, and `setTemplateId` of
  `Messaging.MassEmailMessage`, stored any String, and the
  `System.StringException` appeared only when the getter was called. As in
  sfapex, the setter now raises `System.StringException` ("Invalid id: ")
  for a String that is not an Id, the empty String included.
- **Rendering an email template with an empty `whatId` no longer prints
  warnings.** Each render printed a warning for every object without a table
  while looking for the record.
- **A helper method of a `without sharing` test class reads every record when
  called inside `System.runAs`.** aer ignored the sharing keyword of every
  `@IsTest` class during `runAs`, so such a helper applied the `runAs` user's
  sharing and returned no rows where sfapex returns the record. As in
  sfapex, code written directly in the `runAs` block applies the user's
  sharing, and a method called from the block runs with the sharing mode of
  its own class.
- **`ApexTypeImplementor` lists inherited interfaces.** A class was listed
  only under the interfaces its own `implements` clause named. As in
  Salesforce, it is now also listed under each interface a class it extends
  implements, at every level, and under each interface those interfaces
  extend, so a concrete subclass of an abstract class implementing an
  interface has a row. Two nested classes of one outer class implementing the
  same interface each have a row; only the first did.
- **`ApexTypeImplementor` queries follow Salesforce's restrictions.** A query
  that does not filter on `InterfaceName` or `DurableId` raises
  `System.QueryException` with "MALFORMED QUERY: ApexTypeImplementor: a
  filter on a reified column is required [InterfaceName,DurableId]", and one
  containing `OR` raises it with "MALFORMED QUERY: Disjunctions not
  supported". aer ran both.
- **`ApexPages.addMessage` ignores a message whose summary is already on the
  page.** As in sfapex, the first message with a given summary is kept,
  whatever the severity and detail of later ones, so
  `ApexPages.getMessages()` returns that summary once. This also applies to
  `ApexPages.addMessages`, to the page message `addError` adds, and to the
  messages of a failed standard controller DML. A controller that called
  `addError` and then copied the record's errors into `ApexPages.addMessage`
  reported each error twice.
- **Runs that enable optional features reuse the cached storage template.**
  The prepared schema of such a run differed from one process to the next, so
  every run rebuilt the template and stored another copy in the cache.

## v1.6.15 — 2026-11-17

- **Navigation menus can name the standard list views of standard objects.**
  A navigation menu item naming the All or Recently Viewed list view of a
  standard object, such as `All_DiagnosticSummaries`, failed validation as
  naming an undefined list view, because aer knew only the Report and
  Dashboard list views. These list views now exist as they do in an org: the
  menu item loads, its `ListView` row is created, and `aer check` reports
  them as standard.
- **Presence statuses can name the Messaging and Phone service channels.** A
  presence status naming `sfdc_livemessage` or `sfdc_phone` failed validation
  as naming an undefined service channel, since the org creates these
  channels rather than source. aer now creates the channel, routing
  `MessagingSession` or `VoiceCall`, when a presence status names it and the
  source does not define it, and `aer check` no longer reports it as missing.
- **External Service registrations of MCP servers load.** An MCP server
  registered in Agentforce Registry is an External Service registration of
  type `ModelContextProtocol`, and loading one failed with "openapi: parse
  failed: spec type not supported by libopenapi, sorry". As in Salesforce,
  such a registration now loads and generates no Apex classes, so
  `Type.forName('ExternalService.<Name>')` returns null.

## v1.6.14 — 2026-11-16

- **Tests saved before API 42.0 can add a second hierarchy custom setting
  record for an owner created in `@TestSetup`.** A second record for the same
  `SetupOwnerId` failed with `DUPLICATE_VALUE` in every context. As in
  sfapex, when the test class or the class performing the DML is saved at API
  41.0 or earlier, a test method can now insert a second record for an owner
  whose record `@TestSetup` inserted, or move a record to that owner.
  `getOrgDefaults()`, `getInstance()` and `$Setup` then read the record the
  test method inserted. A second record inserted within `@TestSetup`, or
  twice within a test method, still fails with `DUPLICATE_VALUE`.

## v1.6.13 — 2026-11-16

- **The Automated Process user reads every record.** Queries run as the
  Automated Process user applied record sharing, so on an object with a
  Private sharing model they returned only the records that user owned. As in
  sfapex, the user now reads every record, with or without sharing and in
  system or user mode.
- **`SELECT COUNT()` on an inaccessible object raises `SecurityException` in
  user mode by default.** In a class saved at API 67.0 or later, a query that
  names no access mode runs in user mode. When the running user cannot read
  the object, a `SELECT COUNT()` query run this way, inline or through
  `Database.countQuery`, now raises `System.SecurityException` "Access to
  entity '<object>' denied", as in sfapex. A query selecting fields, and a
  count with `AccessLevel.USER_MODE`, still raise `QueryException` "sObject
  type '<object>' is not supported".
- **Flow loops run in bulk across a trigger batch.** A record-triggered flow
  whose Loop body looks up records, creates or updates records, calls an Apex
  action or calls a subflow ran that body once per record, so a batch of 200
  records failed with "Too many SOQL queries: 101". As in Salesforce, each
  element in the loop body now runs once per iteration for the whole batch: a
  Get Records element runs one query and record DML runs one statement.
- **Flow lookups that filter on several record fields run once per batch.** A
  before-save Get Records element whose filter compares two or more Id fields
  with fields of the triggering record, joined by AND, ran its query once per
  record, and a batch of more than 100 records failed with "Too many SOQL
  queries: 101". It now runs one query for the batch.
- **`$Record__Prior` reads as null when a flow runs on create.** A
  record-triggered flow that checked `$Record__Prior.Id` for null to tell a
  new record from an updated one failed every insert with
  `NullPointerException`.
- **A flow's async path passes the whole `$Record` to a subflow.** A path that
  passed `$Record` to a subflow and also read one of its fields handed the
  subflow a record holding only that field, so the subflow read null through
  the record's lookups and could take the wrong decision outcome. The record
  now carries every field.
- **A flow's async path selects the `$Record` fields its Get Records filters
  use.** A filter value bound from a `$Record` field failed with "SObject row
  was retrieved via SOQL without querying the requested field".
- **Get Records fault connectors receive every query error.** A query error
  other than an unfilterable field failed the flow instead of taking the
  fault connector. As in Salesforce, a non-Id value compared with an Id field,
  whether written in the flow or read from a variable or record field, now
  faults the element with "invalid ID field: <value>", and one such value in a
  trigger batch faults the lookup for every record in the batch. Before, the
  value matched no rows, or a literal failed to load.
- **`EmailTemplate` DML is setup DML in tests.** Inserting, updating or
  deleting an email template after DML on a non-setup object such as Account
  now fails with `MIXED_DML_OPERATION`, and a template can be inserted after a
  `PermissionSet` or `PermissionSetAssignment`, as in sfapex. aer allowed the
  first and failed the second.
- **`EmailTemplate.DeveloperName` is limited to 40 characters.** A longer name
  now fails with `FIELD_INTEGRITY_EXCEPTION`, as in Salesforce.
- **Changing a Task or Event owner to a Standard User works.** The update
  failed with `TRANSFER_REQUIRES_READ` because the new owner had no
  `ObjectPermissions` row for the object, which sfapex never creates for
  Task or Event. The new owner's read access is now checked the same way the
  running user's is, including the access a user license grants without
  permission rows.
- **Rolling back to a discarded savepoint raises a catchable exception.**
  Rolling back to a savepoint discards the savepoints set after it, and
  releasing a savepoint discards it and those set after it. Rolling back to a
  discarded savepoint failed with "no such savepoint", which a catch block
  could not catch. It now raises `System.TypeException` "Savepoint does not
  exist in this context", as in sfapex.
- **`Attachment.Body` is required.** Inserting an attachment without a
  `Body`, or with a null one, now fails with `REQUIRED_FIELD_MISSING`. An
  attachment saved with `Blob.valueOf('')` reads back as an empty Blob instead
  of null.
- **`HttpResponse.setBodyAsBlob` keeps the Blob's bytes.** A Blob from
  `EncodingUtil.base64Decode` was stored as the text `[37 80 68 ...]`. A null
  argument now raises `NullPointerException` "Argument 1 cannot be null"
  instead of setting the body to `<nil>`.
- **`ContentVersion.ContentBodyId` is set.** Inserting a `ContentVersion` with
  `VersionData` now creates a `ContentBody` and sets `ContentBodyId` to it;
  each new version gets its own body, and a link version has none. An insert
  that sets `ContentBodyId` fails with `FIELD_INTEGRITY_EXCEPTION` when
  `VersionData` is also set and with
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY` otherwise.
- **`FeedItem` content fields are available to classes saved at API 35.0 or
  earlier.** `ContentData`, `ContentDescription`, `ContentFileName`,
  `ContentSize` and `ContentType` failed to compile with "Variable does not
  exist". They now exist for code saved through API 35.0, and `FieldDefinition`
  and `EntityParticle` queries return their rows only to such code.
- **`ORDER BY` accepts standard text areas Salesforce sorts.** `SELECT Id FROM
  ContentDocument ORDER BY Description` failed to compile with "field
  'Description' can not be sorted in a query call". Long text areas that
  Salesforce reports as sortable, such as `ContentDocument.Description` and
  `Product2.Description`, can now be sorted.
- **`toLabel()` on a parent field populates the parent record.** After
  `SELECT toLabel(Account.Industry) ...`, the Account's
  `getPopulatedFieldsAsMap()` now includes `Industry`, so code that copies
  records through the populated fields keeps the field.
- **`Dom.Document.load` ignores the declared encoding.** A document whose XML
  declaration named an encoding other than UTF-8, such as `ISO-8859-1`,
  `UTF-16` or a misspelling like `UFT-8`, raised `System.XmlException`. As in
  sfapex, the declaration no longer affects how the String is read.
- **`PageReference` URLs leave out parameters with null values.** `getUrl()`
  and `String.valueOf` included such a parameter as `b=%3Cnil%3E`. The
  parameter stays in `getParameters()`.
- **`String.escapeSingleQuotes(null)` raises `NullPointerException`.** It
  returned an empty string. It now raises `System.NullPointerException`
  "Argument cannot be null.", as in sfapex.
- **`Metadata.SortOrder` has the constants `Asc_x` and `Desc_x`.** It defined
  `ASCENDING` and `DESCENDING`, which sfapex does not have.
- **`ContactPointTypeConsent.EngagementChannelTypeId` is defined.** Code that
  referenced the field, or its `EngagementChannelType` relationship, failed to
  compile.
- **Health Cloud defines `ContactContactRelation`, `PartyRoleRelation` and
  `PartyRelationshipGroup`.** A Health Cloud codebase that referenced one of
  them enabled Nonprofit Cloud, whose rule that a care plan's participant must
  be a participant of its case then failed inserts with "<name> doesn't belong
  to the case participants list".
- **Validation rule formulas in CDATA sections load.** A formula written in a
  `<![CDATA[ ... ]]>` section failed to parse, and some metadata text holding
  XML entities such as `&amp;lt;` was decoded twice.
- **Inherited inner types resolve in source loaded into a namespace.** A
  subclass overriding a method that returns its superclass's inner type,
  where a top-level class of the same name also exists, failed with "Method
  return types clash".
- **`--skip-errors` skips objects that cannot be loaded.** An object
  definition that failed to load, such as a custom object without a label,
  stopped the run even with `--skip-errors`. It is now left out and reported
  with the other skipped metadata.
- **Apex runs faster.** Method calls, static field access and relationship
  field lookups take less time.

## v1.6.12 — 2026-11-15

- **A null text field matches SOQL `<` and `<=` comparisons.** `WHERE
  AccountNumber < '025-000'` left out records with no `AccountNumber`. As in
  sfapex, a null text, picklist, email, phone, URL, text area, combobox, Id
  or lookup field now compares as the empty string: `<` and `<=` a value
  match the record, `>` and `>=` do not, and `NOT (AccountNumber <
  '025-000')` excludes it. This includes text formulas that evaluate to null
  and text fields read through a null lookup. Null number, currency,
  percent, Date, Datetime and Time fields still satisfy no range comparison.
- **Picklist values outside the value set sort by code point.** `ORDER BY`
  on an unrestricted picklist whose values `c`, `a` and `B` are not in its
  value set returned `a, B, c`. As in sfapex, it now returns `B, a, c`, and
  `c, a, B` with `DESC`.
- **An aggregate query returns a grouped field under each alias.** `SELECT
  Industry ind, Industry otherGroupBy ... GROUP BY Industry` returned the
  value under `ind` only, and `get('otherGroupBy')` raised "Invalid field
  otherGroupBy for AggregateResult". The value is now returned under both
  aliases, and under both names when the field is selected once without an
  alias and once with one.
- **`Trigger.isBefore` and the other Boolean context variables are null
  outside a trigger.** `Trigger.isBefore`, `isAfter`, `isInsert`,
  `isUpdate`, `isDelete` and `isUndelete` returned false when no trigger was
  running. As in sfapex, they now return null, so `if (Trigger.isBefore)`
  raises a `NullPointerException`. `Trigger.isExecuting` still returns false.
- **`StandardController.getId()` returns the current page's `id`
  parameter.** When the controller's record has no Id, `getId()` returned
  null. It now returns the 15-character form of the current page's `id`
  parameter, read when `getId()` is called, so a page set with
  `Test.setCurrentPage` after the controller is constructed is used. The
  record's own Id takes precedence, and the page's `id` is not set on the
  record.
- **`PageReference.getUrl()` encodes parameters as `EncodingUtil.urlEncode`
  does.** `*` was encoded as `%2A` and `~` was left unencoded. As in sfapex,
  `*` is now left as is and `~` is encoded as `%7E`.
- **Email template output fields can bind to controller properties.** In a
  Visualforce email template component, `<apex:outputField>` or a field
  `<apex:column>` whose value was a controller property, such as
  `{!record.Name}`, failed with "object not found: record". It now renders
  the field, and when the property is null it renders an empty field (an
  output field writes an empty span, a column an empty cell). Rendering a
  template no longer runs every getter of the controller, only those the
  template reads, and the declaration line of an automatic property that a
  template reads or assigns through `assignTo` is reported as uncovered, as
  in sfapex.
- **`Blob.toPdf` produces a real PDF.** It returned a PDF header followed by
  the HTML text, which Apex code parsing the PDF could not read. It now
  renders the HTML with `ufo`, as `getContentAsPDF` and PDF email
  attachments do, resolving relative URLs against the org's domain. An empty
  string produces a PDF instead of raising `InvalidParameterValueException`,
  and a null argument raises `NullPointerException` with "Argument cannot be
  null.", as in sfapex.
- **PDFs show Japanese, Chinese, Korean, Greek and Cyrillic text set in
  Arial Unicode MS.** Characters outside Windows-1252 were left out of the
  PDF. They are now drawn with a font bundled in `ufo`, which is embedded in
  the PDF as a subset, as Salesforce embeds a subset of Arial Unicode MS.
  This requires a `ufo` release that supports fallback fonts; an older `ufo`
  reports an error naming its protocol version.
- **`Compression.ZipReader.extract` reads entries whose headers declare a
  size of 0.** Extracting such an entry failed. As in sfapex, the whole
  entry is now returned when its headers declare an uncompressed size of 0
  and a CRC-32 of 0, so code that wraps raw deflate data in a hand-built ZIP
  to inflate it works.
- **`ContentVersion.Checksum` is set.** It is now the lowercase hex MD5
  digest of `VersionData`, on a new document and on a new version of one.
- **`ContentDistribution` URLs use Salesforce's format.**
  `ContentDownloadUrl`, `PdfDownloadUrl` and `DistributionPublicUrl` held
  placeholder values on `example.salesforce.com`. The download URLs now point
  to the org's `file.force.com` domain with `asPdf=false` and `asPdf=true`,
  and `DistributionPublicUrl` is `/sfc/p/<org>/a/<distribution>/<token>` on
  the org's domain, with one 43-character token shared by all three.
- **Url fields without a declared length have a length of 255.** A Url field
  whose metadata has no `<length>` had no limit, so a longer value saved. As
  in Salesforce, describe now reports a length of 255, and inserting or
  updating a longer value fails with `STRING_TOO_LONG`.
- **A custom object without a label is rejected.** A custom object defined
  with no `<label>` loaded with its API name as its label. `aer check`,
  `aer test`, `aer exec` and `aer server` now fail with "Must specify a
  non-empty label for the CustomObject", as a deploy does. Custom metadata
  types, platform events, big objects and external objects are checked too;
  standard objects and objects of installed packages, whose retrieved
  metadata omits the label, are not.
- **Apex runs faster.** Evaluating variables and type names, calling methods
  and builtin functions, and checking object permissions for each query take
  less time, so large test suites finish sooner.

## v1.6.11 — 2026-11-14

- **An update that changes only `OwnerId` is an ownership transfer.** As in
  sfapex, an update that sets `OwnerId` and no other updateable field needs
  only read access to the record, so a user who can read a Private record but
  not edit it can assign it a new owner. After the transfer, that user can
  also delete the record, for the rest of the test class. A queried record
  counts the updateable fields its query selected, so assigning `OwnerId` on
  a record queried with `Name` still needs edit access. aer required edit
  access for every update and refused the delete.
- **Parallel test classes cannot write setup objects.** In a class annotated
  `@IsTest(IsParallel=true)`, DML on `User`, `Group`, `GroupMember`,
  `QueueSobject`, `UserRole`, `PermissionSet` and `PermissionSetAssignment`
  now fails with `APEX_DATA_ACCESS_RESTRICTION`, and `System.schedule` and
  `System.scheduleBatch` raise an uncatchable `System.UnexpectedException`,
  except inside `System.runAs`, as in sfapex. Salesforce skips these checks
  for tests run during a deployment; pass `--skip-parallel-validation` to
  skip them in aer.
- **A scheduled job runs when its test method returns.** A job scheduled
  with `System.schedule` that no `Test.stopTest()` ran never ran, and its
  `execute` lines were reported as uncovered. As in sfapex, it now runs once
  the test method or `@TestSetup` method returns, as the user that scheduled
  it, so a job scheduled inside `System.runAs` runs as that user. A job that
  another scheduled job scheduled during `Test.stopTest()` does not run.
- **Custom big objects follow Salesforce's query and write rules.**
  `Database.insertImmediate`, `insertAsync`, `deleteImmediate` and
  `deleteAsync` failed to compile with a big object argument ("Argument must
  be of virtual sObject type."). They now compile, and as in sfapex
  `insertAsync` raises a `TypeException`, and `insertImmediate` and
  `deleteImmediate` raise an uncatchable `System.UnexpectedException` when
  called from a test. A query that filters on a field outside the big
  object's index fails with a compile error, or a `QueryException` when it
  is dynamic; one that sorts by such a field raises an uncatchable
  `System.UnexpectedException`. Describe reports the fields outside the index
  as not filterable.
- **Updating a record that is already being saved fails with
  `SELF_REFERENCE_FROM_TRIGGER`.** A before update trigger that updated a
  record of its own `Trigger.new`, and an after trigger that updated a record
  a before trigger had rejected with `addError`, saved the update. Both now
  fail as in sfapex. In a partial save, a row that a trigger exception failed
  reports `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY` with the message an
  all-or-none save reports, instead of `EXCEPTION_THROWN`, and the
  "execution of" message names a packaged trigger with its namespace.
- **Users on standard external profiles need the Digital Experiences
  setting.** As in sfapex, inserting a User on the Customer Community Login
  User, Customer Community Plus Login User or Customer Portal User profile,
  or moving one to such a profile, fails with `FIELD_INTEGRITY_EXCEPTION` on
  `ProfileId` unless the source's `Communities.settings` sets
  `enableOotbProfExtUserOpsEnable` to true. Custom profiles with an external
  user license are not affected.
- **Share rows granted to high-volume community users are rejected.** A
  share row whose `UserOrGroupId` is a user with a Customer Community,
  Customer Community Login, High Volume Customer Portal, External Identity,
  External Apps Login or Authenticated Website license now fails with
  `FIELD_INTEGRITY_EXCEPTION`, as in sfapex.
- **Owner and sharing rule share rows cannot be deleted.** Deleting a share
  row whose `RowCause` is `Owner` or `Rule` succeeded. It now fails with
  `DELETE_FAILED` "cannot delete owner, rule or ar implicit share rows", as
  in sfapex. Manual rows, rows with an Apex sharing reason, and
  `ImplicitParent` account share rows can still be deleted.
- **A share type of an object without a share object does not compile.** A
  custom object whose internal and external sharing models are both Public
  Read/Write has no share object, and a class naming `Object__Share`, in a
  type or in a SOQL `FROM` clause, now fails with "Invalid type" as in
  sfapex. A share of an object that does not exist also compiled.
- **After undelete triggers see restored lookups.** When a parent and a
  child looking up to it were deleted together and then undeleted, the after
  undelete trigger received the child with the lookup still null and its
  formula fields calculated from the null value. It now receives the
  restored lookup and recalculated formulas, as in sfapex.
- **DML accessors on an exception without rows raise Salesforce's errors.**
  On a `DmlException` or `EmailException` created with `new`, `getNumDml()`
  returned 0 and `getDmlMessage`, `getDmlStatusCode` and the other indexed
  accessors returned null. As in sfapex, they raise an uncatchable
  `System.UnexpectedException`. On an exception that holds rows, an index out
  of range raises `System.ListException`.
- **`Messaging.renderStoredEmailTemplate` matches Salesforce for missing and
  empty templates.** A template Id that names no template raises
  `System.EmailTemplateRenderException` with `INVALID_CROSS_REFERENCE_KEY`,
  a template that renders no body returns an empty plain text body, and the
  HTML body is null for a template that renders none.
- **A Finalizer can enqueue a job with its own job's duplicate signature.**
  A job enqueued with an `AsyncOptions.DuplicateSignature` kept the signature
  until its Finalizer returned, so a Finalizer that enqueued a successor with
  the same signature got `DuplicateMessageException`. The signature is now
  released when `execute()` returns, as in sfapex. An enqueue refused for a
  duplicate signature now counts toward `Limits.getQueueableJobs()` and
  writes an `AsyncApexJob` row, and a running job that enqueues a job with
  its own signature gets `DuplicateMessageException` instead of "Maximum
  stack depth has been reached".
- **An aggregate query in a SOQL `for` loop counts the rows it returns.** As
  in sfapex, an aggregate query that a `for` loop iterates with an
  `AggregateResult` loop variable counts one row per `AggregateResult`
  toward `Limits.getQueryRows()`, not one per record it aggregated.
- **`Security.stripInaccessible` keeps a clone's queried null fields.** For
  a clone of a queried record, the returned record now holds each queried
  field with a null value, and the Id and audit fields `clone()` cleared, as
  explicit nulls, as in sfapex. An insert of such a record that sends a null
  `RecordTypeId` now fails as it does in sfapex.
- **Test code can assign a `@TestVisible` property with a private setter by
  its bare name.** An inner class of a test class extending the declaring
  class failed to compile with "Variable is not visible" when it assigned
  the property by name or through `this`.
- **`Schema.RecordType.SObjectType` is the `SobjectType` field token.** As
  `RecordType.SObjectType` is, so assigning it to a `Schema.SObjectType`
  variable now fails to compile, and it evaluates to the field token.
- **A relationship name shared by a parent and a child relationship reads as
  the child list.** When a lookup's relationship name is also the name of a
  child relationship of the same object, such as a self-lookup `Parent__c`
  with child relationship `Parent`, `record.Parent__r` returned the parent
  record. As in sfapex, it is now the child list, while
  `record.Parent__r.Name` still reads the parent. A query that selects a path
  through the parent relationship and a subquery on the child relationship
  of the same name fails with "duplicate field selected".
- **Inner classes take precedence over top-level types of the same name.**
  When an inner class and a top-level interface share a name, `new
  Shared(...)` in the declaring class, a class nested in it, or a subclass
  failed with "Type cannot be constructed", and a catch clause naming the
  inner exception caught the top-level class. An inner exception class that
  extends an inner class of a superclass failed with "Exception class must
  extend another Exception class". All of these now compile and run as in
  sfapex.
- **Class declaration rules apply to source loaded into a namespace.** With
  `--default-namespace` or `path@ns`, a class with a name longer than 40
  characters, a method named like a DML keyword, and other declarations that
  Salesforce rejects compiled. They now fail as they do without a namespace.
- **Feature parameter files with a package value root element load.** A
  `.featureParameterBoolean`, `.featureParameterInteger` or
  `.featureParameterDate` file whose root element is `<PackageBooleanValue>`,
  `<PackageIntegerValue>` or `<PackageDateValue>` was skipped, and
  `FeatureManagement.checkPackageBooleanValue` raised `NoDataFoundException`.
  A feature parameter file that cannot be read now fails the run unless
  `--skip-errors` is given.
- **`aer server --package` loads custom metadata FieldDefinition values.** A
  package whose custom metadata type has a FieldDefinition field controlled
  by an EntityDefinition field made the server exit with "FieldDefinition
  relationship value Name: names no entity". The server also enables the
  `MiddleName` and `Suffix` fields when the loaded source or packages use
  them, as `aer test` does.
- **`Math.floor(Double)` returns a Double and `Long.intValue()` truncates to
  32 bits.** Passing `Math.floor` of a Double to a Double parameter failed to
  compile, and `2147483648L.intValue()` returned 2147483648 instead of
  -2147483648.
- **Object construction, `String.length()` and JSON parsing are faster.**
  Creating many instances of a class, testing a long string's length in a
  loop, and deserializing large single-line JSON take less time.

## v1.6.10 — 2026-11-13

- **Case-sensitive unique text fields match by exact case in SOQL.** A
  unique text field with `caseSensitive` set can hold values that differ only
  in case, and a query filtering on one of them also returned the records
  holding the other spellings. `=`, `!=`, `IN`, `NOT IN`, `LIKE` and
  `NOT LIKE` on such a field now compare by exact case, including through
  parent relationships and in child subqueries, and `COUNT_DISTINCT` counts
  the spellings separately. `<`, `>`, `<=` and `>=` order values without
  regard to case and then put the lowercase spelling first, as in sfapex.
  `GROUP BY` still puts the spellings in one group. A text formula field that
  is only a reference to such a field compares the same way.
- **`GROUP BY CUBE` returns subtotal rows.** A `CUBE` query ran as a plain
  `GROUP BY` and returned no subtotals. Without an `ORDER BY`, the rows of a
  `ROLLUP` or `CUBE` query now come back in the order sfapex returns them:
  for one field, the grand total and then the groups in ascending order; for
  a `ROLLUP` of several fields, each subtotal after the groups it totals; and
  for a `CUBE` of several fields, the grand total, the groups, and then each
  set of subtotals.
- **Three invalid queries are refused.** A semi-join whose inner query
  selects from the outer query's object, a SOSL query returning an object
  that does not support search, and a `ROLLUP` or `CUBE` of more than three
  fields now fail as in sfapex: with a compile error for a query written in
  Apex, and with a `QueryException` for a dynamic one.
- **Custom objects with search enabled describe as searchable.** The
  `enableSearch` setting of a custom object in source format was ignored, so
  `DescribeSObjectResult.isSearchable()` returned false for it.
- **`Database.countQuery` and `Database.countQueryWithBinds` count one query
  row.** As in sfapex, a `COUNT()` query uses one query row however many
  records it counts. An inline `[SELECT COUNT() ...]` did, but these two
  methods did not, so `Limits.getQueryRows()` was one short for each call.
- **Flow Date formulas that add days to a Datetime work.** A Date formula
  such as `7 + {!dt}`, `DATETIMEVALUE({!$Record.Name}) + 7`, or an `IF`,
  `CASE` or `BLANKVALUE` choosing a Datetime, either failed the whole test
  run with a compile error or failed when the flow ran. These now hold the
  Datetime's GMT date. A Date formula, Assignment or Create Records element
  that reads a null Datetime gives null instead of throwing a
  `NullPointerException`, and a division such as `12/24` keeps its fraction
  of a day instead of dividing as Integers.
- **Lead converted fields and `Case.ClosedDate` are writeable with Set Audit
  Fields upon Record Creation.** A test that set `ConvertedDate`,
  `ConvertedAccountId`, `ConvertedContactId` or `ConvertedOpportunityId` on a
  Lead, or `ClosedDate` on a Case, failed to compile with "Field is not
  writeable" whatever the org's settings. When the source's
  `Security.settings` turns on `enableAuditFieldsInactiveOwner`, these fields
  can now be set in a constructor, an assignment or `put()`, and a case
  inserted in a closed status keeps the `ClosedDate` it was given. Without a
  `Security.settings` file, the error includes a tip naming the setting.
- **Inserts with a future `CreatedDate` or an invalid Lead `ConvertedDate`
  are rejected.** As in sfapex, an insert that supplies a `CreatedDate` later
  than the time of the insert fails with `FIELD_INTEGRITY_EXCEPTION`
  "Create Date(...) in the future.", and a Lead insert whose `ConvertedDate`
  is before its `CreatedDate` or in the future fails with "Converted
  Date(...) before Create Date(...)." or "Converted Date(...) in the
  future.".
- **Site guest users get only the object access their profile grants.**
  `Schema.SObjectType.Document.isAccessible()` returned true for a site's
  guest user whose profile grants no access to `Document`, and guest users
  could read other objects their profile does not grant. A custom metadata
  type described as accessible to every user; a Standard User or guest user
  now reads one only through a permission set whose
  `customMetadataTypeAccesses` grants it. A `.site` file passed to `aer test`
  as its own path was skipped, so a run on named files had no `Site` row.
- **`\Q...\E` quotes inside an inline flag group are read as Java reads
  them.** `Pattern.compile('(?\Qx\E)a')` and `Pattern.compile('(?\Q\E)a')`
  raised "Unknown inline modifier near index 2". As in Java, the quotes are
  replaced by their text before the pattern is parsed, so these read as
  `(?x)a` and `(?)a`. The index in an "Unknown inline modifier" or "Illegal
  repetition" message counts characters in the pattern without its quotes,
  as Java does.
- **Large test runs use less memory and evaluate formulas faster.** A formula
  field that reads only its own record's stored fields is not evaluated again
  for a record holding the same values, the parent records that formula
  fields read load faster, and a workflow rule's criteria formula is
  evaluated once per record instead of twice.

## v1.6.9 — 2026-11-12

- **A `Database.QueryLocator` can be iterated as an `Iterable`.** Calling
  `iterator()` on a locator held in an `Iterable<Object>` or
  `Iterable<SObject>` variable, or looping over a locator with an enhanced
  `for` loop, stopped the run with an Internal Salesforce Error that Apex
  could not catch. As in sfapex, each of these now iterates the rows of the
  query.
- **A catch clause naming a packaged nested exception catches it.** A
  `catch (ns.Outer.Inner e)` clause did not match the package's exception, and
  the exception fell through to `catch (Exception e)`, in source loaded with
  `--default-namespace`, in `aer exec`, and in `aer server`.
- **`String.hashCode()` works on long concatenated strings.** On a long string
  built by concatenation it failed with an error Apex could not catch; it now
  returns the hash. On a null string it throws `System.NullPointerException`.
- **Long concatenated strings and DML saves are faster.** `substring` and
  other `String` methods no longer copy a long string built by concatenation
  on each call, so a loop over a string of millions of characters runs in a
  fraction of the time it took. Inserts and updates no longer compute formula
  fields that nothing reads during the save.

## v1.6.8 — 2026-11-12

- **SOQL field paths more than five levels from the root object are
  refused.** A query such as `Account.Parent.Parent.Parent.Parent.Parent.Name`
  from Contact ran without an error. As in sfapex, it now fails with "cannot
  query foreign key relationships more than 5 levels away from the root
  SObject": a `QueryException` for dynamic SOQL and a compile error for inline
  SOQL. Levels are counted from the object of the outermost query, so a child
  subquery starts one level down, and a last relationship that reaches User is
  not counted.
- **`Database.getQueryLocator` checks user mode access when it creates the
  locator.** A user-mode locator over an object or field the running user
  cannot read was created, and the access failure surfaced only when the
  query ran. As in sfapex, `getQueryLocator` and `getQueryLocatorWithBinds`
  now throw the `QueryException` that `Database.query` raises, whether user
  mode comes from the `AccessLevel` argument or `WITH USER_MODE`. When the
  query has a bind, `getQueryLocatorWithBinds` reports the first bind as
  "Variable does not exist", as sfapex does.
- **`Database.executeBatch` is refused from future methods and from batch
  `start()` and `execute()`.** The batch was queued from any context. As in
  sfapex, these three contexts now throw a catchable `System.AsyncException`:
  "Database.executeBatch cannot be called from a batch start, batch execute,
  or future method." A batch's `finish()` can still start another batch.
- **`Formula.builder()` rejects formulas over 3,900 characters.** `build()`
  accepted them, and a formula of 16,384 characters or more stopped the run
  with an error Apex could not catch. `build()` now throws
  `FormulaValidationException` "Formula is too long (3,901 characters).
  Maximum length is 3,900 characters". `withFormula()` throws
  `IllegalArgumentException` "Formula text cannot be null or empty" for null
  and `''`, and `build()` reports a formula of only spaces as "Syntax error.
  Found 'end of formula'", as in sfapex.
- **Picklist comparisons in formulas built on Apex classes ignore case.** A
  formula built with `Formula.builder().withType()` on an Apex class compared
  `TEXT(record.Picklist__c) = "literal"` with case; it now ignores case, as it
  does for a formula built on an SObject. `build()` also accepts a reference
  to a member the context class inherits from its parent class, which it had
  reported as a field that does not exist.
- **Formula fields evaluate faster.** Repeated evaluations of the same
  formula field no longer repeat the lookups of its parsed form and of the
  relationships it reads, which shortens test runs in orgs that evaluate
  formula fields many times.

## v1.6.7 — 2026-11-12

- **Batch classes with an `Iterable<Object>` execute parameter compile.** A
  `Database.Batchable<Object>` class whose `execute` method takes
  `Iterable<Object>` failed with "must implement the method: void
  Database.Batchable<Object>.execute(Database.BatchableContext,
  List<Object>)" since 1.4.50. As in sfapex, a method taking
  `Iterable<Object>`, `Iterable<String>` or `Iterable<SObject>` now implements
  an interface method taking a `List` or `Set` that converts to it.
- **A `Database.QueryLocator` converts to `Iterable<Object>`.** A ternary
  whose branches were a `QueryLocator` returned by a method and an
  `Iterable<Object>` failed to compile with "Incompatible types in ternary
  operator" since 1.4.50, and casting a `QueryLocator` to `Iterable<Object>`
  threw "Invalid conversion from runtime type Database.QueryLocator to
  System.Iterable". Both work as in sfapex, a `QueryLocator` assigns to
  an `Iterable<Object>` variable, and `instanceof Iterable<Object>` and
  `instanceof Iterable<SObject>` are true for one.
- **Platform cache values put in `@TestSetup` are available to each test
  method.** aer emptied the Org and Session caches before each test method,
  so `Cache.Org.get` and `Cache.Session.get` returned null for a key the
  setup had put. Each test method now starts with the values the setup left
  in the cache, and a change one test method makes to a cached value does not
  reach the next.
- **`DAY_ONLY` in an aggregate query returns a Date.** A `DAY_ONLY(...)`
  column, including `DAY_ONLY(convertTimezone(...))`, held a String such as
  `2025-11-21 00:00:00` in the `AggregateResult`.
- **`Database.delete` errors name the missing record's Id.** Deleting a
  record, or a list of records, whose Id names no record raised a
  `DmlException` without "with id <record id>". As in sfapex, the Id is
  now omitted only when the row was passed to `Database.delete` as an Id.
- **Users without Modify All Data can delete permission set assignments.**
  Deleting a `PermissionSetAssignment` inside `System.runAs` as a Standard
  User failed with `INSUFFICIENT_ACCESS_OR_READONLY`. sfapex lets such a
  user delete their own assignments and other users'.
- **`AppDefinition` returns the apps the running user can see.** The object
  had no rows. A query now returns a row for each custom app granted to the
  user through a permission set's or the profile's `applicationVisibilities`,
  with the `DurableId` that `UserAppInfo.AppDefinitionId` names, and with
  `UiType`, `NavType` and the form factor flags of the app's metadata.
- **The `x` flag of an inline flag group allows whitespace and comments in
  the group.** `Pattern.compile('(?x )a')` and `Pattern.compile('(?x#c\n)a')`
  raised "Unknown inline modifier near index 2". As in Java, the whitespace
  and comments after `x` are skipped, and `(?x:...)` and `(?-x)` end the
  flag. A `(?#...)` comment group raises "Unknown inline modifier", as in
  Java.
- **Large test runs use less memory and do less repeated work.** Test VMs
  share the org's permission set, layout, Lightning page and application
  metadata instead of each holding a copy. Repeated `getInstance` calls on a
  hierarchy custom setting and repeated reads of `Organization`,
  `CurrencyType` and custom metadata no longer query the database each time.

## v1.6.6 — 2026-11-12

- **Visualforce markup is parsed as Salesforce parses it.** aer read pages,
  components and email templates with an HTML5 parser, which decoded entity
  references, lowercased names and rebuilt the element tree, so markup
  Salesforce rejects loaded and markup it accepts rendered differently. A
  page, component or Visualforce email template that Salesforce does not save
  now fails at load, and on `EmailTemplate` insert, with the `VF_COMPILE_ERROR`
  or `FIELD_INTEGRITY_EXCEPTION` message the org gives.
- **Visualforce pages render the markup Salesforce writes.** Components without
  an `id` get `j_idN` client ids in document order, a repeat's row index
  follows the repeat's id, every control is named by its client id, and an
  input's `id` is written only when the page sets one. `apex:pageMessage` and
  `apex:pageMessages` (grouped by severity), `apex:pageBlockTable` and
  `apex:dataTable` rows with their `dataRow`, parity, `first` and `last`
  classes, `apex:selectList`, `apex:selectRadio`, `apex:selectCheckboxes`,
  `apex:tabPanel`, `apex:variable`, `apex:composition`, `apex:actionStatus`,
  `apex:actionSupport`, `apex:actionPoller`, `apex:commandLink`,
  `apex:iframe`, `apex:remoteObjects`, the `site:` components and
  `apex:outputText` MessageFormat patterns render as in Salesforce. In
  `aer server`, `apex:detail`, `apex:relatedList`, `apex:enhancedList` and
  `chatter:feed` render the server's record views.
- **A page's custom controller is constructed when the page first reads it.**
  A form's view state is written after the whole page has rendered.
  `ApexPages.addMessage`, `addMessages`, `hasMessages` and `getMessages` raise
  the uncatchable `System.FinalException` outside a test and outside a
  Visualforce request.
- **`StandardController.save()` and `delete()` report DML failures as page
  messages.** A `DmlException` escaped from both. As in sfapex, they now
  add an `ERROR` page message for each DML error and return null, so a page
  whose save or delete fails renders again with the error instead of failing
  the request. Page messages from one request no longer appear on the next.
- **Visualforce email templates hide fields the running user cannot read.** As
  in sfapex, such a field renders empty in the body, in a component
  attribute, inside `BLANKVALUE`, and in the subject and attachment file name.
- **Visualforce email templates support more of Salesforce's behavior.**
  `messaging:attachment` adds an `EmailFileAttachment` to the email, a bare
  custom field name resolves in the executing namespace, and a `relatedTo`
  child relationship can be iterated. Inserting an `EmailTemplate` whose
  `DeveloperName` another template has fails with `DUPLICATE_DEVELOPER_NAME`,
  and outside a test `EmailTemplate` DML is setup DML, so mixing it with other
  DML fails with `MIXED_DML_OPERATION`. An email template `-meta.xml` file that
  does not parse fails the load; it was reported only with `--verbose`.
- **A permission set or profile cannot grant field permissions on a required
  field.** Salesforce rejects `fieldPermissions` naming a required field, such
  as a master-detail field, with "You cannot deploy to a required field:
  Obj.Field". `aer test`, `aer exec` and `aer server` now fail the load on such
  an entry, and remove it under `--skip-errors`. `aer package mock` recorded
  every checkbox as required; it no longer does, and a package mocked by an
  earlier version is read with its checkboxes not required.
- **`STRING_TOO_LONG` messages match sfapex's.** The message ends with the
  field's API name in brackets and names the failing record's row and, on
  update, its Id. When a record has several values that are too long, the
  first field in describe order is reported.
- **Restricted dependent picklists reject values unavailable for the
  controlling value.** aer accepted every combination. DML that writes a
  dependent value the field does not make available for the controlling value
  now fails with `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST` and `bad value for
  restricted picklist field: <value>`. A blank controlling value makes no
  value available. On update the check runs only when the dependent value
  changes, so an update that changes only the controlling value saves. Each
  value of a multi-select dependent picklist is checked, a checkbox controls
  its dependent values as checked or unchecked, and an unrestricted dependent
  picklist accepts any value.
- **Dependent picklist values containing XML entities match record values.**
  A dependent value or controlling value written in metadata as
  `This &amp; That` was compared with the entity in place, so the
  dependency never matched a record holding `This & That`.
- **SOQL `FORMAT()` renders dates, datetimes and numbers in the running
  user's locale.** `FORMAT()` returned the en_US form in every locale; it now
  returns what `format()` returns, such as `02.01.2024` and `1.234.567,5` for
  `de_DE` and `2/1/2567` for `th_TH`. `FORMAT()` works in a child relationship
  subquery. `FORMAT()` in a `WHERE` clause raises the uncatchable
  `System.UnexpectedException` "formatting is only supported in the SELECT
  list", and in `ORDER BY` a `QueryException` with that message.
- **`System.schedule` requires a fire time after the current time.** When a
  cron expression's first time is the current second, the job fires at the
  expression's next time, and an expression with no later time raises
  `AsyncException` "Based on configured schedule, the given trigger will never
  fire." Under `--faketime`, the schedule is computed from the current fake
  time; it used the fake clock's start time, so a monthly job scheduled at
  12:00:00 on the first of the month fired that day instead of a month later.
- **Feature parameter values set in `@TestSetup` persist into each test
  method.** A value set with `FeatureManagement.setPackageBooleanValue`,
  `setPackageDateValue` or `setPackageIntegerValue` in `@TestSetup` was reset
  to the parameter's metadata value before each test method.
- **Tests can catch exceptions thrown by install handlers and sandbox
  scripts.** `Test.testInstall`, `Test.testUninstall` and
  `Test.testSandboxPostCopyScript` wrapped the handler's exception, so no
  catch clause matched and the test failed with "failed to invoke onInstall".
  The handler's exception is now rethrown unchanged.
- **Dynamic Visualforce components work with `instanceof` and casts.** A
  `Component.*` value was not an instance of its own type,
  `ApexPages.Component` or `Object`, and casting one held as `Object` to
  `ApexPages.Component` failed. Assigning a `Component.*` value to an
  `ApexPages.Component` variable failed to compile.
- **Methods can be called on an element of a `DescribeSObjectResult` array.**
  `results[0].getSObjectType()` on a `Schema.DescribeSObjectResult[]` failed
  with "invalid index result type".
- **`Limits.getQueries()` counts only the executing namespace's queries.** It
  returned the sum across the subscriber and every package namespace, so a
  subscriber test that inserted a record whose package trigger ran 5 queries
  read 5 instead of 0.
- **`Math.min` and `Math.max` return a Decimal when either argument is a
  Decimal.** They returned a Double unless both arguments were Decimals, so
  `Math.max(0, 0.01).setScale(2)` failed with "method not found:
  Double.setScale" and `Math.max(5, 0.01)` printed `5.0` instead of `5`.

## v1.6.5 — 2026-11-10

- **A null String or Id sorts before non-null values in `<`, `<=`, `>` and
  `>=`.** These operators returned false whenever either operand was null.
  sfapex does that only for numbers, Dates and Datetimes. A null String
  or Id is less than every non-null String or Id, so `s < '025-000'` with a
  null `s` is true, and two null String or Id operands are equal, so `<=` and
  `>=` are true and `<` and `>` are false.
- **Aggregates of a parent's number, currency and percent fields return
  numbers.** `MIN` and `MAX` of a field reached through a relationship
  (`MAX(Opportunity__r.Amount)`) returned a value that could not be cast to
  `Decimal` ("Invalid conversion from runtime type Object to Decimal"), and
  `SUM` and `AVG` returned 0. They now return the field's values in `SELECT`,
  `HAVING` and `ORDER BY`. In a multi-currency org, a parent's currency field
  is converted at the rate of the parent record's currency.
- **A parent's formula field reads null for a record with no parent.** A
  query that selected or filtered on a parent's formula evaluated it with
  blank fields when the lookup was empty, so a formula that treats blanks as
  zero returned a value that aggregates counted and filters matched. As in
  sfapex, it is now null: `AVG` skips the record, `= 1` does not match it
  and `!= 100` does. `= NULL` on a parent's formula does not match such a
  record either, as in Salesforce.
- **`NOT (field = value)` matches records whose field is null.** A query
  dropped these records. It now returns them, as sfapex does, for a field
  of the queried object, a parent's field and a parent's formula field.

## v1.6.4 — 2026-11-09

- **`XmlStreamReader` delivers the events sfapex delivers.** A
  `hasNext()` loop stopped before the root element's `END_ELEMENT`, and the
  reader had no `END_DOCUMENT` event. The XML declaration and the white space
  outside the root element arrived as `PROCESSING_INSTRUCTION` and
  `CHARACTERS` events, which sfapex does not deliver. Now `END_DOCUMENT`
  follows the root element, and on it `hasNext()` returns false, `next()`
  returns null and `nextTag()` raises "No Such Element". Text is split into
  separate `CHARACTERS` events at entity and character references and at line
  endings as Salesforce splits it, unless coalescing is on, and CDATA arrives
  as `CHARACTERS`. `getPrefix()` returns the prefix each element was written
  with, a namespace declaration applies only within its element, and
  `setNamespaceAware(false)` is honored. Entities and attribute types declared
  in an internal DTD are read.
- **`XmlStreamReader` raises sfapex's errors.** Malformed XML raises
  `XmlException` with the message and position sfapex reports, and so do
  an external DTD, a recursive entity and too many entity expansions. Calling
  an accessor on an event it does not apply to raises the Illegal State
  `XmlException`, an error in the XML declaration is raised by the first
  `next()` rather than the constructor, and `getLocation()` returns
  `Line: L Column: C`. Constructing a reader from a concatenated string failed
  with an error Apex could not catch; it now works.
- **`NamespacePrefix` is set on `Folder`, `Report` and `Dashboard` rows.**
  Under `--default-namespace`, and for folders, reports and dashboards from a
  package, a query of `NamespacePrefix` returned null. It now returns the
  namespace. A package folder and a subscriber folder with the same developer
  name are two `Folder` rows, as in a subscriber org with the package
  installed.
- **Test runs on macOS and Windows limit their memory use.** aer read
  available memory and its own memory use only on Linux. On macOS and Windows
  a test run started a VM for every CPU and kept every database in memory
  however little memory was free. It now sizes the run to the available
  memory as it does on Linux.
- **`aer test` removes temporary databases left by earlier runs.** A run that
  was killed, or an interrupted run on Windows, left its databases in the
  temp directory. Each `aer test` now removes the directories of aer
  processes that are no longer running.

## v1.6.3 — 2026-11-09

- **`any`, `cast`, `exception`, `object`, `rollback`, and `sort` are reserved
  names.** A constructor parameter, local, field, parameter, or type with one
  of these names compiled. It now fails with "Identifier name is reserved:
  exception", as it does in sfapex. These remain legal method names.
- **Coverage counts constructors that only call `super(...)`.** The
  declaration line of a constructor whose only statement is `super(...)` was
  counted only when the parent class was abstract and the class had protected
  concrete methods. It is now counted for every such constructor, whatever its
  access modifier or its parent's, and is covered when the constructor runs, so
  a class's executable and covered line totals match Salesforce's.
- **Per-test `ApexCodeCoverage` rows from `aer server` list lines as
  Salesforce does.** For each test method, Salesforce's row lists the lines the
  method ran and also the declaration line of every method and constructor that
  an earlier test method of the same test class ran, with test methods ordered
  by name, uppercase first. A test method that ran no lines of a class still
  gets a row for it carrying those declaration lines. The server's rows listed
  only the lines each test method ran.

## v1.6.2 — 2026-11-07

- **Datetime ordering comparisons include milliseconds.** The `<`, `>`, `<=`,
  and `>=` operators compared two Datetimes to the whole second, so a queried
  `23:59:59.000` compared equal to an in-memory `23:59:59.999`, and a check of
  a stored value against an end-of-day bound found it outside the range. They
  now compare milliseconds, as sfapex does.
- **Inline SOQL rejects unknown fields.** A static query that names a field
  the object does not have, such as `SELECT PersonNope FROM Account`, compiled
  unless the name ended in `__c` or `__pc`. It now fails to compile with the
  message sfapex gives. Paths through a polymorphic name relationship
  (`Task.What.Name`, `Task.Who.Name`, `Lead.Owner.Name`) resolve against the
  fields every such record has, `SetupOwner.Type` on a hierarchy custom
  setting resolves, and the fields of a share or history object named in a
  `FROM` clause (`Log__Share`) resolve.
- **A for-each loop over `database.query` is checked in any case.** A loop
  over `database.query(...)` or `database.queryWithBinds(...)` written in
  lowercase with a specific SObject loop variable compiled. It now fails with
  "Invalid loop variable type expected SObject was Account", as it does when
  written `Database.query`.
- **Large record-triggered flows convert quickly.** A flow whose decision
  outcomes rejoin at a loop, which Flow Builder's auto-layout produces after a
  decision that precedes a loop, had the loop and every element after it
  written out once per path through the decisions, so a flow with a dozen such
  decisions took many seconds and hundreds of megabytes to load. Text
  templates that reference another template or formula more than once
  expanded the same way. Each element and template is now converted once.
- **Faster startup for orgs with many field permissions.** Loading the
  `FieldPermissions` rows of permission sets that grant access to many fields
  takes a fraction of the time it did.

## v1.6.1 — 2026-11-06

- **Report custom summary formulas evaluate conditions and functions.** A
  custom summary formula could use only arithmetic, summary references,
  `PARENTGROUPVAL`, and `PREVGROUPVAL`. A comparison operator failed with
  "unexpected character", an unknown function evaluated to 0, and evaluation
  errors were dropped, so a formula such as
  `IF(AND(Amount:SUM > 0, ...), ..., NULL)` left its aggregate empty. Custom
  summary formulas now support the comparison operators, `&&`, `||`, `^`,
  `TRUE`, `FALSE`, `NULL`, and `IF`, `AND`, `OR`, `NOT`, `CASE`, `ISBLANK`,
  `ISNULL`, `BLANKVALUE`, `NULLVALUE`, `ABS`, `CEILING`, `FLOOR`, `ROUND`,
  `MOD`, `MAX`, `MIN`, `SQRT`, `EXP`, `LN`, and `LOG`. As in Salesforce, `^`
  applies after `*` and `/`, a `NULL` result has no value and the label `-`,
  and a division or `MOD` by zero has no value and the label `#Error!`. An
  unknown function, a non-Boolean condition, a Boolean result, and `&` are
  rejected with the messages the deploy gives.
- **Reports Salesforce refuses to deploy are rejected.** A report with more
  than five custom summary formulas, or one that lists a grouping field among
  its columns, now fails to load, as it fails to deploy.
- **`ACCOUNT_NAME` on an Opportunity report is the account's name.** The
  `ACCOUNT_NAME`, `CONTACT_NAME`, `OPPORTUNITY_NAME`, `CAMPAIGN_NAME`, and
  `LEAD_NAME` columns read the record's own Name on the report's base object
  and the related record's Name on other report types. `ACCOUNT_NAME` on the
  Opportunity report type read the opportunity's name, so a filter on it
  matched nothing.
- **Summary reports attach detail rows only at the lowest grouping level.**
  In the fact maps of `Reports.ReportResults` and the REST report results, the
  grand total and higher grouping levels no longer carry detail rows.

## v1.6.0 — 2026-11-06

### New capabilities

- **The server serves a Lightning frontend, a screen flow runner, and
  Visualforce pages.** `/lightning` renders record pages, list views, the home
  page, and dashboards from the org's FlexiPages, layouts, and reports;
  `/flow/{FlowApiName}` runs a screen flow and `/dev/flows` lists the org's
  flows; `/apex/{PageName}` renders a Visualforce page and `/dev/visualforce`
  lists the org's pages. The landing page links all three, and flow-type quick
  actions, FlexiPage flow components, and Visualforce tabs open from the record
  page. A FlexiPage component or Visualforce tag aer does not implement renders
  a placeholder naming it and its attributes, so a page shows both what it
  contains and what is missing from it. Each route requires a session and
  redirects a browser without one through the OAuth authorize flow.
- **Visualforce pages render their markup.** `apex:form` renders the `form`
  element it produces, `apex:image` renders an `img` with the attributes the
  tag carries, `apex:slds` links the Lightning Design System stylesheet the
  server vendors, `apex:outputText` writes and escapes its value, and
  `apex:inputField` renders the control the bound field's type calls for.
  A lookup shows the name of the record it points at with the id in a companion
  hidden control, and a field the record cannot write renders as text. Bindings
  may name a field dynamically (`record[fieldName]`, where the bracket is any
  expression), `$Resource.Name` resolves to the static resource URL,
  `$Label.NAME` and `$Label[expression]` read a custom label in the executing
  namespace, and the branching and boolean functions (`IF`, `AND`, `OR`, `NOT`)
  are evaluated by the page. A binding that names no field, a field the object
  does not have, a missing `value` attribute, and an unknown label or resource
  are render errors.
- **Submitting a Visualforce form runs the action its command button names.**
- **Visualforce custom components render.**
- **Lead conversion is available outside Apex.** The VM exposes `ConvertLead`,
  which backs both the standard `convertLead` invocable action and a Convert
  screen on the Lightning record page. The screen offers the account, contact,
  and opportunity the conversion creates with the field values each keeps, and
  Lead Settings configure it.
- **Standard record page actions run.** Change Owner
  (`/lightning/r/<Object>/<Id>/changeowner`) prefills the current owner and
  searches users and, on objects with queues, the object's queues. Change Record
  Type (`/lightning/r/<Object>/<Id>/changerecordtype`) lists the record types the
  running user's profile can see, offering a business account only business types
  and a person account only person types, and reopens the edit form with the
  chosen type's layout and picklist values. View Account Hierarchy and View
  Contact Hierarchy (`/lightning/r/<Object>/<Id>/hierarchy`) walk the record's
  self-lookup to the topmost record and render a tree table. Send Email
  (`/lightning/r/<Object>/<Id>/email`) opens a composer whose To is prefilled
  from the record's email address and whose From offers the org-wide addresses
  alongside the running user; sending delivers through the same sender
  `Messaging.sendEmail` uses, so `--allow-email` decides between SMTP delivery
  and a logged, discarded message, and writes an `EmailMessage` through the DML
  pipeline. An action's button is disabled on an object it does not apply to.
- **Global quick actions and the standard Chatter post action run on record
  pages.**
- **FlexiPage components rendered on record and home pages.**
  `runtime_sales_pathassistant:pathAssistant` renders the object's sales path as
  an SLDS path with the current stage's key fields and guidance, and an update
  button that advances the record. `record_flexipage:dynamicHighlights` titles
  the record header from its `primaryField` facet, supplies the key-field strip
  from `secondaryFields` (including cross-object paths), and drives the header
  actions from `actionNames` and `numVisibleActions`. `forceChatter:publisher`
  renders a post composer that creates a `FeedItem`.
  `runtime_sales_activities:todayTaskContainer` and `home:eventContainer` render
  Today's Tasks and Today's Events cards, and the `NEWS` context of
  `forceChatter:exposedFeed` renders the running user's What I Follow feed from
  `EntitySubscription`, `CollaborationGroupMember`, and their own profile.
  `console:relatedRecord` renders the current record when App Builder points its
  lookup field at the record's own Id.
- **A Potential Duplicates card with a merge wizard.** The
  `runtime_sales_merge:mergeCandidatesPreviewCard` component runs the record's
  active duplicate rules and lists the matched records; View Duplicates opens a
  merge wizard that compares up to three same-object records field by field,
  picks which value the survivor keeps and which record is the principal, and
  merges. A new VM entry point, `MergeRecords`, drives the same pipeline as the
  Apex `merge` statement and `Database.merge` for callers that are not executing
  Apex. `aer server` now loads duplicate and matching rules from its source
  paths, so `Datacloud.FindDuplicates` and duplicate-rule enforcement work under
  the server and not only in `test` and `exec` runs.
- **Record forms create related records, offer state and country picklists, and
  show errors under the fields they name.** A lookup's typeahead offers
  `+ New <Object>` when the target is createable, opening the target's create
  form in a modal at any depth and filling the lookup with the created record.
  Address State and Country render as their `StateCode` and `CountryCode`
  picklists when State and Country Picklists are enabled, the state select
  filtered by the country select, and the VM derives the text half from the
  submitted code. A polymorphic lookup renders a target-object picker ahead of
  its search input, so an owner field can select a user or a queue, a `WhoId` a
  contact or a lead, and a `WhatId` any object that supports activity tracking. A
  create form seeds `OwnerId` with the running user and preselects each
  picklist's default. A save error whose field list names inputs on the form
  renders under each of those fields with the SLDS error state and scrolls the
  first into view. Compound name fields expand into their components, so a
  person account and a new Contact in a person-accounts org render First Name
  and Last Name inputs and keep them on save.
- **The screen flow runner renders screen components and connects embedded LWC
  outputs.** `flowruntime:toggle` renders an SLDS toggle switch and stores
  `{value: <Boolean>}` so `{!Toggle.value}` resolves; `flowruntime:address`
  renders per-part inputs whose submitted parts store as a map so
  `{!Address.city}` resolves, erroring as required only when every part is blank;
  `flowruntime:message` renders a themed SLDS notification with merge fields
  interpolated; `flowruntime:lookup` searches the object its field references,
  taking the search box's placeholder from that object's plural label, and its
  `recordId` input preselects a record. An embedded custom LWC component's
  `FlowAttributeChangeEvent`s reach the flow: a component with
  `storeOutputAutomatically` exposes its attributes under the field name, and
  explicit `outputParameters` assign each attribute to its target reference. A
  screen evaluates display text, visibility rules, and defaults against the
  components' current values, the flow's active stages render as an SLDS path or
  progress dots, a Create Records element stores the created record's Id under
  the element's name, and finishing a flow launched from a quick action returns
  to the record.
- **Task and Event field history is recorded in `ActivityFieldHistory`.**
  Salesforce keeps activity field history in the `ActivityFieldHistory` big
  object reached through `ActivityId` rather than in a `<Object>History` object.
  The schema now defines it with the `ActivityFieldHistories` child relationship
  on `Task` and `Event`, and updating a tracked field writes a row with
  `FieldName` qualified by the object and using a lookup's relationship name
  (`Task.Subject`, `Task.Owner`), the field's internal `DataType`, `Operation`
  "update", `ChangedDate` at second precision, and the values in the `DataType`'s
  typed column pair. Lookups store 15-character ids as text, checkboxes store
  "0"/"1" text, and long text areas store no values and report `IsDataAvailable`
  false. Tracking is gated on the field's `trackHistory` alone. No row is written
  for the record's creation or for changes to `Task.ActivityDate`,
  `Task.IsReminderSet`, and `Event.StartDateTime`, matching Salesforce. The
  `runtime_sales_activities:activityRecordFieldHistory` component renders the
  list.
- **`SET OPTIONS` resolves field name conflicts between a package and its
  subscriber.** A managed package and its subscriber can define custom fields
  with the same API name, and package code had no way to name the subscriber's:
  an unqualified `Age__c` bound the package's `ns__Age__c`. Salesforce API 68.0
  addresses this with a `SET OPTIONS` clause naming a `Database.QueryOptions` bind
  variable, and aer now accepts it in dynamic and inline SOQL alike.
  `Database.QueryOptions` is built through `Database.QueryOptions.builder()`,
  which returns `Database.QueryOptionsBuilder`; the builder chains and carries
  `dataspace`, `explicitNamespace`, and `honorEmptyStrings`. With
  `explicitNamespace`, an unqualified custom name in a field path resolves only
  to the name as authored, so package code reading `Age__c` gets the subscriber's
  field while its own stays reachable as `ns__Age__c`; a parent relationship
  within a field path follows the same rule.
- **`FORMULA()` is supported in a `WHERE` clause.** A class below API version
  68.0 fails to compile when it uses `FORMULA()` there, as Salesforce rejects the
  Beta feature below that version, and the type error is followed by a tip naming
  the class and the version to raise it to.
- **Dependency checking reports picklist values the source does not define as
  active.**
- **`--watch` deploys changed metadata and applies a rebuilt package.** Metadata
  file changes are now detected alongside Apex and LWC changes and applied
  through the metadata deployment pipeline, so the schema merges and storage
  migrates exactly as a deploy would; deleted files are skipped, since
  deployments do not delete metadata. A rebuilt package file is applied the way
  an upgrade applies on the platform: the new version's schema merges into the
  running org, its Apex and components replace the old ones, and the records
  already stored are untouched. Nothing is removed, and a deleted package file is
  reported rather than uninstalled. The page header shows an indicator while a
  deployment is applying and becomes a reload prompt when one completes after the
  page rendered; the status arrives over a server-sent-event stream, with one tab
  per browser holding the stream and relaying to the others.
- **Packages carry their Lightning web components.** `aer package create` stores
  the authored bundles from a source tree, `aer package mock` stores a stub per
  `LightningComponentBundle` (as a subscriber org hides a managed component's
  source the way it hides Apex bodies), and `aer package unpack` writes them back
  out. A server writes each loaded package's bundles out for LWC discovery and
  registers them under the specifier subscriber code imports them by
  (`<namespace>/<bundle>`). A subscriber component that extends a packaged one
  and declares no template of its own now renders the packaged component's
  template and inherits its `@api` properties.
- **A page assignment screen explains how a record's or the home page's page was
  chosen.** `/lightning/r/{Object}/{Id}/pageassignment` and
  `/lightning/page/home/pageassignment`, linked from the render report's page
  name, list every assignment that could name a page, in the order they are
  consulted, with the app, profile, record type, and form factor each carries,
  and say of each whether it was used, skipped and why, or never reached. Two
  further sections on the record screen name where the highlights panel's key
  fields come from and where the action buttons come from. The record and home
  pages render from the same functions the screens report. Record, home, and
  dashboard pages carry a render report in the footer bar naming the page that
  rendered them, the component outcome counts, and the render time.
- **Dashboards run their components' reports as the authenticated user.** The
  `analytics/dashboards/<idOrDevName>` endpoint ran a `SpecifiedUser`
  dashboard's reports as the running user its metadata names, who frequently
  does not exist in a local database; it and the dashboard page both run them as
  the authenticated user, and the new `--use-dashboard-running-user` server flag
  asks for the metadata's running user instead. The dashboard page names the
  user its components ran as, and a permission failure inside a component names
  that same user.
- **Dashboard components render tables and charts from their metadata.** A
  `FlexTable` component draws a header of the report's grouping and aggregate
  labels, one row per first-level grouping with the named aggregates
  (`RowCount`, summary formula names, `a!Field` and `s!Field`) formatted to the
  component's precision, and a Total row for aggregate columns that show one. A
  component charts the grouping level its `groupingColumn` names, collapsing the
  down dimension onto that level and recomputing the aggregates of values that
  repeat under different parents. A funnel divides a fixed trapezoid by height in
  proportion to each stage's share of the total, funnels, donuts and series
  charts carry a legend headed with the grouping's label, and a component with
  `useReportChart` renders the source report's own chart. Every component's
  header links to the report behind it.
- **The "Leads with converted lead information" report type runs.** A report
  whose type is `OpportunityLead` failed with "sObject type 'OpportunityLead' is
  not supported". It now runs on `Lead`, reading its opportunity and contact
  columns through `ConvertedOpportunity` and `ConvertedContact`, including custom
  fields addressed through a converted record. Column, grouping, and aggregate
  labels come from the report type's own metadata rather than from the fields
  they read.
- **Report address line columns are derived.** The `ADDRESS1_LINE1` through
  `ADDRESS2_LINE3` tokens, with any base or relationship prefix, are computed
  from the street field the matching `ADDRESS<n>_STREET` token resolves to,
  criteria on them are row filters, and the label follows the street field.
- **The Reports and Dashboards tabs show a nested folder's full path.** Each
  segment takes its name from the folder metadata, which is read in both source
  and metadata format, the latter being a `Folder-meta.xml` file beside the
  folder's directory.
- **The app launcher lists the org's apps and tabs.**
- **Platform cache rejects a qualified reference to a partition that does not
  exist.** aer created one on demand. Reads and writes through the org and
  session caches now validate the reference against the `PlatformCachePartition`
  records and report the platform's messages. A partition belonging to the org is
  addressable both as `local.name` and through the org's own namespace, and the
  two spellings reach one store. A `.cachePartition` file passed to `aer test` is
  loaded rather than skipped, so a run given files instead of a directory has its
  partitions.
- **Visualforce pages render `<apex:sectionHeader>`, `<apex:outputLink>`,
  `<apex:include>`, and `<apex:actionFunction>`.** An included page runs its own
  controller and its action. An action function defines the JavaScript function
  the page's script calls; calling it submits the form the tag sits in and runs
  the action the postback names, writing each `<apex:param>` to the member its
  `assignTo` names first.
- **A generated SOAP stub calls a real endpoint outside a test.**
  `WebServiceCallout.invoke` dispatched to a registered `WebServiceMock` and
  threw the test-context error without one. It now serializes the request from
  the type information the generated classes carry, sends it the way an
  `HttpRequest` is sent, and binds the response element back into the generated
  response class. A fault becomes a `CalloutException` carrying what it said.
- **The Metadata API binding answers `listMetadata`, `createMetadata`,
  `updateMetadata`, and `upsertMetadata`.** The four share one table of metadata
  types that `describeMetadata` now reports as well, and a write is applied
  through the same path a metadata deploy takes.
- **Remote site settings and external credentials deploy.** Both are
  configuration rather than queryable records, so they were never read from the
  metadata and a deployment carrying them dropped them. A remote site setting is
  read from the `.remoteSite` file the Metadata API stores it in, and a
  deployment carrying only these counts as content, so the setting that permits
  a callout takes effect when it is deployed.
- **The Apex heap limits are the Winter '27 values, and `--heap-limit` sets
  them.** A synchronous transaction gets 10 MB and an asynchronous one 25 MB, up
  from 6 MB and 12 MB, so `Limits.getLimitHeapSize()` and the point a run aborts
  both follow the current limits. `--heap-limit <synchronous>[/<asynchronous>]`,
  in MB, on `aer test`, `aer exec`, and `aer server` restores the older pair with
  `--heap-limit 6/12`, matching an org with "Enforce the Summer '26 Apex heap
  limit" selected; giving only the synchronous value keeps the default
  asynchronous limit.
- **`aer cache` documents its environment variables and reports what a prune
  would remove.** The command's help now gives `AER_CACHE_DIR`,
  `AER_DISABLE_CACHE`, `AER_CACHE_MAX_AGE`, `AER_CACHE_MAX_BYTES`, and
  `AER_CACHE_GC_INTERVAL` with each one's default, its accepted values, and which
  cache root it applies to, and states that an unparseable or non-positive value
  falls back to the default and that the LSP index cache follows
  `XDG_CACHE_HOME`. `aer cache info -v` adds the age cutoff in effect and then
  each stale entry with its size, how long it has gone unused, and whether the
  age limit or `AER_CACHE_MAX_BYTES` is what would evict it, listing at most 20
  entries under `-v` and every entry under `-vv`.
- **A Lightning page's hidden items can be revealed from the render report.** A
  field, component, or tab whose visibility rule failed was left out of the page
  entirely, so nothing showed what the page defines but does not display for the
  current record and user. Each now renders in its place inside a hidden wrapper
  naming the component and the rule that hid it, with every criterion spelled out
  and combined by the rule's boolean filter, and the render report on record and
  home pages counts them and offers a checkbox that reveals them. A hidden field
  keeps its grid column so the fields beside it stay aligned, and a hidden tab
  keeps its place in the tabset without ever becoming the default tab. The choice
  is remembered between visits.
- **The standard Chatter tab renders the user's feeds.** An application listing
  the `standard-Feed` tab showed a "Feed" tab linking to
  `/lightning/o/Feed/list`, which failed with `Object "Feed" not found` because
  no such object exists. `standard-Feed` is the Chatter tab: it is now labeled
  "Chatter", carries the feed icon, and opens `/lightning/page/chatter`, which
  renders a publisher posting to the running user's own feed and a selector,
  chosen with `?feed=`, switching between What I Follow, To Me, and Company
  Highlights. `/lightning/o/Feed/list` and `/lightning/o/Feed/home` redirect
  there. `standard-Chatter`, the token a Lightning application uses for the same
  tab, resolves the same way, and `/lightning/o/Chatter/list` and
  `/lightning/o/Chatter/home` redirect there too.
- **The highlights panel renders where the Lightning page places it.** The panel
  components were treated as a no-op and the record page always drew the header
  at the top, so a panel placed inside a `flexipage:tab` left that tab empty.
  `force:highlightsPanel`, `forcegenerated:highlightsPanel`, and
  `record_flexipage:dynamicHighlights` now render at the position the page gives
  them, and the record page draws the header at the top only when no Lightning
  page applies or the page places no panel.
- **`flexipage:blankSpace` renders as an empty field row.** It was drawn as a
  "Component not supported yet" card taller than a field row, pushing the fields
  in its column out of alignment with those in the neighbouring column. Inside a
  field section it is now a field row with an empty label and value in the same
  grid as the fields around it; outside one it is an empty gap.
- **Create, edit, and clone forms follow the Lightning record page's Dynamic
  Forms.** When the Lightning record page assigned to the record places field
  sections, the form is built from the page: its regions in order, tabs and
  other containers descended, one column per `flexipage:column`, blank spaces
  kept, and each field's `uiBehavior` applied. The page's visibility rules are
  evaluated once, when the form opens, against the saved record and the running
  user, so a hidden tab's sections, a hidden section, and a hidden field are
  not shown. The render report's "show" checkbox reveals each one in its place,
  disabled and labelled with the component and rule that hid it; nothing
  entered in a revealed field is saved, and a default field value for a hidden
  field still reaches the new record. A page without field sections keeps the
  page layout. Each form carries a render report naming the page or layout it
  was built from, the record type, a New override the form stands in for, and
  the fields rendered as inputs, as read-only text, and omitted. Submitting
  with a required lookup empty shows "Complete this field." beneath it, and the
  record type prompt keeps the parameters a related list's New passes, so a
  contact created from an account keeps the account.
- **The Object Manager lists an object's list views, each with a page
  describing it.** A List Views section below Record Types links each view to
  `ObjectManager/<Object>/ListViews/<DeveloperName>/view`, which shows the
  view's scope, order, filter logic, filters, and columns with a link that
  renders it. The list page carries a render report naming the view shown, the
  object's list view count, the records shown, the page number, and the stored
  filters the query could not apply.
  A view's filters resolve the legacy field tokens: `WON`, `ACTIVE`, `UNREAD`,
  `PRIVATE`, and `TASK` name `IsWon`, `IsActive`, `IsUnreadByOwner`,
  `IsPrivate`, and `IsTask`; `URL`, `PHONE2`, and `CAMPAIGN_TYPE` name
  `Website`, `Fax`, and `Type`; `CREATEDBY_USER` and `UPDATEDBY_USER` name the
  creating and last-modifying user's name; and `OBJECT_ID`, which a filter on
  the Record ID column stores, names `Id`. Each resolves only when the field
  exists on the object. A numeric value with a thousands separator, such as
  `1,000`, is one number, and a value that is not a number is reported by
  field name. A view whose filter logic names a filter it does not have, such
  as `1 AND 2 AND 6` on a view with five filters, renders with the missing
  filter treated as satisfied and a warning above the table naming the logic,
  the number, and the view's filter count.
- **Visualforce quick actions run in a frame at their page's own `/apex/`
  address**, with the record id and the action's configured height, so the
  page's stylesheets, scripts, and form stay inside the frame; a classic
  record URL the page navigates to becomes the record's Lightning route.
  `URLFOR` is evaluated, taking a file path inside a static resource archive
  and turning an `[name=value]` inputs map into the query string.
  `apex:outputLabel`, `apex:inputText` (bound to a controller property, an
  Apex object member, or an SObject field, with the submitted text converted
  to the member's type), `apex:actionStatus`, and `apex:outputPanel` render.
  Elements are named by the ids of the components containing them
  (`page:form:panel`), with a generated `j_idN` for a component without an id,
  so a page's script finds them, and only void HTML elements self-close.
- **The Sharing Hierarchy standard button opens on record pages.** A layout's
  `RecordShareHierarchy` button opens
  `/lightning/r/<Object>/<Id>/sharinghierarchy`, listing the record's owner
  first and then the active users in each role above the owner's, nearest role
  first, each linked to the user record with its role and reason; a
  queue-owned record lists the queue alone. The button is left out, like
  Sharing, on objects whose sharing model allows no manual sharing, and the
  page assignment screen reports why.
- **The standard File and Link Chatter actions post on record pages.**
  `FeedItem.ContentPost` uploads its file as a `ContentVersion` on the record
  and posts a `ContentPost` naming it, rendered in the feed as a download link,
  and `FeedItem.LinkPost` posts a `LinkPost` with the link name as its title.
  Poll and Question are not implemented.
- **`LightningWebComponent` quick actions run on record pages.** A screen
  action embeds the component with `recordId` and `objectApiName`, and its
  `CloseActionScreenEvent` returns to the record. A headless action mounts the
  component hidden and calls its `invoke()` once, so a reload from the
  component does not run the action again. `ShowToastEvent`s from an embedded
  component appear as toasts on the record page. An action whose component the
  LWC runtime does not serve is disabled.
- **The Object Manager shows Data Cloud object kinds and field attributes.**
  Data Lake (`__dll`) and Data Model (`__dlm`) objects are labelled Custom
  (Data Lake) and Custom (Data Model), and each field in an object's field
  list links to a field detail page listing the field's properties, including
  its Data Cloud attributes and picklist values.
- **The render report offers the object's other Lightning record pages.** The
  report's page entry is a select listing every Lightning record page the org
  defines for the object, the assigned outcome first, each labelled with the
  apps, profiles, record types, and form factors assigned to it or
  "unassigned". Choosing one reloads the record with a `flexipage` query
  parameter naming the page; a page the object does not define is a 404.
- **Flow approval processes and orchestrations run.** A flow whose
  `processType` is `ApprovalWorkflow` or `Orchestrator` starts an orchestration
  run when a record save meets its entry criteria, or when
  `Flow.Interview.createInterview` starts an autolaunched one. The run inserts
  a `FlowOrchestrationInstance` (and an `ApprovalSubmission` for an approval
  process), enters the first stage, runs its background steps' autolaunched
  flows inside the save, and waits at an approval or interactive step with a
  `FlowOrchestrationWorkItem` (plus an `ApprovalWorkItem` for an approval step)
  assigned to the resolved user, group, or queue. Stage and step runs are
  recorded as `FlowOrchestrationStageInstance` and
  `FlowOrchestrationStepInstance` rows, and a run that faults fails the save
  with `CANNOT_EXECUTE_FLOW_TRIGGER`. The `reviewApprovalWorkItem`,
  `overrideApprovalWorkItem`, `reassignApprovalWorkItem`,
  `recallApprovalSubmission`, and `cancelApprovalSubmission` standard actions
  work as flow action elements and through
  `Invocable.Action.createStandardAction`, each recorded as an
  `ApprovalSubmissionDetail`. A run continues after a review at
  `Test.stopTest()` in a test and after the execution commits otherwise, until
  the submission is Approved or Rejected; a recall runs the recall path, and a
  cancel runs nothing. While an approval step with `shouldLock` is in progress,
  `Approval.isLocked` reports the record locked and an update fails with
  `ENTITY_IS_LOCKED` unless the user has Modify All Data or is the step's
  assignee and the step has `canAssigneeEdit`. `aer exec` and the server write
  `FlowOrchestrationLog` rows; a test writes none. The start times of runs,
  stages, and steps, a work item's `ReviewedDate`, and the log entries'
  timestamps follow `--faketime`. Such a flow previously
  converted to a generated class that failed with "Method does not exist:
  do_Recall". A scheduled flow whose scheduled path targets an element aer does
  not convert now fails its conversion naming the element.
- **Orchestration work items can be completed from the server.**
  `/dev/workitems` lists the session user's open work items. An interactive
  step's work item runs the step's screen flow with the step's inputs and
  completes the step with the flow's outputs, an approval work item offers
  Approve and Reject, and a record page's
  `interaction_orchestrator:workGuide` component renders the record's open work
  item. A flow deployed through the Metadata API is registered like one loaded
  from source.
- **The Submit for Approval standard button runs on record pages.** The
  layout's Submit button is labelled "Submit for Approval" and opens
  `/lightning/r/<Object>/<Id>/submitforapproval`, a dialog with the submitter's
  comments and, when the step the record enters takes a manually chosen
  approver, a required Next Approver user lookup. A record no active process
  accepts, or one already in a process, shows that failure instead of the form.
  The Process Approvals REST resource,
  `POST /services/data/vXX.X/process/approvals`, accepts `actionType` `Submit`
  and returns results shaped like `Approval.ProcessResult`; `Approve`, `Reject`,
  and `Removed` are reported as unsupported.
- **Setup has an Anonymous Apex console with a debugger.**
  `/lightning/setup/AnonymousApex/home` runs the block in its editor on Execute
  or Ctrl+Enter and shows the compile problem with its line and column, the
  exception with its stack trace and the log written before it, or the debug
  log of a block that succeeded. The `apex` query parameter seeds the editor.
  With the Debug checkbox set, the block stops at its first statement and the
  page shows the source with the current line marked, the call stack, the
  scopes and their variables, and the log as it is written, with Continue, Step
  Over, Step In, Step Out, and Stop. Clicking a line number toggles a
  breakpoint, which is placed on the next line the debugger can stop on, and an
  Open box shows a workspace class or trigger by name so a breakpoint can be
  set in it before the block runs. Batch, queueable, and future jobs the block
  enqueues run inside the debug session, so breakpoints in them are reached;
  `aer exec --debug` runs a block's jobs before the session ends as well. The
  source is highlighted with the language server's semantic tokens. While the
  block is stopped, the Evaluate field evaluates an expression in the frame
  selected in the call stack and lists each result above the earlier ones,
  expanding a list, map, or object like a variable; Up and Down recall earlier
  expressions. A debug session ends after 15 minutes.
- **Setup has an Apex Jobs page.** `/lightning/setup/AsyncApexJobs/home` lists
  every async job with its status, type, class, times, and errors, kept current
  as jobs run, with Pause and Resume for the async worker, Run for a queued job
  while the worker is paused, and Debug, which opens the Anonymous Apex console
  on that job. `/dev/jobs` links each queued job to the console as well. The
  list shows each job's node, batches, and records, and Purge finished jobs
  deletes the finished ones. Each job has a page with its fields and child
  jobs, and a `BatchApexWorker` job's page lists each scope it ran with its
  node, times, records, and error.
- **Setup has query, record count, email template, and validation rule pages,
  and lists the server's options.** `/dev/query` and
  `/lightning/setup/QueryEditor/home` are a SOQL editor that renders the
  records as a grid whose columns follow the `SELECT` clause: a parent
  relationship as `Owner.Name`, a subquery as a nested grid, and an unaliased
  aggregate under its function text; a checkbox routes the query through the
  Tooling API. `/dev/data` and `/lightning/setup/RecordCounts/home` list the
  objects holding records with their counts, each linked to the query editor.
  `/lightning/setup/CommunicationTemplatesEmail/home` lists every
  `EmailTemplate`, each linked to a page showing its attributes and bodies.
  `ObjectManager/<Object>/ValidationRules/<Name>/view`, linked from the
  object's rule list, shows a rule's formatted error condition formula, error
  message, description, and where the error appears. Setup Home's Server
  Options table gives each `aer server` option in effect with the flag that
  sets it, omitting options left at their defaults and never printing the
  password, a session token, or a certificate's key.
- **The Tooling API serves Apex symbols, and `aer doc` shows standard library
  documentation.** `GET /services/data/vXX.0/tooling/symbols` reports Apex type
  metadata as a `typeStubs` array. The required `category` parameter selects
  `builtin` (the standard library), `database` (the org's authored Apex), or
  `dynamic` (the triggers and classes generated from record-triggered flows),
  and `namespace` and `name` filter the result. The standard library now
  carries the documentation from Salesforce's apex-language-support project on
  1853 types, which the endpoint reports and `aer doc` prints for classes,
  interfaces, enums, and methods. `aer doc` also lists a class's fields, and a
  trailing name segment resolves to a field when no method matches, so
  `aer doc ConnectApi.Comment.body` reports that field's type and
  documentation.
- **Reports shipped in a package run, as do custom-entity report types that join
  a child object.** A report or custom report type in a `.pkg` or in a source
  directory loaded with `@ns` is merged into the org with every custom name it
  references qualified by the package namespace: the report type, columns,
  filters, groupings, sort and chart columns, bucket sources, cross filters,
  aggregates, and the column references inside summary and row-level formulas.
  The report's developer name stays as authored, which is how dashboards and
  report charts name it. In an "A with B" custom-entity report type, the
  `CHILD_NAME` token and the other `CHILD_*` tokens resolve as columns of the
  joined child, and a lookup join hosted on the joined child resolves its
  `FK_*` columns through the child. The Reports API names an
  `FK_$Target.Field` column `FK_Target.Field`, and runtime filters accept
  either spelling.
- **Console applications render.** A `CustomApplication` with `navType`
  `Console` renders an item switcher dropdown of its navigation items in place
  of the tab bar and a workspace tab strip: records open as workspace tabs, or
  as subtabs of the parent a `workspaceConfig` mapping's `fieldName` names, with
  close buttons. The app's `UtilityBar` FlexiPage is docked at the bottom of the
  page, and `console:history` lists the session's recent records. A namespaced
  application's tab references take the namespace, so they resolve to its
  `CustomTab` records.
- **Aura components run in the browser.** An Aura component's markup,
  controller, helper, and renderer run in the page, which re-renders when
  `component.set` changes an attribute. The runtime evaluates Aura expressions,
  binds attributes both ways, renders `aura:if`, `aura:iteration`, facets, and
  inherited components, runs the init, change, render, and destroy handlers,
  fires component and application events, calls `aura:method`s, and supports
  `$A.createComponent` and the `$Label`, `$Resource`, `$Browser`, and `$Locale`
  providers. The `lightning:` and `ui:` base components render, including
  inputs with validation, datatable, tree, tabs, the record forms, and
  `force:recordData`. An Aura component is served wherever Salesforce serves
  one: a FlexiPage component, an Aura tab, a utility bar item, a quick action
  (receiving `recordId` and `sObjectName`), a New, View, or Edit action
  override, `/lightning/cmp/c__Name` for a component implementing
  `lightning:isUrlAddressable`, and `/c/Name.app` for an application. `.pkg`
  packages carry Aura bundles, served under the package's namespace. An
  `AuraHandledException` reports the message it was given.
- **Components showing the same record refresh each other.** A Lightning web
  component announcing a record change with `notifyRecordUpdateAvailable` or a
  `RefreshEvent`, or an Aura component firing `force:refreshView`, makes the
  other components on the page re-read the record, and the record page's
  related lists reload.
- **Visualforce renders page blocks and PDFs, and escapes merge fields.**
  `apex:pageBlock`, `apex:pageBlockButtons`, `apex:pageBlockSection`,
  `apex:pageBlockSectionItem`, `apex:outputField`, `apex:inputTextarea`,
  `apex:panelGrid`, and `apex:panelGroup` render with the standard and
  Lightning stylesheets; an output field shows a lookup, URL, or email as a
  link, a picklist value by its label, and a date or number in the running
  user's locale. A page with `renderAs="pdf"`, `PageReference.getContent()`,
  and `getContentAsPDF()` produce a PDF through
  [`ufo`](https://github.com/octoberswimmer/ufo), a separate program
  implementing the Flying Saucer renderer Salesforce uses, found through
  `AER_UFO_PATH`, beside the aer executable, or on `PATH`.  Save, quicksave,
  cancel, edit, delete, and view run on the standard controller when the page's
  controller and extensions do not define them, and a command button's
  `oncomplete` handler runs.
- **Setup has Apex Classes and Apex Triggers pages.**
  `/lightning/setup/ApexClasses/home` lists every Apex class with its name,
  namespace prefix, API version, and size without comments, and each class's
  page shows its attributes, source file, and highlighted body. Run, on a test
  class and each test method, runs the test and reports the result; Debug opens
  the Anonymous Apex console on the test, running its `@TestSetup` and rolling
  back its data when it finishes; and Execute, on a static method, opens the
  console on a call to it. An object's Object Manager page lists its triggers
  with the events each fires on, each linked to a page showing its body.
- **Auto-response rules, escalation rules, and entitlement processes run on
  Case saves.** aer reads `autoResponseRules`, `escalationRules`,
  `entitlementProcesses`, and `milestoneTypes` metadata. An insert with
  `EmailHeader.triggerAutoResponseEmail` set runs the active auto-response rule
  after assignment rules, recording a completed email Task and, for a Case, a
  sent `EmailMessage`. An escalation rule entry with static business hours sets
  the case's business hours. A case saved with an entitlement whose process is
  active gets `SlaStartDate`, `MilestoneStatus`, and a `CaseMilestone` for each
  milestone whose criteria it meets, with its target computed within the case's
  business hours; a milestone completes when its `CompletionDate` is not in the
  future, and `StopStartDate` follows `IsStopped`. A new case gets the org's
  default business hours. `SlaProcess` and `MilestoneType` records are created
  from the metadata.
- **`aer test --sandbox-post-copy <Class>` runs a `SandboxPostCopy` class before
  the tests.** The class runs once as the default user, outside a test, so its
  DML commits, and the async jobs it enqueues run before the first test. The
  flag implies `--sandbox`, and a class that does not exist or does not
  implement `SandboxPostCopy` fails.
- **`aer test --debug` and `aer exec --debug` debug in the browser.** Run from
  a terminal, both start an `aer server` on the command's sources on a free
  local port, print its address, and open the Anonymous Apex console in the
  default browser, already signed in; the server runs until Ctrl+C.
  `aer exec --debug` opens the console on the code with the Debug box checked.
  `aer test --debug` opens it on the one test class or test method that `-f`,
  `--skip`, `--for`, `--critical`, and `--filter-path` select, and reports any
  other selection as an error listing the selected methods; `--suite` and
  `--integration-tests` are rejected. The commands no longer write
  `.vscode/launch.json` or `settings.json`, install a VS Code extension, or
  open VS Code. When an editor launches aer as its debug adapter, with stdin a
  pipe, aer still speaks the Debug Adapter Protocol over stdin and stdout.
- **Setup has Platform Events, Change Data Capture, and Event Manager pages.**
  `/lightning/setup/EventObjects/home` lists the org's custom platform events
  with their publish behavior, each linked to its Object Manager page.
  `/lightning/setup/CdcObjectEnablement/home` lists the objects whose change
  events the org exposes, with each event's channel; none is shown as
  selected, since aer does not publish change events for record changes.
  `/lightning/setup/EventManager/home` lists the Real-Time Event Monitoring
  event types.
- **FlexiPages label the components that run the org's own code.** A card
  holding a custom Lightning web component, an Aura component, or a screen
  flow ends with a caption naming the kind (LWC, Aura, Flow) and the component
  or flow. Pointing at the card darkens the caption, and pointing at the
  caption outlines the card. A modal opened by an embedded component is
  centered in the visible part of the page, and a link without a target opens
  in the page rather than inside the component.
- **More Lightning base components render in the LWC preview and on pages.**
  `lightning-vertical-navigation` with its section, item, item-icon,
  item-badge, and overflow components, `lightning-button-icon-stateful`, and
  `lightning-formatted-rich-text` render. `lwc:inner-html` sets the element's
  sanitized markup. `lightning-datatable` renders `button` and `button-icon`
  columns, which fire `rowaction`, and a long value scrolls inside the table
  instead of widening its column and the page.
- **The metadata explorer shows reports and report types.** `/dev/explorer`
  lists reports, custom report types, and standard report types with their
  columns, filters, joins, and sections, and links each report to the fields
  it reads in its detail columns, groupings, filters, cross filters, bucket
  sources, and row-level formulas. A report type Salesforce
  generates from object names, such as `CustomEntityCustomEntity$A__c$B__c`,
  is named by its base object and the relationships it joins through. The
  explorer's call graph now includes calls made from property accessors,
  field initializers, static and instance blocks, and triggers, attributes
  calls to overloaded methods and same-named classes in different namespaces
  correctly, and is the same on every run.
- **`aer test --cluster` runs test classes on other machines.** `aer cluster
  agent` joins a cluster of machines that share a key made with `aer cluster
  keygen` and passed as `AER_CLUSTER_KEY`. `aer test --cluster` hands test
  classes to the agents it finds through mDNS on the local network segment or
  through `--cluster-join` addresses, and `aer cluster members` lists them.
  Each agent receives the program the starting machine loaded, so it does not
  parse, type check, or build a schema; results, `--json`, `--junit`, and
  `--coverage` output come from the starting machine as in a local run. A
  class whose node fails or disconnects runs on another node. Agents listen on
  one port, 7951 by default (`--work-port`). An agent runs jobs only from a
  machine running the same aer release, unless it was started with
  `--allow-upgrade`, which downloads the starting machine's release from
  GitHub and keeps it for later jobs. The starting machine needs a valid
  license; agents need none. `--watch`, `--debug`, `--db`, `--profile`,
  `--trace`, and `--integration-tests` cannot be combined with `--cluster`.
- **`aer server --cluster` serves API requests and runs async Apex on several
  machines.** With a PostgreSQL `--db`, the server sends its loaded program
  and schema to the cluster's agents, which run REST record and query
  requests, `executeAnonymous`, Apex REST, and Partner and Enterprise SOAP
  calls against the same database, on whichever node has the fewest requests
  running per CPU. Logins, deploys, streaming, and the development pages run
  on the server. A deploy, package upgrade, or `--watch` reload pauses the
  agents while the database changes and then sends them the new program.
  Queued async Apex and Bulk API batches run on every node, each job once. A
  batch job's records run as `BatchApexWorker` jobs of up to 10,000 records,
  in scopes of the batch size that each commit in their own transaction, as
  in Salesforce; the worker jobs of a batch that is not `Database.Stateful`
  run at the same time, and a worker job whose node stops resumes at its next
  scope on another node. Setup Home lists the cluster's members, each agent's
  worker state and request counts, and the reason an agent runs no worker. An
  agent started with `--no-server-jobs` takes only test jobs.
- **Concurrent `aer test` runs on one machine divide its CPUs.** Each run
  started one worker per CPU regardless of other aer runs, so two runs on a
  28-CPU machine ran 56 workers. Runs now register with each other and split
  the machine's CPUs among them; when a run ends, the others use its CPUs
  within a second. A cluster agent's jobs take part, limited by the agent's
  `--cpus`. `-vv` prints each change of a run's worker count, and
  `AER_HOST_SHARE=off` makes a run use all of its workers regardless of other
  runs.
- **`aer test` exits with code 2 when the source does not compile.** A parse
  error, a semantic error such as a duplicate class name, an invalid `@IsTest`
  annotation, or a type error stops the run before any test executes and now
  exits with 2, so a CI job can tell it from failing tests. Failing tests and
  other errors, such as an invalid flag or a missing directory, still exit
  with 1.
- **`--path` adds source directories to `aer test`, `aer server`, and
  `aer package create`.** The repeatable flag takes the same values as a
  positional source path, including an `@namespace` suffix, so
  `aer test force-app --path .aer/metadata` loads the same source as
  `aer test force-app .aer/metadata`, and it can be set in `.aerrc` for a
  directory every run needs. In every command, including `aer exec`, an
  `.aerrc` `--path` stays loaded when the command line also gives `--path`, a
  source path given more than once is loaded once, and the directory part of
  a `dir@ns` value in `.aerrc` is resolved against the file's directory.
- **`aer deduce` queries relationships between code and metadata.** The
  command evaluates a Mangle (Datalog) program over facts about the Apex code
  and metadata in a source tree and prints the facts it derives; `aer deduce
  --help-examples` lists example programs, and the server's `/dev/deduce` page
  runs programs from the browser. The facts include the modifiers of classes,
  methods, fields, properties, and property accessors; the local variables a
  method declares and reads; the API version of each class and trigger; the
  methods that contain a `System.runAs` block; the fields that inline SOQL,
  flow elements, and page layouts read or place; calls made on an element of a
  returned list; the implementations of abstract methods; and the records
  created, updated, upserted, deleted, undeleted, and merged by DML statements
  and by the `Database` DML methods, including DML on the list a method
  returns (`insert accounts();`).
- **Setup has Bulk Data Load Jobs pages, and Bulk API 1.0 supports PK chunking
  and serial jobs.** `/lightning/setup/AsyncApiJobStatus/home` lists the Bulk
  API 1.0 and 2.0 jobs with their state, batches, record counts, nodes, and
  creator, and Purge finished jobs deletes the finished ones with their
  batches and results. Each job's page shows its Job Details and Status, an
  Abort Job button while aborting would stop work, and its batches with the
  node that ran each and View Request and View Response links. A Bulk API 1.0
  query job created with `Sforce-Enable-PKChunking` (`TRUE`, `chunkSize`,
  `startRow`) splits each batch into a batch per range of Ids and marks the
  original `NotProcessed`, as Salesforce does; the `parent` option is refused.
  A job created with `concurrencyMode` `Serial` runs its batches one at a
  time. Bulk API 1.0 adds the `queryAll` operation and serves a batch's
  request at `.../batch/{batchId}/request`, and Bulk API 2.0 divides an ingest
  job's data into batches of up to 10,000 records.
- **The REST query resource returns large results in batches, and `queryAll`
  is available.** A result larger than the batch size (2,000 records by
  default, or 200 to 2,000 set with `Sforce-Query-Options: batchSize=`)
  returns `done: false` and a `nextRecordsUrl` naming a query locator.
  Subquery child records count toward a batch, and a child record set too
  large for one is cut and given a locator of its own, as Salesforce does. A
  locator is readable only by the user who opened it and is deleted after 15
  minutes without use or when that user opens an eleventh; an unknown,
  expired, or out-of-range locator returns `INVALID_QUERY_LOCATOR`. `queryAll`
  returns deleted records and deleted child records. `ALL ROWS` in either
  resource's query, and a request with no query, return `MALFORMED_QUERY`.
  The query editor has a Load more button.
- **The Tooling API `apexCompileResults` resource reports Apex that does not
  compile.** `POST /tooling/apexCompileResults` type checks the program and
  returns each class, interface, and trigger with an error, with its namespace
  and each problem's line, column, and message, and rejects a malformed
  request with the errors Salesforce returns. Tooling queries of `ApexClass`
  and `ApexTrigger` report `IsValid` false for a class or trigger that does
  not compile.
- **Custom button URLs evaluate their merge fields as formulas.** A URL custom
  button's merge fields are evaluated as formulas running as the requesting
  user: record fields, `{!Id}`, `$Api` (including `{!API.Session_ID}` and the
  SOAP endpoint URLs), `$User`, `$Profile`, `$UserRole`, `$Organization`,
  `$Setup`, `$Label`, `$CustomMetadata`, `$Permission`, and `$System`. A
  `$Setup` field reads the running user's effective hierarchy setting row.
  Each value is form-encoded in the button's `encodingKey` character set, as
  Salesforce does, so a `URLENCODE()` result is encoded a second time. A merge
  field naming something that does not exist shows an error instead of
  navigating.
- **`URLENCODE()` is supported.** Visualforce email templates and
  `Formula.builder()` formulas encode the text as UTF-8 with a space as `+`,
  as Salesforce does, although the documentation says `%20`. A formula field
  that uses `URLENCODE()` is rejected with the platform's message.
- **An org that defines no applications gets the standard apps.** The app
  menu offers Sales (the Lightning app, first), Service, Marketing CRM
  Classic, and Salesforce Chatter with their standard tabs, leaving out a tab
  whose object the schema does not define. An org with custom tabs keeps the
  All Tabs app ahead of them. The `standard-Event` tab is labeled Calendar and
  the `standard-OtherUserProfile` tab People, listing users, as in
  Salesforce.
- **Nonprofit Cloud objects are available.** The Fundraising, Grantmaking,
  Program Management, Volunteer Management, Group Membership, Outcome
  Management, and Record Rollup objects are defined, with their key prefixes,
  picklists, auto-number formats, `CurrencyIsoCode` in a multi-currency org,
  and the Share, History, Feed, and ChangeEvent objects Salesforce gives them.
  Referencing one of the objects or one of the fields Nonprofit Cloud adds to
  a standard object, or loading Nonprofit Cloud metadata, turns the feature on.
  An object or field is visible only to code saved at or after the API version
  that introduced it, and `Benefit.BenefitFrequency` and
  `BenefitAssignment.BenefitFrequency`, which Salesforce removed after 56.0,
  are visible to code saved at the versions that had them. Apex DML on the
  setup objects (`FundraisingConfig`, `FieldMappingConfig`, the record
  aggregation objects, `ParticipantRole`, `AffinityScoreDefinition`) is
  rejected, as in sfapex.
- **Nonprofit Cloud records are saved with the rules and values Salesforce
  applies.** Inserts and updates enforce the platform's validations, in
  sfapex's order and with its messages: gift transaction status changes,
  locks, due and completion dates, refunds, and designation percentages;
  overlapping commitment schedules; benefit assignments, program enrollments,
  care plans, complaints, tributes, outreach summaries, applications, party
  relationships, and FlexCard (`OmniUiCard`) names, versions, and keys.
  `GiftTransaction` maintains `RefundedAmount`, `CurrentAmount`, and the
  `IsPaid`/`IsFullyRefunded` flags, `GiftCommitment` maintains its paid total,
  payment count, last paid date, and written-off amount at the point in the
  save where Salesforce recalculates them, and `GiftBatch`, `ProgramCohort`,
  `JobPositionShift`, and `BudgetCategoryValue` keep their totals and counts.
  Deletes follow the objects' restrict and cascade rules. With Compliant Data
  Sharing on, a Grantmaking participant record gives its user or participant
  group a `CompliantDataSharing` share on the parent at the participant role's
  access level.
- **The Nonprofit Cloud standard invocable actions run.** The fundraising
  actions (`closeGiftCommitment`, `processGiftCommitment`,
  `pauseGiftCommitmentSchedule`, `resumeGiftCommitmentSchedule`,
  `manageRcrGiftCmtSchd`, `manageCustomGiftCmtSchds`,
  `manageGiftTrxnDesignations`, `manageGiftDefaultDesignations`), the gift
  entry actions (`processGiftEntries`, `updateProcessedGiftEntries`), and
  `runRecordAggrBatchProcDef` run from `Invocable.Action`, from flows, and
  from record-triggered flows, with the results and errors sfapex
  returns. A failed action in a flow follows the flow's fault connector, or
  fails the triggering save with `CANNOT_EXECUTE_FLOW_TRIGGER`.
- **The server serves the Nonprofit Cloud Connect REST API.** The Fundraising
  resources create gifts and commitments (matching donors with the active
  duplicate rules and resolving `externalId` references), edit commitments,
  record payment updates, and report projected, past, due, and default
  designation data. The Group Membership resources create and merge household
  and group accounts and report their fields and related records. The Program
  Management resources enroll participants, preview and generate benefit
  schedule sessions, and record disbursements, and
  `/connect/careplan/care-plans/{id}/tasks` serves care plan tasks. The record
  aggregation resources generate the Data Processing Engine definition, run
  the rollups, and return the results. `/actions/standard` lists the
  implemented standard actions, returns each one's describe, and runs them.
- **Nonprofit Cloud metadata is loaded.** `FundraisingConfig`,
  `RecordAggregationDefinition`, `ParticipantRole`, `AffinityScoreDefinition`,
  and `GiftEntryGridTemplate` files are loaded as records tests can query
  (`GiftEntryGridTemplate` through the Tooling API), and the Grantmaking and
  Compliant Data Sharing permission sets and licenses can be assigned in tests.
- **`aer check` lists the dependencies a source tree is missing.** The command
  replaces the separate `aer-check` program and takes its flags, with
  `--default-namespace` in place of `--namespace` and a `--path` flag that
  reads `.aerrc` paths as `aer test` does. It reports missing components by
  Metadata API type, writes a `package.xml`, fetches the missing components,
  and exits with status 2 when dependencies remain. `--references` lists the
  files that reference each component, including the permission sets and
  profiles that name a missing custom permission. It also reports Data Cloud
  objects, custom relationships, the outer class of a missing inner class,
  missing superclasses and interfaces, unknown fields in SObject constructor
  arguments, package objects and fields named by lookups, lookup filters, and
  flows, a record-triggered flow's `$Record` references, and custom metadata
  records retrieved in Metadata API format whose type is not defined. The
  errors `aer test` stops on end with a tip pointing at `aer check`.
- **An Event's start and end dates stay consistent.** An Event keeps
  `ActivityDateTime` and `StartDateTime` equal, moving the start moves
  `EndDateTime`, and an all-day event runs from midnight GMT of its first day.
- **Call centers, navigation menus, and survey flows create their records.**
  `callCenters/` files are stored as `CallCenter` records, visible to tests
  without `SeeAllData`. `navigationMenus/` files are stored as a
  `NavigationLinkSet` with its `NavigationMenuItem` rows under the site's
  `Network`, and a menu naming a network, object, or list view the source does
  not define is reported as a deploy reports it. A menu item may name the
  standard `Report` and `Dashboard` list views every org has (`AllReports`,
  `CreatedByMe`, `PrivateReports`, `PublicReports`, `AllDashboards`,
  `PrivateDashboards`), which are queryable as `ListView` rows, and a
  `.network` or `.navigationMenu` file can be passed to `aer test` by path.
  A survey flow creates a `Survey` and a `SurveyVersion`, visible to
  `SeeAllData` tests, and `Survey.TotalVersionsCount` counts the survey's
  versions.
- **Org settings that change behavior are loaded.** `Contract.settings` with
  `autoCalculateEndDate` off makes `Contract.EndDate` an ordinary date field
  Apex can assign; without the file it stays calculated, and an assignment to
  it fails with a tip to retrieve `Settings:Contract`. `Industries.settings`
  with `enableBenefitManagementPreference` on requires `GoalDefinitionId` on a
  `GoalAssignment` and `GoalAssigneeId` on an Individual goal; without it a
  care plan goal saves with neither, as in a Health Cloud org; aer applied
  both rules in every org.
  `Apex.settings` with `enableGaplessTestAutoNum` (Independent Auto-Number
  Sequence) on numbers auto-number fields inside tests from 100000 above the
  org's counter. `Communities.settings` with `enableNetworksEnabled` turns on
  Experience Cloud. A source directory holding only settings files is no
  longer discarded, and a settings file can be passed by path.
- **Service channels, skills, and presence statuses load as records.**
  Metadata in `serviceChannels/`, `skills/`, and `servicePresenceStatuses/` is
  stored as `ServiceChannel`, `Skill`, `ServicePresenceStatus`, and
  `ServiceChannelStatus` records, which tests can query without `SeeAllData`.
  A channel's `relatedEntityType` becomes its `RelatedEntity`, and with the
  Status-Based Capacity Model enabled a channel carries `CapacityModel`,
  `StatusField`, `DoesCheckCapOnOwnerChange`, and
  `DoesCheckCapOnStatusChange`. `PendingServiceRouting.WorkItemId` and
  `AgentWork.WorkItemId` accept a custom object record, and
  `SkillRequirement.RelatedRecordId` accepts a `JobProfile` or a
  `PendingServiceRouting`. A channel naming an object that is not loaded, or a
  status naming a channel that is not loaded, is reported as invalid metadata;
  `--skip-errors` drops it, and `aer check` lists the missing channels and
  objects.
- **The server serves the Analytics Download API.**
  `/analytics/download/report/<reportId>.png` returns a Lightning report's
  chart and `/analytics/download/dashboard/<dashboardId>.png` returns a
  Lightning dashboard as an image of its components.
- **`Apex.settings` sets the asynchronous Apex limits `OrgLimits` reports.**
  `asyncApexExecutionsOverride` becomes the limit of
  `DailyAsyncApexExecutions`, which was always 250000. With
  `enableAsyncApexElasticExecutions` on, code saved at API 67.0 or later also
  sees `DailyAsyncApexElasticExecutions`, at twice that limit up to 250000,
  and `DailyAsyncApexProcessed`.
- **`aer package mock` stores a managed package's flows, and `aer package edit
  flow` replaces one.** Salesforce returns no metadata for a flow installed
  from a managed package, so the mock stores a stub for each of the package's
  flows built from `FlowDefinitionView` and `FlowVariableView`: its label, API
  version, process type, status, trigger, and variables, with no elements.
  Subscriber Apex that starts such a flow with `Flow.Interview` passes its
  declared inputs and gets no outputs back. `aer package edit flow` reads a
  flow's metadata XML from an editor or stdin, rejects XML that is not a flow,
  and stores it in the package under the flow's API name, adding the flow when
  the package does not have it. `aer package unpack` writes the package's
  flows, so `aer package create` on the unpacked directory stores them again.
- **Lightning web components can run a screen flow with `lightning-flow`.**
  The element runs the interview on the server's flow runner with the
  component's input variables, starts it when `flow-api-name` is set or
  `startFlow()` is called, restarts it on finishing when the finish behavior is
  `RESTART`, and dispatches `statuschange` with `STARTED`, `PAUSED`,
  `FINISHED` (with the output variables), or `ERROR`.
- **`aer test --user-name` sets the default test user's name.** The running
  user is named Admin User unless the option is given. The first word of the
  value becomes the user's `FirstName` and the remaining words its `LastName`;
  a single word sets only `LastName`.
- **The Setup Apex Classes pages show the type hierarchy.**
  `/lightning/setup/ApexClasses/home` has Type, Parent Class, and Interfaces
  columns, and a class page shows the same attributes, labelling an interface's
  entry Interfaces Extended. A class page lists the classes that implement an
  interface or extend a class, directly or through another type, which it
  names, and the type's inner interfaces and inner classes. A type the org
  declares links to its page, and an inner type to its outer type's page.

### Fixes and performance

- **Constructing a stdlib type that has no visible constructor is rejected.**
  aer accepted `new` on any standard library type, so code that cannot compile in
  Salesforce ran locally and failed at deployment: `new Database.SaveResult()`,
  `new Schema.DescribeFieldResult()`, `new Database.QueryOptionsBuilder()`, and
  `new` on an interface were all silently allowed. The type checker now rejects a
  construction with no matching visible constructor, checking argument count
  only.
- **`BR()` in a formula field is the HTML line break the platform stores.** A
  field whose formula is `A & BR() & B` reads back as `A<br>B`, which is why the
  function is documented as being for fields displayed as HTML. Rendering it as a
  newline ran a page's lines together, since HTML collapses one. The same formula
  evaluated outside a formula field stays a newline.
- **An inactive trigger does not run and an inactive flow version is never
  executed.** An inactive trigger neither runs nor appears as an `ApexTrigger`
  record, and only a flow's active version runs: the Draft, Obsolete, and
  InvalidDraft versions a retrieve brings down are loaded as metadata and never
  executed.
- **A query reaching `EntityDefinition`, `FieldDefinition`, or `EntityParticle`
  through a relationship returns rows.** Such a relationship compiles to a join
  against the same tables a direct query reads, but the rows were only
  materialized for a query selecting from those objects directly, so the join
  read an empty table and the relationship came back null with no error. Field
  paths in every clause that produces a join are considered, along with multi-hop
  paths and child subqueries.
- **Report filter fields resolve through the parent lookup field.** A criterion
  on a parent path such as `Account.Total__c` resolved to no field at all, so the
  value was typed by inference from the string alone, "1" was inferred as a
  boolean, and PostgreSQL refused to encode a boolean parameter into the
  comparison against a numeric column. The traversal had matched each
  non-terminal segment against the lookup field's stored `RelationshipName`,
  which holds the *child* relationship name — `Contact.AccountId` carries
  "Contacts", so the "Account" segment never matched. Each segment now resolves
  through the lookup field it names (`Account` through `AccountId`, `Program__r`
  through `Program__c`). Report column labels and data types resolve through the
  same function and were affected as well.
- **Report columns on a joined custom child object resolve.** A child object with
  two lookups back to the base object was treated as ambiguous and no join was
  made, so the report's dotted columns resolved as a parent traversal and the
  query failed with "Didn't understand relationship". The child's primary
  master-detail relationship is now the join. The field-level security strip also
  passed over joined-child columns, leaving them to the query's own enforcement,
  which rejects the whole query rather than masking the field, so a child column
  the running user cannot read failed the entire report with "No such column";
  the strip now drops it as it already dropped an unreadable base-object field.
- **A report component whose report failed a permission check names the object
  or field the user cannot read.** It reported "sObject type 'X' is not
  supported", which is also what a query naming an object that does not exist
  produces. A `USER_MODE` denial now carries an `AccessDeniedError` naming the
  object and fields, and a component whose grouping column the run stripped says
  so rather than charting a grouping it was not asked for.
- **Report date groupings bucket in the running user's time zone.** Datetimes
  stored in UTC convert to the user's zone before bucketing, and date-only values
  keep their calendar day.
- **A report type in a namespaced source directory resolves its objects.** Such a
  report type names its custom objects bare as authored, so the engine's strict
  schema lookups found no fields on the unqualified object and typed every column
  as text. The namespace pass now qualifies the objects a report type names
  (`CustomEntity$`, `CustomEntityAuditHistory$`, `CustomEntityCustomEntity$`,
  `<Standard>CustomEntity$`, and the join path after an `@`), and the tables and
  fields its columns name, in namespaced source and in packages.
- **Duplicate `FieldPermissions` rows are no longer inserted on every metadata
  load.** The table has no unique constraint, so a database reused across
  metadata reloads grew by a full duplicate set per load.  The load now reads
  the parent's stored rows once and inserts only what is missing, and a row
  whose access differs from the metadata is updated in place instead of never
  reaching a database that already had it. `FieldPermissions` carries
  a composite index on `ParentId` and `Field`, the shape every permission
  lookup filters on.
- **A persistent `--db` database attaches on restart instead of migrating and
  seeding again.** The startup fingerprint of the merged schema, packages, and
  bootstrap data changed on every server start, so the fast path never matched.
- **Package merges are faster and no longer overwrite the org's own metadata
  records.** A merge named an object's derived companions without the package
  namespace, so a package's `Foo__Share` and `Foo__ChangeEvent` defined a second
  object with its own table and id prefix; introducing a prefix demoted the
  scoped post-merge migration to a full one. The merge also re-seeded the
  built-in schema's default metadata records over the org's, so an org defining
  its own `OpportunityStage` records ended up with the ten built-in ones and the
  System Administrator profile's permission set carried the built-in name and
  extra field permissions.
- **A REST write no longer deadlocks after a metadata deploy.** The REST create,
  update, and delete handlers resolved the requesting user while holding a pooled
  VM; that resolution queries through its own pooled VM, and the nested
  acquisition's schema reload waited on the request gate's write side against the
  handler's own read hold once a deployment had bumped the schema version. The
  user is now resolved before the VM is checked out.
- **A source reload or Tooling API save no longer panics an in-flight request.**
  A source watcher reload, a Tooling API `ApexClass` save or delete, and a
  `MetadataContainer` deploy rebuilt the program while holding only the server
  lock. The incremental path tried to quiesce request work with a `TryLock` that
  fails exactly when a request is in flight, then fell back to the full rebuild,
  which reloads the shared code registry in place while the in-flight VM executes
  new ASTs against its stale resolved binding. Those entry points now take the
  request gate's write side first.
- **A redeployed object keeps its global value set's picklist values.** A
  deployment parses its changed files on their own, so a redeployed object's
  picklist fields arrive carrying only their global value set's name and the
  merge replaced the field definitions wholesale, leaving every such field with
  no options after any object redeploy. The values are now rebuilt from the sets
  the schema holds after each deploy merge, which also lets a deployed set reach
  the fields that reference it. A dependent picklist backed by a global value set
  also keeps its `valueSettings`, which the object importer had attached only to
  inline values, so every dependent value was offered under every controlling
  value.
- **Redeploying a profile no longer fails on a permission dependency.**
- **Auto-detected features stay enabled across a metadata deploy.** The server
  decided which optional-feature schema to apply from the `--feature` list alone,
  ignoring what it had detected from the org's own Apex and metadata, and a
  deploy that carries schema re-applies the feature set. For State and Country
  Picklists the loss was active: the strip that runs for an org without the
  picklists removed the `*StateCode` and `*CountryCode` components the Apex scan
  had added, and every class reading one of those fields then failed the next
  deploy's type check with "Variable does not exist".
- **A `-meta.xml` API version change invalidates the workspace image.** The
  image's source fingerprint now covers each class's and trigger's `-meta.xml`
  sibling and stamps the API version onto the stored AST, so editing only that
  file no longer restored an image carrying the old version and skipped type
  check validation entirely.
- **A blank `recordType` on a `profileActionOverride` is the master record type's
  assignment.** It is not a profile-wide default covering every record type, so a
  record whose record type has no profile assignment falls through to the
  application default, and person-account record types match assignments recorded
  under the `PersonAccount` object prefix.
- **A standard object keeps its action overrides, compact layout, and custom tab
  list when org metadata merges onto the built-in definition.** The merge carried
  only fields, labels, record types, child relationships, validation rules, and
  field sets, so an org that assigned a Lightning record page to a standard
  object lost that assignment. A custom object was unaffected, being added whole.
  `SObjectType` now records the assigned compact layout's name alongside its
  fields.
- **A record type's picklist values are percent-decoded.** Retrieved object
  metadata percent-encodes the value names, while the value stored on records and
  returned by describe is the decoded text; both record type import paths now
  decode them, so the schema's values match real record data.
- **A standard combobox field keeps its Combobox describe type.** The Metadata
  API has no Combobox type, so such a field is retrieved as a picklist; the
  builtin describe type now wins, and the field is offered as free text with the
  picklist's values as suggestions.
- **Layout field labels are distinct from describe labels.** A layout shows
  "Assigned To" where the field describes as "Assigned To ID". Layout-facing
  rendering resolves through the layout label, and
  `DescribeFieldResult.getLabel()` still reports the describe label.
- **Bootstrap data merges users on their username as well as their Id.** A
  bootstrap file captured from an org carries that org's admin user, and merging
  on Id alone left two users sharing a username once the target had assigned its
  own admin a different Id.
- **A failed insert names the field and the value the database rejected**
  instead of reporting the bind parameter's position.
- **State and country picklists resolve in both directions.** A code fills in its
  label and a label fills in its code, each state resolved within the record's
  own country. A label naming no state or country of the picklist is rejected,
  and a state with no country raises the country-required error, naming the field
  that carried the state.
- **`<apex:pageMessages>` prints each message once.** It wrote every message's
  summary and its detail, and a message built from a summary alone carries that
  summary as its detail, so each sentence appeared twice. The summary alone is
  shown unless the tag asks for the detail with `showDetail`. `escape` and
  `rendered` are honored on both message tags, and `<apex:pageMessage>` renders
  what it wraps.
- **A `Decimal` argument no longer matches a `Double` parameter.** A `Decimal` is
  assignable to a `Double` variable, but sfapex accepts no `Decimal` argument for
  a `Double` parameter; aer converted it, so a call sfapex rejects compiled and
  an overload it would not choose was selected. Arguments are now judged with
  their own conversion table.
- **Overlapping requests no longer fail on a SQLite server.** A read-only request
  running alongside a writing one ran its queries on the writer's transaction and
  failed the moment it committed, reporting "transaction has already been
  committed or rolled back", "sql: statement is closed", "sql: Rows are closed",
  or "bad parameter or other API misuse".  A request now holds the shared
  storage for as long as it is serving. A PostgreSQL server gives each request
  its own handle and was never affected.
- **A PostgreSQL server no longer crashes under concurrent Apex REST requests.**
  Concurrent REST requests could stop the server with "concurrent map read and
  map write" because two lookups read the class registry while a program reload
  was rewriting it.
- **A report criterion's comma-separated value is split before it is bound.**
  `equals ,0` against a number field compared the raw text `,0`, which PostgreSQL
  cannot encode as a number, and a list of date literals became an `IN` list
  bound as text rather than the ranges the literals name. A single entry binds
  directly, a value that is nothing but separators compares against null, and a
  list containing a date literal becomes one comparison per entry.
- **`aer server` restarts faster over unchanged sources.** The server parsed,
  canonicalized, type checked, and resolved every Apex source on each start,
  which on one org took 34 of a 42 second start. A restart over unchanged
  sources, metadata, packages, and options now restores the checked program and
  its symbol resolution from the workspace image the test command already
  keeps, and deploys and watch reloads keep taking the incremental path. A
  server started with an in-memory schema or an unmanaged `.pkg` among its
  source paths still parses.
- **A formula field that calls `HYPERLINK`, `IMAGE`, or `BR` holds HTML.**
  `DescribeFieldResult.isHtmlFormatted()` returns `true` for it, as in
  sfapex. The markup those functions return is kept as written, and every
  other piece of text in the value has `& < > " '` escaped once, so
  `'A & B' & BR()` reads back as `A &amp; B<br>`. The record page renders
  the value as the link, image, or line breaks.
- **Data Cloud `DataSource` files no longer warn when metadata loads.** They
  share the `.dataSource` suffix with `ExternalDataSource` files, and every one
  produced "expected element type <ExternalDataSource> but have <DataSource>".
  Data source files are now identified by their root element, and a file that
  is not an external data source is skipped in source loading and `aer test`.
- **A package's Apex REST resources are served under its namespace.** Every
  `@RestResource` class was served at the `urlMapping` its annotation gives,
  whether it came from subscriber source or a loaded package, so a packaged
  resource answered at an address the org does not use and returned 404 at the
  one it does. A packaged resource is now served at
  `/services/apexrest/<namespace>/<urlMapping>`, covering the `urlMapping` and
  `urlMappings` forms and the class-name default, and the landing page's
  endpoint browser lists it there. A subscriber class keeps its authored
  mapping.
- **Submitting a record whose object has no active approval process fails with
  `NO_APPLICABLE_PROCESS`.** aer recorded an ad hoc submission to the request's
  next approver. sfapex rejects it the same way it rejects a record that
  meets no process's entry criteria.
- **`aer server` keeps subscriber source unnamespaced when it is loaded beside a
  `dir@ns` path.** The server treated the one namespace as the default for every
  source path, so the subscriber's custom tabs were stored as `ns__Tab` and an
  application's navigation showed only Home. The single-namespace shorthand now
  applies only when every source path is namespaced, as it does in `aer test`
  and `aer exec`.
- **`Owner.Name` and `Owner.Type` resolve for records the default user owns.**
  The default user had no `Name` object row, so both read null for every record
  it owned and a record page linked the owner as a group. The row is written
  when the default user is created, and a database opened without one is
  repaired.
- **Stepping in the debugger reaches the right lines in an anonymous block.**
  Frames in an anonymous block were reported two lines low and breakpoints
  were set two lines high, and Step In and Step Over skipped the first
  statement of a method when it shares the call's line number.
- **Report totals appear under the columns they summarize.** Every total
  rendered as "0: 0", joined into one cell spanning the table. The grand total
  and each group subtotal are now a row with each aggregate in its column,
  prefixed "Avg:", "Max:", or "Min:" where applicable, and an aggregate with no
  rows shows "-". Matrix cells and dashboard tables name their aggregates the
  same way.
- **Report columns resolve the same way on every run.** On an object with both
  a standard `Tasks` and a custom `Tasks__r` child relationship, a report's
  joined columns resolved to either one, so the same report showed different
  columns and dropped filters from run to run. A base-object column written
  with the report type's `$` (`Project__c$Status__c`) now has a label, and a
  filter on it is applied.
- **The REST API parses the ISO 8601 date/time forms Salesforce accepts** and
  returns `JSON_PARSER_ERROR` for text in none of them. Record forms show and
  accept date/time values in the running user's time zone.
- **Report boolean filter logic may combine base, joined-object, and bucket
  criteria.** Logic such as an OR between a base criterion and a joined child's
  criterion, or any logic that references a bucket field, failed with "report
  boolean filter logic across joined-object or bucket columns is not
  supported". aer now evaluates such logic once per report row, as Salesforce
  does. On a "with or without" report type, an OR between a child criterion
  and a base or bucket criterion throws
  `reports.InvalidReportMetadataException`, as does logic that references a
  filter the report does not have, and a
  childless parent row is kept however the child criteria evaluate. The
  report types Salesforce generates for "A with B"
  (`CustomEntityCustomEntity$A__c$B__c` and `<Standard>CustomEntity$B__c`)
  join the child as an inner join, so a parent with no children is left out.
  `NOT` is accepted in filter logic.
- **Field Service objects exist only with the `FieldService` or `Scheduler`
  feature.** The builtin schema included 55 objects a plain Enterprise Edition
  org does not have, including `ServiceResource`, `ServiceTerritory`,
  `OperatingHours`, `TimeSlot`, `Shift`, `AssignedResource`, `WorkType`,
  `MaintenancePlan`, `ProductRequest`, `ReturnOrder`, and the `WorkPlan` and
  `WorkStep` objects, together with the Field Service lookups on `WorkOrder`,
  `WorkOrderLineItem`, `Account`, `Entitlement`, and `Location`. They are now
  added by `--feature FieldService`, `--feature Scheduler`, and
  `--feature HealthCloud`, and a static reference to one of them in the source
  enables `FieldService`. `WorkOrder` and `WorkOrderLineItem` remain
  available without a feature. A polymorphic lookup lists only the target
  objects the schema defines.
- **`aer test` finds a test file's dependencies without a project file.** When
  a file or directory named on the command line failed to resolve references,
  aer loaded the surrounding workspace only when an `sfdx-project.json` or
  `package.xml` was above it, so a test class in a `classes` directory without
  either was checked alone and its classes and objects stayed missing. A file
  or directory in a `classes`, `triggers`, or `flows` directory now expands to
  that directory's parent, as the language server does.
- **A platform event inserted through the REST API no longer blocks other
  requests.** The insert held the server's storage lock while publishing the
  event, and delivering the event to its triggers waited for that lock, so
  every later request waited behind it. `empApi` and CometD subscribers now
  receive a platform event's `CreatedDate` as an ISO 8601 UTC string, as
  Salesforce sends it, rather than as epoch seconds that clients read as a
  1970 date.
- **Building the `EntityDefinition`, `FieldDefinition`, and `EntityParticle`
  rows no longer counts toward the Apex CPU limit.** The first query of those
  objects in a run writes the rows, and the time that took was charged to the
  transaction. When the transaction that wrote them rolled back, later queries
  found no rows; the rows are now written again.
- **Lightning web component fixes.** A comment containing an apostrophe inside
  a class field initializer or a `@wire` configuration value made the served
  module fail in the browser with "Unexpected identifier", and a field
  initializer continued on the next line was cut off. A comment between an
  `lwc:if` element and its `lwc:else` dropped the `lwc:else` branch. The
  `lightning/empApi` mock's `subscribe()` now resolves with the subscription's
  `channel`, and `unsubscribe()` calls its callback.
- **A Metadata API deploy fails only for errors in the components it deploys.**
  A deploy type checked the whole program and failed when a class it did not
  deploy stopped compiling. Salesforce saves such a deploy and marks the other
  class invalid, and aer now does the same, reporting each error against the
  deployed component with its line and column. A deployment's component
  successes list `package.xml`, and a redeployed trigger is reported as
  changed rather than created.
- **A call to a method a type does not declare reports Salesforce's message.**
  The error reads "Method does not exist or incorrect signature: void greet()
  from the type ns.Callee", naming the type with its namespace and a trigger
  body's methods by the trigger, at the column of the method name. An
  interface method whose return or parameter type names no known type fails
  with `Invalid type: X`; aer accepted such an interface.
- **Saving a class through the `ApexClass` object by its bare name updates the
  default namespace's class.** In a server with a default namespace, the save
  defined a second, unnamespaced class beside the source-loaded one.
- **A `$Setup` formula reads the running user's hierarchy custom setting
  values.** Inside `System.runAs`, a `$Setup` formula returned the values of
  the user it first ran as, and in `aer server` a request could read values
  cached by an earlier request for another user.
- **`FORMAT()` on a currency field keeps the field's scale, and an unaliased
  `FORMAT()` or `convertCurrency()` column is named after its field.**
  `Opportunity.Amount` 1234.5 formats as `$1,234.50` rather than `$1,234.5`.
  An unaliased `convertCurrency(Amount)` failed with an unresolved column type.
  In Apex, an unaliased `FORMAT()` leaves the field's own value in the field;
  only an API query returns the formatted text, as in Salesforce.
- **Bulk API query results and responses match Salesforce.** A CSV query
  result wrote a null as `<nil>`, took its columns from the first record in
  no fixed order, including fields the query did not select, and formatted
  numbers in Go's notation. Results now have one quoted column per selected
  item in `SELECT` order, a null as an empty value, numbers as Java writes
  them, and datetimes and times with milliseconds, in Bulk API 1.0 and 2.0. A
  Bulk API 1.0 query that matches nothing returns `Records not found for this
  query`, and Bulk API 2.0 returns the header row alone. A query that selects
  a compound field, aggregates, or selects a child relationship's records is
  refused with Salesforce's messages. Bulk API 1.0 answered in the format of
  the request's `Content-Type`, so a CSV batch got a JSON answer that `force`
  could not read; it now answers in the format the `Accept` header names, or
  else the job's. A Closed Bulk API 1.0 job can be aborted, and closing or
  aborting a job that is already closed or aborted fails with Salesforce's
  `InvalidJobState` messages. A job records the creating session's user as
  `CreatedById`, a job on an object the schema does not define is refused,
  and a batch whose query reads another object than the job's fails.
- **`System.InstallHandler` and `System.UninstallHandler` are in the standard
  library.** A class implementing `onInstall(InstallContext)` or
  `onUninstall(UninstallContext)` type checks against them.
- **Insert defaults match sfapex.** A new Case gets Priority Medium, a new
  Campaign Type Conference and Status Planned, a new Account, Contact, or Lead
  `CleanStatus` Pending, and a Task with no `TaskSubtype` gets Task.
  `AccountSource` has no Web default. With Person Accounts, a business account
  whose profile gives no default record type gets `Business_Account`. An
  explicit null in a required field with a default (`Task.Priority`) fails
  instead of taking the default, and an insert setting `OwnerId` to null fails
  with "Owner ID: owner cannot be blank". A `REQUIRED_FIELD_MISSING` error lists
  each missing field in `getFields()`.
- **Auto numbers in tests follow the field's starting number.** A custom
  object's auto-number Name starts at the `startingNumber` the metadata gives,
  or 0, and an auto-number field at its `startingNumber` or 1. On PostgreSQL
  an auto number is assigned within the inserting transaction, so a test
  asserting one no longer fails after an earlier or parallel run inserted into
  the same table.
- **Standard History and Feed objects can be queried.** A query of
  `AccountHistory`, `CaseFeed`, or another standard History, Feed, Share, or
  ChangeEvent object compiled but failed because no table existed, including
  one named only in a dynamic query.
- **The Standard Person Account matching rule is defined.**
- **REST API responses match Salesforce.** The sobject describe reports every
  object and field property Salesforce gives, with the parent relationship
  name in `relationshipName`, fields in describe order, and each object's CRUD
  flags for the requesting user, including setup objects such as `ApexClass`,
  `Profile`, and `StaticResource`. Record endpoints format values by field
  type, answer a GET with every field, reject read-only and unknown fields, read
  a non-Id path segment as an external ID field name, and return `NOT_FOUND`,
  `INVALID_CROSS_REFERENCE_KEY`, or `ENTITY_IS_DELETED` as Salesforce does. A
  duplicate rule failure returns Salesforce's `duplicateResult`. Query errors
  are a list of `errorCode` and `message`, beginning with the query line, a
  caret, and `ERROR at Row:<n>:Column:<n>` at the position Salesforce reports,
  and `SELECT COUNT()` answers with `totalSize` and no records. Saving an
  `ApexClass` through REST compiles the body and reports compile errors in the
  compiler's words, and `StaticResource` saves compute `BodyLength`.
  `ApexClass` reports `LengthWithoutComments` as Salesforce counts it, and
  top-level interfaces and enums have `ApexClass` records.
- **`EntityDefinition`, `FieldDefinition`, and `EntityParticle` rows report
  their own values.** A query whose `WHERE` clause traversed a relationship
  returned another row's `EntityDefinitionId`, and on PostgreSQL took about
  85 ms per row. `DurableId` and `EntityDefinitionId` are returned with the
  row, and reading them unselected throws `SObjectException`. `EntityParticle`
  reports the REST describe's value for each field attribute, and
  `FieldDefinition` lists flag fields as one row per group
  (`PermissionSet.Permissions`). A SOQL `for` loop over these objects returning
  more than 200 rows throws "does not support queryMore()".
- **A Contact's direct `AccountContactRelation` is maintained through DML.**
  Inserting a contact, changing its account, or clearing its account fires
  `AccountContactRelation` triggers, after the contacts are written and before
  their after triggers, and reassigning an account keeps the old relation as
  indirect instead of deleting it. A second relation between the same account
  and contact is rejected, a relation to a deleted contact fails with
  `ENTITY_IS_DELETED`, `IsDirect` is not writeable, and `Roles` selections are
  stored in sfapex's value order.
- **Record-triggered flow DML failures and filtered deletes match
  Salesforce.** A failed Create, Update, or Delete Records element with no
  fault connector fails the save with the element's status code and a message
  naming the flow, the operation, and the error. A Delete Records element with
  filters deletes the matching records, and faults with "No records in
  Salesforce match your delete criteria." when none match. A Get Records
  filter comparing a Date field with a Datetime value binds its GMT date, a
  `$Setup` filter value binds the custom setting's value, an Add assignment
  onto a list property of an Apex-defined variable appends to the list, and a
  variable initialized before a decision is available in every branch. A flow
  calling an approval action follows its fault connector when the action
  fails. `aer server` starts with source holding an after-save flow that calls
  Apex actions.
- **Workflow, approval, and assignment rule criteria evaluate `includes` and
  `excludes`.** A criterion on a multi-select picklist never matched. `includes`
  matches when any listed value is selected and `excludes` when any listed value
  is not, with commas and semicolons both separating values.
- **`JSON.deserialize` converts a member whose key differs in case from the
  field.** A key `"data"` for a field declared `Data` stored the value
  unconverted, so a `List<Entry>` held maps; `JSONParser.readValueAsStrict`
  had the same fault.
- **A queried blank parent counts as no parent.** Updating rows queried with a
  field through a blank lookup failed with "No fields provided in an external
  foreign key reference", and so did updating rows deserialized from their
  JSON. A parent formula read through a null lookup no longer produces a
  related record. A related record built in Apex must name its parent by one
  external ID or indexed field (`new Profile(Name = 'Standard User')`).
- **`Schema.getGlobalDescribe()` has no entries under bare local names.**
  `get('Widget__c')` returned `pkg__Widget__c`; it returns null, as in
  Salesforce, even in the object's own namespace.
- **Territory metadata loads across models and in parent order.** A child
  territory whose file sorted before its parent lost its parent, a second
  model's territory replaced a same-named territory of the first, and an
  omitted access level failed a NOT NULL constraint instead of taking the
  `Territory2Settings` default. A reference to a territory or type that is not
  loaded fails the load with an error naming the record and field.
- **Case team roles are visible to tests without `SeeAllData`.**
  `[SELECT Id FROM CaseTeamRole LIMIT 1]` found none of the org's roles.
- **Custom metadata records of an undefined type are reported together.**
  `aer test` failed naming only the first type with no definition. It lists
  every such type with its record count and a hint for namespaced types, and
  with `--skip-errors` drops the records with one warning per type.
- **A lookup filter error names the metadata file that defines the filter.**
- **Package formulas reaching package fields through standard relationships
  resolve.** A package formula such as `PricebookEntry.Product2.Field__c` on
  `OpportunityLineItem` kept its package field unqualified when the package
  defines fields only on `Product2`.
- **`Test.createSoqlStub` providers answer queries against external and Data
  Cloud objects.** A provider registered for an external object (`__x`) or a
  data model object (`__dlm`) was never called: every query against the object
  threw "Stubbed query invocations can't be used without a participating query
  stub set." The provider's `handleSoqlQuery` receives what sfapex passes
  it: for inline SOQL, the query with each bind replaced by `:tmpVar1`,
  `:tmpVar2`, ... and a map of their values; for `Database.query` and
  `Database.queryWithBinds`, the text as written and the bind map passed. The
  rows it returns are the result.
- **Aggregate functions on external objects are rejected.** `COUNT(Id)` and
  `MAX(field)` on an external object fail with "field Id does not support
  aggregate operator COUNT", as in sfapex. External objects describe an
  `Id` field, no field is aggregatable, and `ExternalId` and `DisplayUrl` are
  not groupable.
- **Inserting a `ServiceAppointment` no longer requires `Address`.** Every
  insert failed with "Required fields are missing: [Address]", although an
  insert sets only the address's components (`Street`, `City`, ...). The same
  applied to `TaxEngine.TaxEngineAddress`. `isNillable()` still reports false
  for both, as in sfapex.
- **Apex can set `UserId` on a new `UserServicePresence`.** Assigning it threw
  "Field is not writeable". `UserId`, `ServicePresenceStatusId`, `OwnerId`, and
  `CurrencyIsoCode` can be set on an unsaved record by assignment and `put()`,
  and an insert without `UserId` fails as missing a required field. Assigning a
  field that is not updateable on a record that has an Id, such as
  `UserServicePresence.UserId` or `Attachment.ParentId`, throws, as in
  Salesforce.
- **`LocationTrustMeasure.LocationExternalReference` holds the related
  `Location`'s `ExternalReference`.** It was always null, so a query filtering
  on it returned no rows.
- **`Invocable.Action.createCustomAction` runs a standard action named as its
  type.** Passing a standard action's name as the type failed with
  `MISSING_RECORD` "Action name not found". Both
  `createCustomAction` and `createStandardAction` now run the standard action,
  matching the type without regard to case, as in sfapex.
- **`Invocable.Action.invoke()` rejects a type Apex cannot invoke.** A type
  that names no action, an action that only flows and the REST Actions API
  run, or an action introduced after the API version of the invoking class
  throws `System.TypeException` "\"<type>\" isn't a valid action type.", and
  a null type or a custom action without a name throws a
  `NullPointerException`, as in sfapex. Flow action elements are not
  affected.
- **`Invocable.Action` invocations behave as in sfapex.**
  `setInvocationParameter` writes to the last invocation, `addInvocation`
  appends an empty one, `setInvocations` keeps the list passed to it and
  returns the action, `clearInvocations` empties that list, and a `clone()`
  shares the list with the original. `String.valueOf` of an action, a result,
  or an error prints `Action:[...]`, `Result:[...]`, or `Error:[...]` with the
  fields sfapex shows.
- **Standard objects take Salesforce's org-wide defaults.** Every standard
  object now has the internal and external org-wide defaults of a new org, and
  an object controlled by its parent takes its access from the parent record.
  Another user can read and edit a `Case` or a `Lead`, cannot see a `Macro`,
  and cannot update another user's `User` record. An `Event` is controlled by
  its parent as a `Task` is: either one is visible to whoever can see its
  `WhatId` or `WhoId` record, and one with neither is visible to its owner
  only.
- **Inserts check access to the records they reference in code without a
  sharing declaration.** Inside `System.runAs`, an insert from a class with no
  `with sharing` or `without sharing` now fails when the running user cannot
  see a referenced record, as it did in `with sharing` code: a lookup fails as
  a missing record would, a custom master-detail field fails without the Id,
  and `OrderItem.OrderId` fails with `INVALID_CROSS_REFERENCE_KEY`. A missing
  custom master-detail parent also fails with `INVALID_CROSS_REFERENCE_KEY`.
  Publishing a platform event does not check its reference fields.
- **Undeleting a record requires delete access.** `Database.undelete` checked
  only that the running user could edit each record, and the `undelete`
  statement checked no access at all. Both now fail with
  `INSUFFICIENT_ACCESS_OR_READONLY` for a record the user can edit but not
  delete, as in Salesforce; with `allOrNone` false, that record gets a failed
  `UndeleteResult` and the rest are undeleted.
- **Record types copied in with `--bootstrap-db` are known to describe and
  person accounts.** A `RecordType` row from the bootstrap database was
  queryable, but describe did not list it, and an Account inserted with a
  bootstrap-only person account record type was treated as a business account
  and failed with `REQUIRED_FIELD_MISSING [Name]`, or with
  `INVALID_FIELD_FOR_INSERT_UPDATE` when given a Name. Person account record
  types under `objects/PersonAccount/recordTypes` also load when the source
  has no Account metadata; they were dropped.
- **A persistent SQLite database starts after an upgrade, and migrates
  faster.** A field that became nullable kept its `NOT NULL` constraint and a
  lookup that gained a second target type kept its foreign key, so startup
  failed creating the All Internal Users group or the standard permission sets.
  The migration removes both constraints. A database is no longer migrated and
  seeded again on every start over the same source, and seeding no longer
  inserts another copy of every static resource and Visualforce page, which
  made a later seeding fail with `DUPLICATE_DEVELOPER_NAME`. A metadata
  deployment of a profile or permission set that references a custom permission
  the server already has, but the deployment does not include, no longer fails.
  The server logs each phase of a deployment and its elapsed time.
- **A roll-up summary of a currency roll-up summary is a currency field.**
  Depending on the order the fields were loaded, the outer roll-up was
  sometimes typed as a double.
- **External Service generated classes are complete.** A discriminator class
  that a wrapper schema names before the schema declares it is no longer
  generated empty, and `JSON.deserialize` from user code into a generated
  class types its members. In a namespaced org,
  `ExternalService.<Registration>.<Type>` is rejected as "Invalid type", as
  sfapex rejects it; only a top-level generated class may be named without
  the namespace.
- **`System.Address` is a `System.Location`.** `address.Latitude` and
  `address.Longitude` failed to compile with "Variable does not exist", and an
  `Address` could not be assigned, passed, or cast where a `Location` is
  expected. An `Address` now reads its coordinates through the inherited
  properties, `instanceof System.Location` is true for it, and a `Location`
  method called on an `Address` runs instead of failing with
  "getLatitude() called on non-Location object".
- **Standard lookups on feature objects keep their target with several
  features enabled.** With Person Accounts, Health Cloud, or Financial
  Services Cloud enabled alongside the feature that defines an object such as
  `OrderItemAdjustmentLineItem`, a standard lookup that the source metadata
  declares, such as `OrderItemId`, lost its target, and a query reading
  `OrderItem.Product2.Name` through it failed to compile as a traversal of a
  polymorphic relationship.
- **`aer package mock` finds a package's objects and fields whatever case the
  namespace is typed in.** `aer package mock MYPKG` found the classes, pages,
  tabs, and permission sets of a package the org spells `MyPkg`, but none of
  its objects or fields. The mock now uses the org's spelling of the namespace
  in every query and in the default package file name.
- **SOQL filters on the long standard text areas Salesforce allows.** Any text
  area longer than 255 characters was treated as unfilterable, so a filter on
  one of the standard text areas Salesforce filters, such as `User.AboutMe`,
  `Product2.Description`, and `CaseComment.CommentBody`, failed to compile in
  inline SOQL and raised "field 'AboutMe' can not be filtered in a query call"
  in dynamic SOQL. Filterability now follows the field's describe, which also
  makes standard fields such as `Opportunity.HasOpenActivity` unfilterable, as
  in sfapex.
- **Test classes may override `@TestVisible` private methods.** A class nested
  in a test class that overrode another class's `@TestVisible` private virtual
  method failed to compile with "@Override specified for non-overriding
  method". Redeclaring such a method without `override` is "Method must use
  the override keyword", and a class outside test code still cannot override
  it.
- **Installed package triggers run before the org's own triggers.** sfapex
  runs an object's triggers in ascending `ApexTrigger` Id order, so a package
  installed before the org's triggers were created runs its triggers first.
  aer ran source triggers first and a package's triggers in no fixed order, so
  a subscriber before trigger did not see a field a package before trigger
  set. Installed package triggers now run first and the org's own after them,
  each group in name order. Source loaded with `--default-namespace` is the
  org's own code.
- **A subscriber's deactivation of a packaged validation rule applies.** A
  subscriber's copy of a managed rule `ns__Rule` with `active` set to false
  was a second rule beside the package's, which still fired. The package's
  definition is now used with the subscriber copy's Active setting, the one
  attribute a subscriber org can change.
- **Lead conversion rolls back a failed conversion and leaves the lead out of
  duplicate matching.** A Contact duplicate rule that matches Contacts against
  Leads failed every conversion of a lead with a first name, last name, and
  email, because the new contact matched its own lead; converted leads were
  matched too. A conversion whose save failed kept the records saved before
  the failure, still created the opportunity, and marked the lead converted.
  Each conversion now stops at its first failed save and rolls back, reports
  that save's `Database.Error` objects (a `Database.DuplicateError` included),
  and throws a `DmlException` when `allOrNone` is set. The `Database.DMLOptions`
  passed to `convertLead` apply to the records it saves, so
  `DuplicateRuleHeader.allowSave` bypasses Alert rules.
- **Duplicate rule record type filters accept contains, does not contain, and
  starts with.** A rule filtered on record type with one of these operators
  failed every save of its object with an unsupported operation error. They
  now compare against the record type's name and developer name, as equals
  and not equal do.
- **Flow Submit for Approval actions submit the record.** A record-triggered
  flow's submit action raised a `TypeException`, and the record was never
  submitted. It now submits the record with the action's comment, submitter,
  approval process, and skip entry criteria inputs, and faults with "No
  applicable approval process was found." when no approval process accepts the
  record, so without a fault connector the save fails with
  `NO_APPLICABLE_PROCESS`. A `ProcessInstance`'s `StepsAndWorkitems` subquery
  lists its steps and pending work items, and a top-level
  `ProcessInstanceHistory` query is rejected, as in Salesforce.
- **Send Slack Message flow actions fault as in an org with no Slack app
  connected.** The action raised a `NullPointerException`. It now faults with
  "The Slack App with an ID of <id> no longer has access to this Slack action.
  ..." in `$Flow.FaultMessage` and in the `FlowException` of an unhandled
  fault. An unhandled fault on a record-triggered flow's asynchronous path no
  longer fails `Test.stopTest()` or the test; the path's work is rolled back
  and the error is written to the debug log, as in Salesforce.
- **Flow record elements that filter on a field SOQL cannot filter fault when
  they run.** Salesforce deploys a flow whose Get, Update, or Delete Records
  element filters on such a field, such as a long text area, and faults the
  element. aer rejected the flow with a type error that stopped the whole run.
  The element now faults with "This error occurred when the flow tried to look
  up records: ..." through its fault connector; without one, the triggering
  save fails with `INVALID_FIELD`, and a `Flow.Interview` ends with a
  `FlowException`. A dynamic SOQL query filtering on such a field throws a
  `QueryException`. An Update Records element on a relationship of `$Record`
  whose filter logic is `or` generated a query with an empty WHERE clause and
  failed every run that loaded the flow.
- **Flow assignments to fields a flow cannot write follow the flow runtime.**
  For a formula or roll-up summary field, or `Contract.EndDate` while the
  Contract settings calculate it, an Assignment element and an after-save
  update of `$Record` ignore the assignment. A Create or Update Records element
  fails with `INVALID_FIELD_FOR_INSERT_UPDATE` ("Unable to create/update
  fields: ..."), and a before-save update of `$Record` fails the save with
  "Invalid target field for field update.". A flow assigning `EndDate` on a
  Get Records output failed with "Field is not writeable: Contract.EndDate".
  An Update Records element on `$Record.<ChildRelationship>` updated nothing,
  and now updates each related record.
- **Order tax and grand totals and order summary amounts are computed.**
  `OrderItem.TotalTaxAmount` sums the item's `OrderItemTaxLineItem` amounts,
  `Order.TotalTaxAmount` sums its items', and `Order.GrandTotalAmount` is
  `TotalAmount` plus `TotalTaxAmount`. All three read null, so code copying
  `GrandTotalAmount` into a required field failed with
  `REQUIRED_FIELD_MISSING`. `ConnectApi.OrderSummaryCreation.createOrderSummary`
  left every amount of the `OrderSummary`, `OrderDeliveryGroupSummary`, and
  `OrderItemSummary` records null; it now computes them from the order's
  items, adjustments, and tax lines, totalling products, delivery charges, and
  fees by item `Type`. These amounts are not createable or updateable, as in
  sfapex.
- **`createOrderSummary` copies the order's fields and accepts unmanaged
  summaries.** The summary took only five fields from the order. It now takes
  every createable field the order shares with it, including `PoNumber`,
  `PoDate`, `Description`, the billing address, email, and phone, `OwnerId`,
  and custom fields, and takes `OrderedDate` from the order's `OrderedDate`
  instead of its `CreatedDate`. An item without a `TotalLineAmount` is
  rejected only for a `MANAGED` summary, the default; an `UNMANAGED` summary
  accepts it and gives its item summary the quantity times the unit price.
  `OrderSummary.OrderLifeCycleType` records the lifecycle.
- **`OrderItem.TypeCode`, `Product2.ProductClass`, and `Account.IsBuyer` are
  set by the platform.** These fields are not writeable and were always null
  or false. `TypeCode` is `Product` for an Order Product and `Charge` for a
  Delivery Charge or Fee. `ProductClass` follows `Type` (Simple,
  VariationParent, Bundle, or Set), becomes Variation when a
  `ProductAttribute` names the product, and returns to Simple when its last
  attribute is deleted. `IsBuyer` is true while an active `BuyerAccount` names
  the account.
- **Product variation rules are enforced.** Changing a product's `Type` fails
  with `INVALID_INPUT`, except a Simple product with no Type becoming a
  Bundle. A `ProductAttribute` insert requires its variant parent to be a
  VariationParent with an attribute set assigned and its product to be Simple,
  an update cannot change its `VariantParentId`, and its `ProductId` is not
  updateable. A product with variations cannot be deleted.
- **`CartTestUtil.createCart`'s delivery group address has the org's default
  country.** `getDeliverToAddress()` had no country, so a shipping calculator
  that looks up rates by country found none. It returns null when the group
  has no address component, as in Salesforce, and an `Address` reads null for
  an unset text component instead of `''` and reads `geocodeAccuracy`.
- **`ConnectApi` commerce and inventory classes declare their methods.**
  `ConnectApi.CommerceCart`, `ConnectApi.CommerceCatalog`, and
  `ConnectApi.OmnichannelInventoryService` declared no methods, so calls such
  as `ConnectApi.CommerceCart.addItemsToCart` and
  `ConnectApi.OmnichannelInventoryService.transferReservation` failed with
  "method not found". They now declare the methods the Standard Apex Library
  lists, except `CommerceCart.createCartFromQuote` and `createQuoteFromCart`.
  `new ConnectApi.BatchInput(input)` failed with "constructor expects 0
  arguments, got 1"; its three constructors, `getInput()`, and `getBinaries()`
  now work.
- **`ConnectApi.UserProfiles` photo methods reject a null or empty user Id.**
  `deletePhoto`, `getPhoto`, `deleteBannerPhoto`, `getBannerPhoto`, and
  `getUserProfile` throw `ConnectApi.ConnectApiException` with "Parameter
  required: userId" for a null Id and "Illegal value for parameter: 'userId': "
  for an empty one. `deletePhoto` accepted a null Id, and `getPhoto` threw an
  `IllegalArgumentException`.
- **Visualforce email template HTML bodies are wrapped in an `html` element.**
  The `htmlEmailBody` of `Messaging.renderStoredEmailTemplate` and of
  `sendEmail` with a template Id came back trimmed and unwrapped. It is now
  wrapped in `<html></html>` unless its markup contains an html element, and
  keeps its leading whitespace and drops its trailing whitespace, as in
  sfapex.
- **Tests without `SeeAllData` can query `Network` rows.** A query such as
  `[SELECT Id FROM Network WHERE Name = 'Portal']` raised "List has no rows
  for assignment to SObject". `Network.UrlPathPrefix` is read from the
  network's metadata; it was always null.
- **Standard picklist fields keep their values when the field file has no
  value set.** The Metadata API retrieves a standard picklist field without a
  `<valueSet>`, and such a file removed the field's values, so
  `Account.Rating` and `ContactPointAddress.AddressType` described no values
  and `BestTimeToContactTimezone` was no longer restricted.
- **Orgs with person accounts load their `BusinessAccount` metadata.** A
  retrieved `objects/BusinessAccount` was imported as an object, and loading
  failed with duplicate child relationship names. Its fields are now added to
  Account where Account does not define them.
- **Mocked packages keep reparentable master-detail fields and load.** Every
  master-detail field of a package built with `aer package mock` rejected
  assignment after insert with "Field is not writeable". The mock now records
  which master-detail fields allow reparenting, and a package mocked earlier
  treats a field its describe reported updateable as reparentable.
  `aer package unpack` writes master-detail fields as master-detail instead of
  lookup. A mocked `Database.Batchable` class with an `execute` overload no
  longer fails to load with "duplicate method declaration", and a class that
  implements another namespace's interface no longer fails to load inserting
  its `ApexClass` row.
- **`aer exec` loads the packages `aer test` loads.** `aer exec` type checked
  the classes of `.pkg` files and failed on packages `aer test` runs, and
  rejected the generated class of a flow that calls two invocable actions
  returning different inner classes. In some older package files,
  `extends SecurityException` in a class that declares its own
  `SecurityException` resolved to `System.SecurityException` in every command.
- **Loading a package or a default namespace no longer panics on a custom
  button or link whose merge field starts at a global,** such as
  `{!$Setup.Setting__c.Host__c}`.

## v1.4.52 — 2026-11-06

- **A `NullPointerException` from a batch job can be caught around
  `Test.stopTest()`.** When a batch job's `start()`, `execute()`, or `finish()`
  raised a `NullPointerException`, a `try`/`catch` around `Test.stopTest()` did
  not catch it and the test failed. The exception now reaches the `catch`
  clause, as it does in sfapex, for batch, queueable, and `@future` jobs.
- **A package's top-level interface can name the package's types in its
  method signatures.** `aer package create` left a type such as
  `List<ColumnsService.Column>` in an interface method unresolved, so a call
  through the interface that returned the list failed with "Illegal conversion
  from List<ColumnsService.Column> to List<ns.ColumnsService.Column>", a call
  that passed one failed with "Method does not exist or incorrect signature",
  and a call returning a list of the wrong element type was not reported.
  These calls now compile, and the wrong element type is reported.

## v1.4.51 — 2026-11-05

- **More code that sfapex rejects fails to compile.** These compiled and now
  report sfapex's message:
  - a nested class reading an instance field of its outer class
  - reading a property that has no getter
  - arguments of the wrong type to a method of a standard interface
  - a global method whose signature names a type that is not global
  - a declared name ending in a dot
  - a static method and an instance method whose parameters convert, "Cannot
    override static method"
  - assigning a `Set` to a `List` or a `List` to a `Set`, "Illegal assignment
    from Set<Id> to List<Id>"
  - a call on metadata, on `trigger`, or on `null`, a static call of a method a
    standard object does not have, `this.this(1)`, `this.super(1)`, and
    `super.x(1)` in a class with no parent
  - a name that a standard namespace does not have, and `System.Label` alone
  - more than one expression in a `for` loop's update clause
- **A `when` value may be an expression.** aer accepted only a literal or a
  name. A when value is now checked against the switch's type: a mismatch or a
  duplicate is reported on the switch's line, and any other value that is not a
  literal on the `when` line. A name in parentheses is a variable when one is
  in scope.
- **The most specific overload is chosen before visibility is checked.** A
  hidden overload was set aside first, so a call compiled against a visible,
  less specific one. As in Salesforce, a call from another namespace, or from
  another package of the same namespace, now reports "Method is not visible"
  when the most specific overload is hidden.
- **A type nested in a package class is visible to its own package.** Between
  packages sharing a namespace, the compile-time check treated such a type as
  belonging to no package and hid it from the package that declares it.
- **Test output names exceptions as sfapex does.** Exception types carry
  `System.`, as in `System.NullPointerException: Attempt to de-reference a null
  object`, and an internal error prints as `Internal Salesforce Error:` with
  `X` in place of the digits of its error ID.
- **Describe results leave out state and country codes unless
  `--feature StateAndCountryPicklist` is set.** Contact, Lead, and User still
  listed `MailingCountryCode`, `CountryCode`, and the other address codes, so
  code that tests for the feature with
  `fields.getMap().keySet().contains('mailingcountrycode')` saw it enabled in
  every run. `aer test`, `aer exec`, and `aer server` now report the same
  fields, including `aer exec` with no source. With Person Accounts and without
  the feature, Account listed `PersonMailingStateCode` and the other person
  address codes, and a query selecting them, such as a flow's Get Records of
  every field, failed with "no such column". These fields are now absent.
- **aer's own errors cannot be caught by Apex.** A storage failure during a
  trigger, a flow, a partial-save `Database.update`, or an approval request
  became a catchable `DmlException`, so the test caught it and continued. Such
  a failure now ends the run. An approval field update that a trigger's
  `addError` rejects fails the request with that error, as in Salesforce,
  rather than with a `DmlException` worded by aer, also with `allOrNone=false`.
- **A roll-up summary recalculation updates the parent's audit fields.** The
  parent kept its old `LastModifiedDate` and `SystemModstamp`. It now gets new
  values and `LastModifiedById`, which after-update triggers see. As in
  Salesforce, a child DML saves the parent, running its validation rules and
  triggers, in some cases where the value does not change: inserting or
  deleting a child of a SUM with an amount inside the filter, changing a SUM
  child's amount, a SUM child entering the filter or moving to another parent,
  a SUM child with an amount leaving the filter or its old parent, and
  undeleting any child. MIN and MAX save the parent only when the value
  changes. A summarized formula field no longer reads as changed when the
  child is saved.
- **Tests no longer fail intermittently with "sql: statement is closed".**
- **Flows whose branches rejoin convert quickly.**
- **`aer exec` loads record-triggered flows and External Service registrations
  that `aer test` loads.** A local variable in a generated flow class took the
  type of a same-named one in an earlier branch, so the call to an invocable
  method failed with "Method does not exist or incorrect signature", and an
  External Service operation's output class reported "Invalid character in
  identifier".

## v1.4.50 — 2026-11-05

- **Syntax errors use sfapex's wording.** `Integer x = ;` reported
  "mismatched input ';' expecting {...}" with the parser's list of tokens. It
  now reports `Unexpected token ';'.`, in the deployed form that names the class
  and line. Forms such as `Expecting ')' but was: ...` follow sfapex's
  parser the same way.
- **A trigger with a syntax error fails the run.** The trigger was skipped with
  a warning, so its tests ran without it. `aer test` now stops on the error
  unless `--skip-errors` is set.
- **Method calls are checked against the methods the receiver has.** A call to
  an unknown method on an interface or an enum compiled, as did `clone()` on an
  enum, and a class with no members was exempt from the check. These now report
  "Method does not exist or incorrect signature: void clone() from the type
  Outer.Hue". A static member used through an instance, or an instance member
  used in a static context, reports sfapex's message. A variable hides a
  type or namespace of its name, so with `Hue hue;` in scope `Hue.RED` reports
  "Static field cannot be referenced from a non static context". A nested class
  sees only the static methods of its outer classes. `clone()` on a user
  exception compiles and raises an uncatchable internal error, as in sfapex.
- **More code that Salesforce rejects fails to compile.** These compiled and now
  report the org's message:
  - a field initializer or init block naming a later field, "Illegal forward
    reference: b"
  - assigning a final member outside its declaration, an init block, or a
    constructor, "Final members can only be assigned in their declaration, init
    blocks, or constructors"
  - `x + 1` on a user type, "Arithmetic expressions must use numeric arguments"
  - `-s` on a non-numeric value, "Unary negation must use a numeric argument"
  - `~b` on a value that is not an `Integer` or `Long`, "Invalid type for
    bitwise negate: Boolean"
  - `interface A extends B, C`, "Expecting '{' but was: ','"
- **More names are reserved.** A local, field, parameter, or type named `loop`,
  `string`, `integer`, `package`, `switch`, `default`, `then`, or one of about
  30 other words now reports "Identifier name is reserved: loop". These remain
  legal method names. Words such as `and`, `or`, and `in` are syntax errors in
  every position, method names included.
- **Interface implementations convert parameters and returns as sfapex
  does.** A method taking `Datetime` can implement an interface method taking
  `Date`: aer required equal types and now applies the conversions of a method
  argument. A method returning a type the interface's return type accepts by
  assignment compiles, but the value is not converted at runtime. Calling
  through the interface a `Long` method implemented with `Integer` raises the
  uncatchable `UnexpectedException` "Illegal arguments", where aer returned the
  value, and `Decimal` from `Integer` raises an uncatchable internal error. A
  `Date` returned as `Datetime`, a `Long` or `Double` returned as `Decimal`, and
  an `Id` returned as `String` stay unconverted in the variable that receives
  them, and the operations sfapex fails on such a value fail the same way.
- **Override errors follow method visibility.** A private or no-access method of
  another top-level class is invisible to a subclass, so `override` on a method
  of that signature reports "@Override specified for non-overriding method", and
  a method of that signature without `override` compiles. From API 65.0,
  `override void f()` with no access modifier reports "override methods require
  at least one of the following global, public, protected". A redeclared
  `getMessage()` in an exception class needs `override`; `toString()`,
  `hashCode()`, and `equals(Object)` do not.
- **Private methods dispatch by the declaring class's API version.** When the
  class declaring a private method is below API 61.0, its call runs a method of
  the same signature on the runtime class. At 61.0 and above the private method
  runs. aer always ran the private method.
- **Only `global` members and types are visible across namespaces at compile
  time.** Package classes were exempt, and checks skipped namespaced code. Code
  in one namespace now gets "Method is not visible: void ns.Type.m()", "Variable
  is not visible: ns.Type.f", or "Type is not visible: ns.Type" for a non-global
  member or type of another. Two packages sharing a namespace also see
  `@NamespaceAccessible` members. A subscriber method with the signature of a
  non-global package method needs no `override`, and `override` on it is
  "@Override specified for non-overriding method". In a namespaced org, messages
  name a type with its namespace, as the org does.
- **Overrides run through `Exception` and `Object` variables.** With `Exception
  e = new MyException('m')`, `e.getMessage()` returned the stored message rather
  than running the class's override of `getMessage()`. The override now runs,
  also when another namespace makes the call and the override is `public`. A
  `public` `toString`, `hashCode`, or `equals` called from another namespace
  through an `Object` variable failed with "method X.toString is not accessible
  from Y" and now runs.
- **Exception state no longer collides with fields a user exception declares.**
  An exception class that declared a field named `message`, `cause`, or
  `statusCode` overwrote the exception's own value, so after `this.message =
  detail`, `getMessage()` returned the detail. `getMessage()`, `getCause()`, and
  the DML methods now keep their values, and the string form lists the declared
  fields: `FieldedException:[message=detail]: real`. An exception the same
  string has already output renders as `(already output)` followed by its
  message.
- **`String.valueOf` uses a `toString()` declared on an exception.** It ignored
  the method and printed `YException:[]: m`. It now prints the method's result
  followed by the message, `custom: m`, as concatenation and collections do.
- **An exception thrown by a user `toString()` propagates.** aer discarded it
  and printed the default form. `String.valueOf`, concatenation, `System.debug`,
  `String.format`, and printing a `List`, `Set`, or `Map` now raise it, and a
  collection stops printing at the first exception.
- **`String.join` prints what sfapex prints.** It called `toString()`, which
  sfapex does not. A user class now prints its type name whatever
  `toString()` returns, an enum its type rather than its constant (`Outer$Hue`),
  a record its fields (`{Name=x}`), a `PageReference` its URL
  (`/apex/Page?a=b`), and an exception
  `common.apex.runtime.impl.ExecutionException: <message>`. A `Cookie` or
  `ApexPages.Message` prints a Java class name and a hash code, and the hash
  code differs from the org's, which changes between runs. A failed cast to `Id`
  prints these forms too, such as `Invalid id: System.HttpRequest[Endpoint=null,
  Method=null]`.
- **`HttpResponse.toString()` and `Cookie.toString()` return sfapex's
  text.** They now return `System.HttpResponse[Status=OK, StatusCode=200]` and
  `System.Cookie[name=value;path=/;expires=-1;isSecure=false;isHttpOnly=false]`.
- **A `Map` finds SObject keys that changed after they were put.** A map stores
  a key under the hash it had when put, so after `insert` gave a key an Id,
  `get()` with a key taken from `keySet()` returned null. As in sfapex,
  `keySet()`, `values()`, `toString()`, `String.valueOf`, `equals()`, and
  `hashCode()` now store SObject and class keys again under their current
  hashes; `size()` and a `put` of another key do not. A copy made with `clone()`
  or the `Map` constructor held null values for a changed key and now holds the
  values, leaving the source map unchanged. SObject keys that have become equal
  merge into one entry with the first key and the last value. Class keys that
  have become equal stay separate.
- **`ActivityHistories` and `OpenActivities` subqueries work.** Selecting
  `Who.Name` or `Owner.Name` failed with "SObject ActivityHistory not found in
  schema". Each subquery now holds the tasks and events the record reaches: a
  task is history once closed, a timed event once started, and an all-day event
  once its date is before the running user's today. Contact and Lead reach
  theirs through `WhoId`, Account through `AccountId` and its contacts, and
  other objects through `WhatId`. Rows sort as in Salesforce when the query has
  no `ORDER BY`, and `Owner` reads as null. `Type` is `ActivityType`,
  `ActivitySubtype` shows the task or event subtype, and an insert that leaves
  `TaskSubtype` or `EventSubtype` unset stores the default.
- **Restricted activity subqueries and unqueryable objects raise sfapex's
  errors.** A user without View All Data or Modify All Data gets the uncatchable
  implementation restriction exception unless the query returns one parent row
  and the subquery has no `WHERE`, a `LIMIT` of at most 500, and the order
  `ActivityDate DESC` (`ASC` for `OpenActivities`), `LastModifiedDate DESC`. A
  query of `ActivityHistory`, `OpenActivity`, or another object that cannot be
  queried, such as `FeedPost`, reports "entity type FeedPost does not support
  query".
- **Flows can call External Service actions.** A flow with an `externalService`
  action failed to load. The action now runs in flow interviews and generated
  flow classes, and never throws on a status: `responseCode` holds the status, a
  declared response's body goes to the output named after its status (`2XX`,
  `5XXExc`), and any other body is the text output `defaultExc`. A body that
  does not map, a missing required input, a fraction for an integer input, and a
  failed callout take the fault connector with the platform's message. Reading
  an output of an action whose callout never returned raises the flow's error.
- **External Service registrations travel with packages.** `aer package create`
  stores them, and `aer test`, `aer exec`, and `aer server` generate their
  classes.
- **External Service classes record which members were set.** Each member `m` of
  a generated schema class and of an operation's request class has a `Boolean
  m_set`, null until `m` is assigned or deserialized, including as null. A
  callout's body carries only the members that were set, explicit nulls
  included, in declaration order. Apex that names the class of a registration
  declaring a range response fails to compile, and `Type.forName` of it raises
  `TypeException`. Registrations with `systemVersion` 9 load and generate no
  Apex enums, and a registration whose provider type is `DocumentProcessing`
  generates no classes.
- **Flow formulas support `MOD` and `CHR`, and work on escaped text as
  Salesforce does.**  A formula whose evaluation fails, such as a zero divisor
  or `VALUE` of text that is no number, is blank. A branch that does not run
  does not fail, and `AND` and `OR` stop at the argument that decides them.
- **Flow interviews run Collection Sort.**
- **A flow resource may use a name the generated code uses.** A variable named
  `String` raised `NullPointerException`, and a variable named `Record` or a Get
  Records element named `Date` made the generated class fail to compile. These
  flows now load and run.
- **A line break in a Text field is stored as a space.** Saving `'a\nb'` to a
  Text field such as `Account.Name` kept the line break. As in sfapex, each line
  break now becomes a space, a carriage return and line feed together count as
  one, and a tab stays. A custom metadata record's Text field does the same, and
  a Text Area field keeps its line breaks.
- **PostgreSQL can store text containing U+0000.** Such a string failed the
  insert with SQLSTATE 22021.
- **`aer test --default-duplicate-rules` adds a new scratch org's standard
  duplicate rules.** A project with no `duplicateRules` metadata had no active
  `DuplicateRule` rows, so a query for the Contact rule returned nothing. The
  flag registers the six rules: active `Standard_Account_Duplicate_Rule`,
  `Standard_Contact_Duplicate_Rule`, and `Standard_Lead_Duplicate_Rule`, and
  inactive `Standard_Person_Account_Duplicate_Rule`,
  `Standard_Rule_for_Contacts_with_Duplicate_Leads`, and
  `Standard_Rule_for_Leads_with_Duplicate_Contacts`. A `duplicateRules` file
  with the same object and developer name replaces one. Active rules fail a
  duplicate insert through Apex with `DUPLICATES_DETECTED` unless `allowSave` is
  set. Without the flag, the same six rows are reported, all inactive.
- **Standard matching rules report sfapex's matches and confidence.** Rules
  flagged records that the org saves. The standard rules now narrow candidates
  by match keys: for Account, company or website with city or ZIP; for Contact
  and Lead, an email, a phone present on both records, or a company. They ignore
  a blank state, drop `www.` from websites, and compare phone numbers by
  section. A blank first name is
  ignored in the email clause only when the new record leaves it blank.
  `CompanyName` compares the words of a company name by their first six
  characters, and a match reports confidence 100.0. These changes also apply
  without the flag to a project's rule that uses a standard matching rule or the
  `CompanyName` method.
- **A package's bare names resolve in its own namespace on another package's
  object.** A package can add a formula field, lookup filter, validation rule,
  or field set to another package's object and reach its own field through that
  package's lookups. A project in another namespace rewrote the bare name, so
  tests stopped at startup with "field other__Flag__c not found on Account", and
  `--skip-errors` did not help. The validation rule was also rejected by `aer
  package create` and at load with `field "Flag__c" does not exist on Account`,
  and the field set was reported as the other package's. All of these now
  resolve. A packaged validation rule is named `ns__Rule`, as in a subscriber
  org, and rules run in the order of their names without the prefix.
- **The language server follows method overrides and interface
  implementations.** Find references left out calls through a parent class or an
  interface, including a standard interface such as `Queueable`, and calls to
  the implementations of an interface method. It now includes a method's
  ancestors and descendants and excludes its siblings. Go to implementation
  returned the declaration of an interface or virtual method and now returns the
  methods with a body that can run. Rename left the implementations of a renamed
  interface method unchanged, which stopped the code compiling. It now renames
  every method in the hierarchy, and refuses a method the standard library
  declares.

## v1.4.49 — 2026-11-03

- **For-each loops that Salesforce rejects now fail to compile.** A loop
  variable that the collection's elements cannot be assigned to, such as an
  `Integer` over a `List<Long>` or an `Account` over a `Set<SObject>`, reports
  "Invalid loop variable type expected <element> was <variable>". `Trigger.new`,
  `Trigger.old`, `Database.queryWithBinds`, and a variable assigned from
  `getSObjects` are `List<SObject>`, so they need an `SObject` variable. A loop
  directly over a `Database.query` or `getSObjects` call takes any SObject or
  SObject list variable. A loop over an iterator, a map, or a primitive reports
  "Loop must iterate over collection: <type>". An `Integer` variable over a
  `getSObjects` call reports "Loop variable must be a generic SObject or List or
  a concrete SObject or List."
- **List assignments check element types.** `List<Integer> x = new
  List<String>()` compiled. A list whose elements cannot be assigned to the
  target's element type now reports "Illegal assignment from ..." in a
  declaration, an assignment, or a field initializer, and "Illegal conversion
  from ..." when returned. Field initializers are checked like variable
  initializers, so `static Integer v = 'x'` also fails to compile. A cast
  between two lists or two maps compiles only when either type can be assigned
  to the other.
- **Storing the wrong type in a list throws `TypeException`.** A store through a
  variable of a wider list type converted the value, so a `List<Integer>` stored
  1.5 as 1, and adding a `String` to a `List<Integer>` raised an error Apex
  could not catch. `add`, `set`, an index assignment, and `addAll` now throw a
  catchable `TypeException`, such as "Collection store exception adding Decimal
  to List<Integer>".
- **The list copy constructor uses the element type it names.** The copy took
  the source list's element type, and a source holding a narrower element type
  produced a list containing the source list as its only element. The copy now
  has the named element type and holds the source's elements.
- **A `List<Contact>` argument selects a `List<SObject>` overload.** A method
  overloaded on `List<Object>` and `List<SObject>` ran the `List<Object>`
  overload. A list argument now selects the overload whose element type is
  closest to its own.
- **Custom lookups on Activity read as `LookedUpFromActivity`.** The child
  relationship of a custom lookup on Activity was a `List<Activity>`, and
  `getChildSObject` returned `Activity`. As in sfapex, the relationship is
  now a `List<LookedUpFromActivity>`, its records are `LookedUpFromActivity`
  records, and `getChildSObject` returns `LookedUpFromActivity`. Custom Activity
  fields that are not formulas are also fields of `LookedUpFromActivity`,
  `OpenActivity`, and `ActivityHistory`.
- **A Create quick action sets its target record type.** `performQuickAction`
  ignored the action's `targetRecordType` and inserted the record with no record
  type, and `getTargetRecordTypeId` returned the same placeholder Id for every
  action. The new record now takes the named record type, replacing any
  `RecordTypeId` the request's record sets, null included, as in sfapex.
  `getTargetRecordTypeId` returns its Id, or null for an action that names none.
  A `targetRecordType` that does not exist is reported as an error in the
  action's metadata.
- **Quick action predefined value formulas can read blank fields.** A formula
  such as `BLANKVALUE(Account.Phone, "n/a")` failed with "field 'Account' not
  found" when the field on the context record was blank. A blank field now gives
  a blank value.
- **A `Date` bound against a `Datetime` field compares as midnight GMT.** `=`
  matched any value on that GMT day, `>` and `<=` compared with 23:59:59, and a
  bound `List<Date>` or `Set<Date>` under `IN` or `NOT IN` matched no rows. As in
  sfapex, the `Date` now compares as midnight GMT for every operator and for
  each element of a bound list or set, in inline SOQL, `Database.query`, and
  `Database.queryWithBinds`. The running user's time zone does not change the
  result.
- **Apex tests number auto-number fields as sfapex does by default.** Test
  records took numbers from the org's counter, and a test method's records
  continued from the numbers its `@TestSetup` records took. Tests now number each
  field from the org's next number plus 100000 without consuming the org's
  counter, and `@TestSetup` and each test method start again from that number.
  To take numbers from the org's counter, set `enableGaplessTestAutoNum` to false
  in `settings/Apex.settings`. The `startingNumber` of an auto-number field or
  Name is now read from metadata. Without one, a custom object's auto-number Name
  starts at 0 and an auto-number field at 1.
- **`JSON.serialize` omits static fields.** Serializing an Apex object wrote each
  static field its class declares with a null value. Only instance fields and
  properties are now written.
- **`Case.ClosedDate` is set when a save closes a case.** The field was never
  set. A case inserted closed now gets its `CreatedDate`, and a case closed by an
  update gets that update's `LastModifiedDate`. Saving a case that was already
  closed keeps the value, and reopening the case clears it. As in Salesforce, the
  record passed to `insert` keeps a null `ClosedDate`, so query the case to read
  the value.
- **User-mode updates reject queried read-only fields that hold a value.** An
  update of a record queried with a field such as `Opportunity.IsClosed` or
  `WebCart.TotalTaxAmount` succeeded. As in sfapex, a user-mode update or
  upsert of such a record now fails with "Operation failed due to fields being
  inaccessible", naming the field, whatever field permissions the user holds.
  A read-only field is left out of this check only when it is calculated, an
  autonumber, an address or geolocation compound, or the object's name field, or
  when the query returned it as null.
- **`System.currentPageReference()` and `ApexPages.currentPage()` return the same
  default page.** Before a test set a current page, a parameter put through
  `System.currentPageReference()` was lost, so `ApexPages.currentPage()` could
  not read it. Both methods now return one page whose parameters ignore case. As
  in sfapex, that page has no URL: `getUrl()` is null, `String.valueOf`
  renders `System.PageReference[null]`, and `getRedirect()` is true.

## v1.4.48 — 2026-11-02

- **Regular expressions no longer fail with "Regex too complicated" on a
  loaded machine.** `replaceAll`, `replaceFirst`, and patterns with lookarounds
  or backreferences were limited to 2 seconds of matching, so a pattern that
  passed when run alone could fail when other work slowed the machine. The
  limit now counts matching steps, so the same pattern gives the same result
  regardless of machine load.
- **`ISBLANK` and `BLANKVALUE` in flow formulas treat only null or empty text
  as blank.** `ISBLANK` of empty text was false, so a flow that set a default
  with `IF(ISBLANK(TEXT(Picklist__c)), ...)` left the field blank, since
  `TEXT()` of a blank picklist is the empty string. `BLANKVALUE` treated text
  of only spaces as blank. Both now match Salesforce: empty text is blank, and
  text of only spaces is not.
- **Custom setting records print their fields.** `String.valueOf` of a record
  returned by `getOrgDefaults`, `getValues`, or `getInstance` printed
  `Type:{}`. It now lists the fields the record holds, null ones included, in
  the order Salesforce uses, and `getPopulatedFieldsAsMap` returns the same
  fields in the same order. `getInstance` now returns every field of the
  setting, a custom setting's describe lists `SetupOwnerId` right after
  `Name`, and an org default inserted without a `SetupOwnerId` is named with
  its 15-character Id.
- **`PermissionSetAssignment` requires a permission set or group.** An
  assignment whose `PermissionSetId` was null or omitted, with no
  `PermissionSetGroupId`, was saved, so a test that assigned a permission set
  the org lacks continued without it. The insert now fails with
  `INVALID_CROSS_REFERENCE_KEY`, "We can't save this assignment because there's
  no permission set ID or permission set group ID.", as in sfapex.
- **Unknown `DataWeaveScriptResource` types fail to compile.** Apex naming a
  DataWeave script the org does not define compiled and failed only when the
  script ran. It now fails with "Invalid type:
  DataWeaveScriptResource.<name>", as in sfapex.
- **A method returning a class named like a standard object can be called
  directly.** `aer package create` failed to type check
  `PaymentGatewayFactory.create().getName()` when `create()` returns a package
  class named `PaymentGateway`, reporting "Method does not exist or incorrect
  signature". The return type now resolves to the class in the namespace of
  the class that declares the method.

## v1.4.47 — 2026-11-02

- **Formula field arguments may be wrapped in parentheses.** A validation rule
  such as `VLOOKUP(($ObjectType.W__c.Fields.Name), ($ObjectType.W__c.Fields.Name), (Name))`
  failed every save with "invalid VLOOKUP field reference", and a
  parenthesized field in `ISCHANGED`, `PRIORVALUE`, `ISPICKVAL`, `CASE`,
  `TEXT`, `ISBLANK`, or `PICKLISTCOUNT` was misread. These parentheses are now
  read as grouping, as in Salesforce. A `VLOOKUP` whose arguments name an
  unknown object or field, or fields of different objects, is reported as an
  error when the schema is loaded, and `ISCHANGED` or `PRIORVALUE` of
  something other than a field fails instead of returning false or null.
- **`Formula.builder()` renders a record's Id fields as 18-character Ids.** A
  formula built with `Formula.builder()` that returns the record's `Id` or a
  lookup field, alone or in a concatenation, now returns the 18-character Id,
  as sfapex does. Formula fields and global variables such as
  `$Organization.Id` and `$User.Id` keep the 15-character Id.
- **`performQuickAction` accepts a custom lookup as a Create action's
  `targetParentField`.** An action whose `targetParentField` named a custom
  lookup such as `Origin_Widget__c` failed with "target parent field ... does
  not exist"; only standard parent names such as `Account` worked. In a
  namespaced org or package, the custom fields an action's
  `targetParentField` and predefined values name now take the namespace, so
  those actions can be performed there too.
- **`??` on a Number field yields a `Decimal`.** `(rec.Number__c ?? 0)` was
  typed `Double`, so calling a `Decimal` method on the result, such as
  `divide`, failed with an uncatchable "method not found: Double.divide". A
  compound assignment such as `rec.Number__c += x` on a null Number field
  also threw `NullPointerException` before evaluating `x`, which Apex does
  only for `Integer`, `Long`, `Double`, and `Boolean` targets. Both now match
  sfapex.
- **Flows can test a Get Records element that stores its records in a
  variable.** A decision that referenced such an element by name failed with
  "Variable does not exist". As in Salesforce, the element's name now reads
  as true when it found a record and false when it found none, for a single
  record and a collection alike.
- **Flows store whitespace-only text written to a lookup field as null.** A
  Text formula result such as `IF(cond, Owner, " ")` assigned to a lookup
  field failed the save with "StringException: Invalid id: ". Text that is
  blank or only whitespace is now stored as null, as in Salesforce.

## v1.4.46 — 2026-10-31

- **`QuickAction.performQuickAction` saves records.** `performQuickAction`
  and `performQuickActions` returned a successful result without saving
  anything, for any action name. A Create action now inserts its target
  object, sets the parent field to the context record, and fills unset fields
  from the action's predefined values; an Update action saves the record.
  Under `allOrNothing`, a failed save rolls back every request and throws a
  `DmlException`; with `allOrNothing` false, the failure is reported on the
  result. An unknown or wrongly cased action name, a null or mistyped record,
  or a missing context record raises the uncatchable `UnexpectedException`,
  as in sfapex.
- **Event start and end fields are derived on save.** An Event inserted with
  `ActivityDateTime` and `DurationInMinutes` saved with `StartDateTime` and
  `EndDateTime` null, and an update recalculated none of these fields. As in
  sfapex, `StartDateTime` and `EndDateTime` sent on a save set
  `ActivityDateTime` and `DurationInMinutes` before the triggers run, and the
  start, end, and `ActivityDate` are derived from the stored fields after
  them.
- **Business hours observe the holidays of `BusinessHoursSettings`.** The
  `<holidays>` entries were dropped, so `BusinessHours.isWithin` returned true
  on a holiday and `nextStartDate`, `add`, `addGmt`, and `diff` counted
  holiday hours. Each holiday is now stored as a `Holiday` row and closes the
  business hours it lists, including daily, weekly, monthly, and yearly
  recurring holidays. Deleting a holiday that business hours use fails with
  `DELETE_FAILED`, and a settings file that Salesforce refuses to deploy is
  rejected.
- **Rich text area values are saved in the form Salesforce saves them.** A
  value was saved exactly as written. It is now rewritten as sfapex
  rewrites it: tags balanced and lower-cased, disallowed elements and
  attributes removed, and `<br/>` read back as `<br>`. A value a before
  trigger assigns is saved the same way, and the length limit applies to the
  rewritten value. Saved text values and `String.trim()` keep a no-break space
  at either end and remove control characters.
- **`String.unescapeHtml4` and `unescapeHtml3` decode every HTML 4.0
  reference.** They decoded only `&lt;`, `&gt;`, `&quot;`, and `&amp;`, so an
  apostrophe saved as `&#39;` in a rich text value stayed encoded. They now
  decode named, decimal, and hexadecimal references as Salesforce does, and
  `escapeHtml4` and `escapeHtml3` write characters such as `é` and `€` as
  references.
- **Dates and times format by the user's locale and language.** Locales
  other than twelve took the `Datetime.format()` pattern of another locale
  with the same language, chosen at random, so under `en_AU` `Datetime.parse`
  could reject text `format()` had just returned. Every `LocaleSidKey` now
  has its own layout, and AM/PM markers, era text, and day periods follow the
  user's `LanguageLocaleKey`. `User.LocaleSidKey` and `User.LanguageLocaleKey`
  accept only the values Salesforce accepts, `--locale` rejects an unknown
  locale, and the locale and language a transaction started with stay in
  effect after the running user is updated.
- **Language settings that turn off ICU locale formats are honored.** An org
  whose `Language.settings` sets `enableICULocaleDateFormat` to false, and
  any class saved at API 44.0 or earlier, now formats and parses dates,
  times, and numbers with Salesforce's pre-ICU formats, so
  `Datetime.parse('03/26/2014 10:00 AM')` no longer throws `TypeException` for
  an `en_US` user of such an org. `Datetime.formatLong()` uses each locale's
  layout and time zone names, and SOQL week literals start on the day
  `toStartOfWeek()` returns.
- **A run of `a` in a datetime format pattern renders one AM/PM marker.**
  `'h:mm aa'` rendered `3:30 PMPM`; it now renders `3:30 PM`, as in sfapex.
- **Contact, Lead, and person account names include the middle name and
  suffix.** With `NameSettings` enabling them, `Name` now joins the non-blank
  `FirstName`, `MiddleName`, `LastName`, and `Suffix`, as in sfapex.
  `What.Name` and `Who.Name` now reflect a rename made by an update.
- **`$User`, `$Profile`, and `$UserRole` formulas filter correctly in SOQL.**
  A checkbox formula such as `OwnerId = $User.Id` read true when selected but
  matched no record in a `WHERE` clause. The filter now reads the running
  user's values, including after `System.runAs`.
- **`$Setup` checkboxes read false when no setting record applies.** A
  validation rule such as `NOT($Setup.Setting__c.Flag__c)` did not fire
  because the checkbox read null. A hierarchy custom setting inserted during
  a transaction is now seen by later rules in it, and a savepoint rollback
  discards setting values it removed.
- **Formula date comparisons compare calendar days.** `CloseDate = TODAY()`
  could be false on the right day, and a checkbox formula could read
  differently in `SELECT` and in `WHERE`. `DATETIMEVALUE` now returns a
  Datetime, parses text as `yyyy-MM-dd HH:mm:ss` in GMT, and raises an error
  for text that does not parse. `Formula.builder().build()` rejects
  `ISBLANK` of a checkbox or picklist field with sfapex's messages.
- **`VLOOKUP` in a validation rule does not find records of the same DML
  chunk.** An insert of two records with the same `Name` failed on the second
  under a `VLOOKUP` uniqueness rule. As in sfapex, a rule reads the chunk's
  records as they were before the chunk was saved. An upsert now inserts the
  new rows of each 200-row chunk before updating its existing rows, and
  `getDmlIndex` on an upsert error reports the row's position instead of 0.
- **Blank strings set in a before trigger read null in the after trigger.**
  A `''` assigned to a Text or Picklist field in a before trigger reached the
  after trigger's `Trigger.new` as `''`, so a comparison with
  `Trigger.oldMap` reported a change.
- **`User.UserType` and Task and Case `IsClosed` are derived on save.** They
  appeared in `getPopulatedFieldsAsMap()` before insert, so a DML wrapper that
  checks `isCreateable()` on each populated field rejected the records.
- **SOQL `IN` lists match 15-character Ids.** A bound `List<String>` or
  `Set<String>`, or a literal `IN` list, holding a 15-character Id matched no
  record.
- **`ORDER BY`, `MIN`, and `MAX` on a parent's picklist sort by the value
  set.** `ORDER BY Parent__r.Grade__c` sorted the values alphabetically; it
  now uses the order the values are defined in, as for a field of the queried
  object.
- **Compound fields read from child subqueries.** A Location field selected
  in a subquery read null, and an Address field raised `SObjectException`.
  Both now return their `System.Location` and `System.Address`, including
  when selected through an alias such as `c.MailingAddress`.
- **Query locator subqueries read their bind variables.** A bind in a child
  subquery of `Database.getQueryLocator` bound as null or took the value of
  another bind, so the subquery returned no rows or failed with "IN operator
  must be used with an iterable expression".
- **`@IsTest(SeeAllData='true')` opens org data.** A string value was ignored.
  The value is now accepted as a Boolean or a string in any case, and a
  method's `SeeAllData=false` no longer overrides a class's `SeeAllData=true`.
- **`Messaging.sendEmail` fails messages with an unresolved org-wide email
  address.** An `orgWideEmailAddressId` that named no record was accepted. It
  now fails with `MALFORMED_ID`, `INVALID_CROSS_REFERENCE_KEY`, or
  `INVALID_ID_FIELD` as in sfapex. The body is checked before the
  recipients, and every invalid address is reported as its own
  `SendEmailError`.
- **An inserted `EmailTemplate` carries the org's namespace.** In a run with
  a default namespace, `NamespacePrefix` was null, so a query filtered on it
  returned nothing.
- **`get()` on a describe map retries without the executing namespace
  prefix.** In namespace `ns`, `fields.getMap().get('ns__name')` and
  `Schema.getGlobalDescribe().get('ns__account')` returned null; they now
  return the field and object as in sfapex.
- **A class named like a standard object shadows it in its namespace.** `aer
  package create` failed on a package with a class such as `PaymentGateway`
  with "Method does not exist or incorrect signature". As in sfapex, the
  bare name is the class, `Schema.PaymentGateway` is the object, and a SOQL
  `FROM` clause still names the object.
- **Calls passing an object for a primitive parameter fail to compile.**
  Passing a class instance, enum value, SObject, collection, or `Object` to a
  `String`, `Integer`, `Boolean`, `Id`, or `Date` parameter was accepted. It
  now reports "Method does not exist or incorrect signature", or "Constructor
  not defined" for a constructor, as in sfapex.
- **`Decimal.setScale` and `divide` round ties to even by default.**
  `31.085.setScale(2)` returned `31.09` and `1.divide(8, 2)` returned `0.13`;
  they now return `31.08` and `0.12`, as in sfapex.
- **Integers and Longs add to and subtract from a Time as milliseconds.**
  `Time.newInstance(1, 0, 0, 0) + 3600000` produced a String; it now returns
  `02:00:00.000Z`. A null number added to a Date, Datetime, or Time raises
  `NullPointerException`, and arithmetic with operand types sfapex
  rejects is a compile error.
- **Casting an `Object` holding a String to `Datetime` or `Date` throws
  `TypeException`.** aer parsed Strings shaped like dates, while sfapex
  throws "Invalid conversion from runtime type String to Datetime".
- **Type names print `Object` type arguments as `ANY`.**
  `Map<Id, Map<String, Object>>.class.toString()` now returns
  `Map<Id,Map<String,ANY>>`, as do `getName()`, `String.valueOf`, and
  `StubProvider` parameter types. `Type.forName('Map<String,ANY>')` resolves,
  and `Type.forName` of a nested generic equals its class literal.
- **Stubbed Datetime parameters receive a Date argument as a Datetime.** A
  `StubProvider` reported `Date` in `listOfParamTypes` for a call passing a
  Date to a Datetime parameter. A Date argument also now selects a Datetime
  overload over an `Object` overload.
- **`System.assertEquals` compares long concatenated Strings by content.**
  Two equal Strings of 16,384 or more characters built by concatenation were
  reported unequal by `System.assertEquals`, `Assert.areEqual`, and
  `Object.equals`.
- **Two null String fields read through a relationship concatenate.**
  `kid.Account.Site + kid.Account.Description` threw `NullPointerException`
  instead of returning `'nullnull'`.
- **A superclass reads its own property when a subclass declares a field of
  the same name.** The superclass's methods read the subclass's field until
  the property was assigned.
- **A `List<String[]>` passes to a `List<List<String>>` parameter
  unchanged.** The method received a one-element list holding the caller's
  list.
- **Flows call Apex actions from managed packages.** A flow action naming
  `ns__Class` failed with "Invalid type: ns__Class.Response", and a Get
  Records filter whose value is a global such as `$Label.Name` or `$User.Id`
  failed with "Variable does not exist".
- **PostgreSQL storage runs aggregate queries over parent fields.**
  `SELECT MIN(Parent__r.Field__c) FROM Child__c` without `GROUP BY` failed
  under `--db postgres://`. Inserting an Account or Contact whose name holds
  a lone surrogate no longer fails with "invalid byte sequence for encoding
  UTF8".

## v1.4.45 — 2026-10-29

- **`JSON.serialize` raises `JSONException` for types it cannot serialize.**
  A `Pattern`, `Matcher`, `Url`, `HttpRequest`, `Type`, `SObjectType`,
  `Savepoint`, `PageReference`, iterator, or another type sfapex cannot
  serialize produced aer's internal representation of the value instead of
  an error. It now raises `System.JSONException` naming the type as sfapex
  does. Exceptions follow the calling class's API version: from API 63.0,
  serializing any exception raises "Type unsupported in JSON". In an earlier
  class, an exception of the `System` namespace raises "Apex Type unsupported
  in JSON: System.MathException", and any other exception serializes as an
  object holding only the fields its class declares, without the message,
  line number, or stack trace. The system objects sfapex does serialize now
  have its shape: a
  `DescribeFieldResult` as the REST field describe, the
  `Messaging.InboundEmail` classes with every property including nulls, tab
  describes, `Database.Cursor` as its query Id, `Auth.JWT` with its `iat`,
  `nbf`, `exp`, and `jti` claims, the email message classes, `Location`
  coordinates as doubles, and a `Blob` as base64.
- **Two-argument `Type.forName` resolves namespaced custom objects.**
  `Type.forName('pkg', 'Widget__c')` returned null while
  `Type.forName('pkg__Widget__c')` resolved; both now return the object, as
  do `'pkg.Widget__c'` and `'Schema.Widget__c'` and the object's share, change
  event, and platform event objects. A name that already carries the prefix,
  or a standard object with any namespace argument, returns null as in sfapex;
  `Type.forName('System', 'Account')` returned `Account`. The one-argument
  form now finds a change event, history object, or feed object that no code
  had referenced yet.
- **Two-argument `Type.forName` follows the calling class's API version.**
  From API 60.0, `Type.forName('Schema', 'Account')` returns null, as in
  sfapex; it returned `Schema.Account`. In a class saved at API 59.0 or
  earlier, it still resolves like `Type.forName('Schema.Account')`, and now
  also ignores a namespace argument for a name qualified by another namespace
  (`Type.forName('Database', 'System.Url')` is `System.Url`). In an org without
  a namespace, it finds a type declared with no namespace from a dotted name
  or from the namespace joined to the name (`Type.forName('Garage', 'Car')` is
  `Garage.Car`). The one-argument `Type.forName('ns.Widget__c')` now resolves
  to `ns__Widget__c`, and `Type.forName('ns.Account')` returns null.
- **`Datetime.newInstance` no longer hangs on Windows on December 31 of a leap
  year.** `Datetime.newInstance(2020, 12, 31, 12, 0, 0)` never returned for a
  user in a time zone such as `America/Los_Angeles`.
- **Quick action references evaluate in Apex.** `QuickAction.Log_Visit`,
  `Schema.Visit__c.QuickAction.Add_Contact`, `Visit__c.QuickAction.Add_Contact`,
  and `QuickAction.Visit__c.Add_Contact` failed at runtime. They now evaluate
  to the action's name (`'Log_Visit'`, `'Visit__c.Add_Contact'`), with the
  object carrying its namespace, and an unknown action or object is the
  compile error sfapex reports. Packages built with `aer package create`
  now keep their quick actions.
- **A field read on a primitive value is a compile error.** `s.Foo` on a
  `String` or `d.year` on a `Date` reports "Variable does not exist", as
  in sfapex.
- **Calls through an interface or parent class run the overload that type
  declares.** A call `checker.matches('x')` through an interface declaring only
  `matches(Object)` ran a `matches(String)` overload the implementing class
  added, and failed when that overload was private. Calling a private overload
  whose parameter types exactly match the arguments from another class now
  fails to compile with "Method is not visible", as in sfapex.
- **A subclass with no sharing keyword takes its parent's sharing mode.** A
  subclass of an `inherited sharing` class always ran with sharing at API 67.0
  and later, even when called from a `without sharing` class; it now runs in
  its caller's mode. A package-private method reached through a global
  interface implemented by an ancestor class is now callable from another
  namespace, and a Visualforce page finds a controller property declared on a
  parent class instead of reporting "Unknown property".
- **A static `@Future` method called through an interface runs
  synchronously.** aer raised `AsyncException` "@future methods must be
  static". As in sfapex, the method runs at the call, is not deferred to
  `Test.stopTest()`, and does not count against `Limits.getFutureCalls()`.
- **`Metadata.Operations.retrieve` returns a value for every custom metadata
  field.** Fields the record leaves unset were omitted from the record's
  `values` list; they are now present with a null value.
- **A permission set group's summary permission set carries its custom
  permissions.** After `Test.calculatePermissionSetGroup`, `SetupEntityAccess`
  has a row for each custom permission the group's component permission sets
  grant, so a query of `SetupEntityAccess` by custom permission finds the
  group. A deleted `PermissionSetGroupComponent` no longer grants its
  permission set's permissions to the group's members.
- **User-mode upsert requires Create permission to write fields.** A user with
  Edit but not Create on an object could upsert records that all had an Id.
  As in sfapex, the upsert now throws the inaccessible-fields `DmlException`
  naming the written fields, or reports them on the failed `UpsertResult`
  with `allOrNone` false.
- **User-mode upsert on a key field the user cannot read throws
  `SObjectException`.** As in sfapex, the call fails with "Field
  <Object>.<Field> is inaccessible in this context", whatever `allOrNone`
  says, and saves no record.
- **`Security.stripInaccessible` strips the fields of parent records set
  through relationships.** With `CREATABLE`, `UPDATABLE`, or `UPSERTABLE`, a
  parent set as `contact.Account = new Account(Site = 'x')` kept fields the
  user could not write. They are now removed and listed by
  `getRemovedFields()` under the parent's object name.
- **Casting an `Object` holding a non-integer number to `Integer` or `Long`
  throws `TypeException`.** A cast of an `Object` holding a `Decimal`,
  `Double`, or `Long` to `Integer`, or a `Decimal` or `Double` to `Long`,
  truncated the value. As in sfapex, it throws "Invalid conversion from runtime
  type", even for a whole number.
- **Formulas compute numbers as Salesforce does.** Formula arithmetic now
  keeps the scale of its operands (`2.50 * 2.0` is `5.000`) with 39
  significant digits, and the `^` operator is supported. A division by zero
  or a non-finite result makes a formula field null (false for a checkbox),
  fails a validation rule with "Invalid (Division by zero)", fails a workflow
  rule with `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY`, and adds a
  `FormulaRecalcFieldError` from `Formula.recalculateFormulas`.
  `FormulaEval` returns an `Integer`, `Long`, or `Double` for those return
  types and throws `System.FormulaEvaluationException` for a division by
  zero.
- **Decimal division keeps the scale Apex gives it.** `999.99 / 31` lost its
  trailing rounded zero, `10.00 / 2` printed `5` instead of `5.00`, and a
  quotient close to a whole number was rounded to it.
- **`toLabel` in `ORDER BY` raises a catchable `QueryException`.** A dynamic
  query sorting by `toLabel(field)` stopped the transaction with an
  uncatchable database error. It now throws "Invalid aggregate function:
  toLabel", and inline SOQL fails to compile with the same message.
- **`List.sort()` orders lists of mixed types as sfapex does.** A list whose
  elements are of different types, or a `Comparator` that is not a total
  order, now sorts into the same order as in sfapex. After a list is
  printed, serialized, hashed, or compared, sorting values of different types
  raises the `UnexpectedException` sfapex raises, and its Ids are held as
  18-character Strings. `==`, `!=`, and `equals` between an `Object` and a
  String holding a valid Id compare them as Ids.
- **Anonymous Apex top-level variables follow field rules.** A nested block may
  declare a local with the same name as a top-level variable, and declaring a
  top-level variable twice reports "Duplicate field".
- **Records queried with address or geolocation compound fields can be
  saved.** An update of a record queried with `BillingAddress` or a custom
  address field failed with "unsupported type apexvalues.Address", and a
  queried geolocation overwrote a latitude or longitude component assigned
  after the query.
- **Event has its `EventRelations` child relationships.** A subquery such as
  `(SELECT Id FROM EventRelations)` on `Event` failed to compile, and an
  `EventRelation` inserted without a `Status` now saves `New`.
  `Attachment.Description` and `ContentVersion.Description` can be filtered
  in a query.
- **Package formulas resolve parent relationships from the lookup field
  name.** A package formula such as `Next_Leg__r.Visit__r.Name` could fail to
  load with "relationship not found" when another lookup's child relationship
  had the same name.
- **`aer package create` builds the schema `aer test` loads.** Source that
  `aer test --default-namespace` loaded failed under `aer package create` or
  built a different schema: an Event or Task validation rule on a custom
  Activity field, a validation rule in an object folder with no other files,
  a `MiddleName` or `Suffix` reference on Contact, and an
  `objects/ns__Widget__c` folder beside `objects/Widget__c` now all load the
  same way in both commands. A Contact formula on `MiddleName` now evaluates
  in `aer test`.
- **`aer package mock` handles Person Account orgs and name settings.** A mock
  of a package with Contact custom fields in an org with Person Accounts
  failed validation on the `__pc` fields copied to Account. Those fields are
  now derived from the Contact field, a package formula naming `MiddleName`
  or `Suffix` no longer fails validation, the reference check runs before the
  slower org queries, and a missing standard field is reported as an org
  feature aer did not detect instead of a missing field permission.

## v1.4.44 — 2026-10-27

- **`System.schedule` computes the next fire time of every cron expression.**
  An expression shape aer did not recognize, such as an hour range, could
  report a `NextFireTime` in the past. Fire times are now computed like sfapex
  computes them, in the running user's local time: on a DST fall-back day an
  hourly schedule no longer fires twice in the repeated hour, and a fixed hour
  that a spring-forward transition skips fires on the next day that has that
  hour. An expression that never fires raises `AsyncException`, and a seconds
  or minutes field that names more than one value is rejected with
  `StringException`, as in sfapex.
- **Local times keep the time zone the transaction started with after the
  running user's `TimeZoneSidKey` is updated.** As in sfapex, date and
  time conversions in the same transaction still use the original time zone,
  while `UserInfo.getTimeZone()` reads the updated record.
- **Local times skipped or repeated by a daylight saving time change resolve
  as in sfapex.** A time that a forward transition skips is read with the
  offset before the transition, and a time that a backward transition repeats
  is read as its second occurrence. `Datetime.newInstance(2027, 3, 14, 2, 30,
  0)` in `America/New_York` returned 06:30 GMT and now returns 07:30 GMT. The
  same rule applies to `Datetime.valueOf`, `Datetime.parse`, Date to Datetime
  conversion, and JSON dates.
- **`JSON.deserialize` no longer moves a date back a day when daylight saving
  time starts at midnight.** In a time zone such as `America/Santiago`,
  deserializing `"2024-09-08"` into a Date, a Date field, or a class field
  returned 2024-09-07, so a record copied through `JSON.serialize` and
  `JSON.deserialize` lost a day. Date strings are now read as calendar dates
  without the user's time zone.
- **A Date converted to a Datetime for a `th_TH` user carries the Buddhist
  era.** When a Date is assigned to a Datetime variable, passed to a Datetime
  parameter, cast to Datetime, or put into a `Map<String, Datetime>` under a
  `th_TH` user, `yearGmt()` of the result now returns the year plus 543, as
  in sfapex. `yearGmt()` of `GMT.today()` converted to a Datetime returned
  2026 while `GMT.today().year()` returned 2569.
- **`Database.update` throws `ListException` for a list that names the same
  Id twice.** The `update` statement threw "Duplicate id in list", but
  `Database.update` saved every row. As in sfapex, it now throws before
  saving any row, with `allOrNone` true or false.
- **SOQL accepts Date binds before 1700.** A query rejected every Date bind
  before 1700 with `QueryException`. As in sfapex, only a February 29
  that the Gregorian calendar does not have is rejected, including inside
  a `List` or `Set` bind and an inline `IN :collection`.

## v1.4.43 — 2026-10-27

- **`Messaging.sendEmail` renders the bodies of a message sent with
  `setTreatBodiesAsTemplate(true)`.** The merge fields in the subject and
  bodies were sent and saved on the `EmailMessage` and `Task` unrendered. The
  subject, plain text body, and HTML body are now rendered as
  `Messaging.renderEmailTemplate` renders a body, with the target object as
  the recipient and the `whatId` as the related record, and the rendered
  values are written back onto the message. As in sfapex, a `templateId`
  on the same message is ignored and rendering counts no SOQL query. A body
  that fails to render fails its message with
  `EMAIL_TEMPLATE_PROCESSING_ERROR`, reported in message order alongside
  validation failures, and leaves that message's fields as authored.

## v1.4.42 — 2026-10-26

- **Sent emails are saved as `EmailMessage` activities.**
  `Messaging.sendEmail` with `saveAsActivity` stored only a `Task`, with a
  fixed `ActivityDate` of 2025-07-17 and `Type` `Email`. As in sfapex with
  Enhanced Email, each saved `SingleEmailMessage` now inserts an
  `EmailMessage` with an `EmailMessageRelation` row for the sender and for
  each To, Cc, and Bcc address, and an email with a target object also gets
  a completed `Task` (subject `Email: <subject>`, `TaskSubtype` `Email`,
  today's `ActivityDate`) that the `EmailMessage`'s `ActivityId` names.
- **`Messaging.renderEmailTemplate` renders Lightning template merge
  fields.** Merge fields such as `{{{Recipient.LastName}}}` were returned
  unchanged. A body with no complete classic `{!Object.Field}` merge field is
  now rendered as sfapex renders it: `Recipient` is the `whoId`, `Sender`
  the running user, `Organization` the org, and any other prefix the `whatId`'s
  object. Values are formatted as sfapex formats them (checkboxes as 1 or
  0, 15-character Ids, short dates, currency amounts with the symbol or, in a
  multi-currency org, the ISO code). An unrecognized prefix, a malformed merge
  field, mismatched braces, a `whoId` that is not a contact, lead, or user, an
  empty body list, or more than ten bodies raise
  `EmailTemplateRenderException`, and each rendered body counts as one SOQL
  query.
- **`EmailMergeFieldService.getMergeFields` returns merge field labels.** It
  returned an empty `mergeFields` list for every object. It now returns the
  labels an object's email templates offer, in the order Salesforce returns
  them, and raises `ConnectApiException` for a null or empty list, an empty
  name, or a name that matches no object the running user can read.
- **Manual shares are deleted when a record's owner changes.** Salesforce
  deletes every share row with `RowCause` `Manual` when `OwnerId` changes,
  including one granted to the new owner, while rows with an Apex sharing
  reason are kept. A before update trigger still sees the Manual rows and an
  after update trigger sees none. aer kept them. A queue owner now also gets
  an `Owner` share row with `All` access on every sharing model, as in
  Salesforce. A custom object whose internal and external sharing models are
  both Public Read/Write no longer has a `__Share` object, so a reference to
  it does not compile, as in sfapex.
- **`LastViewedDate` and `LastReferencedDate` are kept per user.** Both fields
  were null on every record and `FOR REFERENCE` was ignored, so
  `WHERE LastViewedDate != null` returned nothing. Inserting or updating a
  record now sets both for the user who saved it, a `FOR VIEW` query sets both
  for each record it returns, and a `FOR REFERENCE` query sets
  `LastReferencedDate`. Another user reads null until they do the same.
  `RecentlyViewed` lists only the running user's records and leaves out
  deleted records until they are undeleted.
- **Custom settings are readable through permission set and profile
  grants.** A user could not read a custom setting granted by a permission
  set's or profile's `customSettingAccesses` entry, and View All Custom
  Settings was ignored. Either grant now gives read access, as in sfapex.
  The setting describes as not createable, updateable, or deletable for that
  user, and user-mode DML on it fails with "DML operation <OP> not allowed".
- **Permission set accesses create `SetupEntityAccess` rows.** A permission
  set's class, page, flow, app, custom metadata type, custom setting, and
  external data source accesses now each create a `SetupEntityAccess` row,
  where only custom permissions did before. `SetupEntityType` is computed
  from the entity `SetupEntityId` names, so inserting a row for an Apex class
  no longer fails with `REQUIRED_FIELD_MISSING`. `FlowDefinitionView` has a
  row for each flow, a custom app's `AppMenuItem` has `Type` `TabSet` and an
  `ApplicationId` that matches its grant, and DML on `OrgWideEmailAddress` is
  rejected, as in sfapex.
- **`Security.stripInaccessible` keeps queried null fields populated.** A
  queried field with a null value that `stripInaccessible` kept was missing
  from `getPopulatedFieldsAsMap()` and was not sent as an explicit null when a
  clone was inserted. sfapex keeps it, so, for example, inserting a clone
  with a copied null `RecordTypeId` fails with `INVALID_CROSS_REFERENCE_KEY`
  on an object with record types. aer now does the same.
- **`getPopulatedFieldsAsMap()` returns Id values for Id and lookup fields.**
  A queried record's map held a String until the field was read through its
  accessor and an Id afterwards, so two maps of the same record could compare
  unequal. The map now always holds an Id, as `get()` returns.
- **`clone()` keeps queried null formula values.** Reading a cross-object
  formula field whose queried value was null threw "formula dependency Account
  missing Id in query results" after `clone()`, and after `clone(true)`
  returned the parent's current value. Both now return the queried value, as
  in sfapex.
- **Nulls deserialized from JSON clear fields on update.** An update of a
  record built by `JSON.deserialize` with a field set to null left the stored
  value unchanged. sfapex clears the field, and aer now does too.
- **A DML statement on a list of mixed SObject types counts once.** An
  `insert`, `delete`, or `undelete` of a list holding several SObject types
  added one to `Limits.getDmlStatements()` for each type. It now counts as one
  statement, as in sfapex.
- **Assigning `Database.query` to a single SObject throws on zero or several
  rows.** Assigning the result to an existing local variable stored the list
  when it did not have exactly one row, and assigning it to a static field
  turned no rows into null. Both now throw `QueryException` with "List has no
  rows for assignment to SObject" or "List has more than 1 row for assignment
  to SObject".
- **Inserting a `FeedAttachment` updates its post.** A `Content` attachment
  makes a `TextPost` or `LinkPost` a `ContentPost` and sets its
  `RelatedRecordId` to the first attached `ContentVersion`, and a `Link`
  attachment makes a `TextPost` a `LinkPost`. Each attached file, and the file
  of a `FeedItem` inserted with a `RelatedRecordId`, is shared with the post's
  parent record.
- **Comments on custom object feed items succeed.** Commenting through
  ConnectApi on a feed item posted to a custom object record failed with
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`. `FeedComment.ParentId` now
  accepts custom object records, and it is set from the comment's `FeedItem`
  on every insert instead of being left null.
- **Inserting a `CollaborationGroup` makes the owner a member.** As in
  sfapex, the owner is added as an Admin member, so
  `CollaborationGroupMember` finds the membership and `MemberCount` is 1. Only
  `ConnectApi.ChatterGroups.createGroup` added it before.
- **`UserRecordAccess` fields work in dynamic queries and subqueries.**
  `Database.query('SELECT Id, UserRecordAccess.HasReadAccess FROM Account')`
  returned a null relationship, a lowercase `userrecordaccess` failed with
  "Didn't understand relationship", and a subquery selecting the fields
  returned null values, or a Double instead of a Boolean.
- **Child subqueries sort picklists by value set order and put nulls first.**
  An `ORDER BY` on a picklist in a relationship subquery sorted
  alphabetically, and a `DESC` sort put nulls last. Subqueries now order a
  picklist by its value set, as top-level queries do, and put nulls first
  unless `NULLS LAST` is given.
- **`EntityDefinition` filters on `QualifiedApiName` resolve local names.**
  In namespaced code, `WHERE QualifiedApiName = 'Widget__mdt'` found no row
  for `ns__Widget__mdt`. The value is now resolved in the executing namespace
  first, as in sfapex, for `=`, `!=`, `<>`, `IN`, and `NOT IN`.
- **A variable named like an object no longer enables that object's
  feature.** A local, parameter, or field named, for example,
  `networkMember` enabled Experience Cloud as though the code referenced
  `NetworkMember`.
- **`aer exec` type checks namespaced enums.** With a default namespace, a
  top-level enum referenced by its plain name failed with "Variable does not
  exist" or "Invalid type" in `aer exec`, while `aer test` accepted it.

## v1.4.41 — 2026-10-26

- **SOQL week date literals start the week on the running user's locale's
  first day.** `THIS_WEEK`, `LAST_WEEK`, `NEXT_WEEK`, `LAST_N_WEEKS` and the
  other week literals started every week on Sunday, including in semi-join
  subqueries, while `Date.toStartOfWeek()` followed the locale. Both now use
  the first day sfapex uses for each `LocaleSidKey`. `toStartOfWeek()`
  also started the week on Monday for every locale except six US English
  ones. The week now starts on Sunday for 88 locales, including `ja_JP`,
  `th_TH`, the `zh` locales, `es_MX`, `pt_BR` and `fr_CA`, on Saturday for 14
  locales, including `ar_AE`, `ar_EG` and `ps_AF`, and on Monday for the rest.
- **`TODAY` and `Date.today()` are correct on a day that skips midnight.** In
  a time zone whose daylight saving time starts at midnight, such as
  `America/Santiago`, `TODAY` and the other day literals matched the last hour
  of the previous day, and `Date.today()` and `System.today()` could return
  the previous date. The day now starts at its first valid local time, and
  `Date.today()` returns the current local date.
- **`System.runAs` counts toward the DML limits.** As in sfapex, switching
  to a saved user is one DML statement, and a user that has not been inserted
  adds the statement and row that save it. A `LimitException` is thrown at the
  151st statement, and `Limits.getRunAs()` returns the DML statement count
  instead of 0. A runAs block does not count as uncommitted work, so a callout
  inside it is still allowed.

## v1.4.40 — 2026-10-25

- **A bootstrap profile whose user license is missing no longer stops
  startup.** A `Profile` in a bootstrap database can keep the org's
  `UserLicenseId` without the matching `UserLicense` row. aer then failed to
  set the license of the profile's permission set and did not start. The
  profile's license is now looked up by the license name in the profile
  metadata, and the profile's permission set gets that license. When aer
  defines no license by that name, the permission set's `LicenseId` is left
  empty.
- **An External Service operation with an inline JSON request body generates
  an `_IN_body` type.** The body type of an OpenAPI 3 operation whose request
  schema is defined inline was named `<Operation>_Request_Body`, so Apex that
  references it by the name Salesforce generates did not compile. It is now
  named `<Operation>_IN_body`, as in Salesforce, for example
  `ExternalService.BookingWebhook_Onlinex20Bookings_IN_body`.

## v1.4.39 — 2026-10-25

- **Picklist values a before trigger assigns are saved in normalized form.**
  A multi-select picklist value set in a before insert or before update
  trigger, such as `'beta;;ALPHA;'`, was saved as written, where a value
  passed directly to DML is saved with the configured casing and in value
  order. The trigger's value is now saved as `'Alpha;Beta'`, and a value
  holding only separators (`';'`) is saved as null. Trigger.new in the after
  triggers holds the saved value, so the after triggers no longer see a
  field change that did not happen.
- **`Datacloud.FindDuplicates` and `FindDuplicatesByIds` throw when an object
  has no active duplicate rules.** Both returned empty results. As in sfapex,
  they now throw `System.HandledException`: "No duplicate rules are defined
  for the Account object." when the object has no rules, and "No active
  duplicate rules are defined for the Account object type." from
  `findDuplicates` when all its rules are inactive. `findDuplicatesByIds`
  names the object by its `EntityDefinition.DurableId` and uses the first
  message in both cases. Duplicate rules in the source, active or inactive,
  can now be queried from `DuplicateRule`.
- **Undeleting a parent restores a cleared lookup without running the child's
  validation rules.** When a lookup with a "Clear the value of this field"
  delete option was restored by undeleting its parent, a validation rule on
  the child object could reject the restore. The restore now skips child
  validation rules, as the clearing on delete does, and later updates of the
  child still run them.
- **A private virtual method dispatches to a subclass's method before API
  61.0.** In a class saved with API version 60.0 or earlier, a subclass
  method with the same signature as a private virtual method declared in a
  different outer class was not called; the base class's method ran instead.
  The subclass's method now runs, as in sfapex. Classes at API 61.0 and later
  are unchanged.
- **`Case.OwnerId` describes its reference targets as `Group`, then `User`.**
  `getReferenceTo()` listed `User` first, so code that reads the first
  target got `User` where sfapex returns `Group`.
- **A future method or scheduled job counts static values in its heap.**
  `Limits.getHeapSize()` inside a future method or a scheduled job run by
  `Test.stopTest()` left out the Strings and collections held in static
  variables shared with the caller. It now includes them, drops them when the
  job clears them, and still leaves out the caller's local variables.
- **`Contact.DoNotCall` and `Lead.DoNotCall` require an explicit field
  permission.** A Standard User could read and edit both fields without a
  `FieldPermissions` row. As in sfapex, the fields are now inaccessible until
  a permission set grants them.

## v1.4.38 — 2026-10-23

- **String positions count UTF-16 code units, and `substring` runs in
  constant time.** `indexOf`, `lastIndexOf` and the other search methods
  returned byte offsets, and `substring`, `left`, `right`, `mid` and the
  padding methods counted code points, so positions in a string with
  non-ASCII or supplementary characters disagreed with Salesforce. Every
  String method, including the code point methods and `getChars`, now counts
  UTF-16 code units, as sfapex does. A loop that cuts a long string into short
  pieces with `substring` or `charAt` took time proportional to the square of
  its length (4 seconds for 17,857 substrings of a 250,000-character string);
  each call now takes constant time. The offset argument of `abbreviate`, the
  two-argument `indexOfChar` and `lastIndexOfChar`, and the 16-bit truncation
  of `String.fromCharArray` are implemented. A String can hold a lone
  surrogate: joining a high and a low half forms one character,
  `Blob.valueOf` and URL encoding write it as `?`, and a saved field stores
  U+FFFD. A `Matcher` position or region that falls between the halves of a
  pair reads the low half alone instead of raising an error Apex could not
  catch, and `Pattern.split` drops trailing empty strings.
- **`Limits.getCpuTime()` charges loop iterations and arithmetic as an org
  does.** A loop iteration or an Integer operation was charged about a third
  of a method call, where an org charges a twentieth, and a Long operation
  was charged like an Integer one.
- **Named regex groups are numbered by position.** Java numbers every
  capturing group by the position of its opening parenthesis, named or not.
  After the first `find()`, with non-default transparent or anchoring bounds,
  for a pattern with lookarounds or backreferences, and in
  `String.replaceAll`, aer numbered named groups after all unnamed groups, so
  for `'"(?:token|(?<other>\\w+-\\w+))":("[^"]*")'` the second `find()`
  returned the value's position from `start(1)` and -1 from `start(2)`.
  `group(n)`, `start(n)`, `end(n)`, `$n` replacements, `\n` backreferences and
  the formula `REGEX()` function now number groups as Java does.
- **A record from `newSObject` prints like a Salesforce record.** A record
  built with `SObjectType.newSObject(Id)` printed without its Id in
  `String.valueOf` and `System.debug`, and did not compare equal by its
  string to a record built with the same Id by a constructor; the
  `RecordTypeId` of `newSObject(recordTypeId, loadDefaults)` and a platform
  event's `EventUuid` were left out the same way. A record from
  `newSObject(null, true)` now prints every field of its object in describe
  order, a null one as null, before and after insert, while
  `getPopulatedFieldsAsMap()` holds only the fields the defaults filled in.
  A clone of such a record prints every field except those `clone()` clears.
  The person name fields print together as Salutation, FirstName, LastName,
  MiddleName, Suffix, and the compound `Name` of Contact, Lead and User is
  left out. `clone()` no longer clears `SystemModstamp`, which sfapex
  keeps.
- **A trigger that re-queries a parent sees its recalculated roll-up.** When
  a child DML changed a roll-up summary field, a SOQL query of the parent in
  the parent's after-update trigger returned the roll-up value from before the
  recalculation while `Trigger.new` held the new value. The query now returns
  the recalculated value, as on sfapex, and a child subquery returns the
  child's saved rows.
- **The newest list custom setting record with a shared Name can be
  updated.** A list custom setting accepts several records with the same
  Name, and sfapex lets the newest of them be updated. aer failed the
  update whenever another record had the Name, comparing Names
  case-insensitively, and `getInstance(name)` returned the oldest record. An
  update now fails with `FIELD_INTEGRITY_EXCEPTION` only when a newer record
  has the record's final Name, compared case-sensitively; `getInstance` and
  `getValues` return the newest exact-case match; and `getAll` throws the
  `ListException` "Row with duplicate Name at index: N" when two records share
  a Name. Within one statement, an insert fails each row that repeats an
  earlier row's Name, an update fails every row whose final Name another row
  ends on, and an upsert fails existing rows that end on the Name of one of
  its new rows.
- **A class literal names the class of its leading type.** sfapex
  compiles a class literal whose dotted name names no type as the class of the
  leading segments that do: `X__c.SObjectType.class` is `X__c.class`,
  `Account.Name.class` is `Account.class`. aer reported "Invalid type", or
  "Variable does not exist" for a method called on the literal. It now
  accepts these literals, and rejects the ones the compiler rejects.  A dotted
  name such as `Account.Name` or `Contact.Account` is no longer accepted as an
  SObject type, and `DisplayType.class.getName()` returns `Schema.DisplayType`.
  In a namespaced org, code in namespace `ns` can name an External Service
  class `ExternalService.Service`.
- **A generic class literal of a custom object carries its namespace.** In a
  namespaced run, `List<Custom__c>.class` was the Type `List<Custom__c>` while
  a `StubProvider` received `List<ns__Custom__c>` for the same parameter, so a
  stub library that keys recorded calls by `String.valueOf(paramTypes)` never
  matched an expectation built from the literal. List, nested List, Map, Set
  and array class literals now carry the namespaced object name and equal the
  `Type.forName` result. Comparing a `StubProvider`'s parameter types with a
  `List<Type>` in `System.Assert.areEqual` no longer raises "Comparison
  arguments must be compatible types".
- **A field set member whose path crosses a lookup describes the related
  field.** For a member such as `Account.Name` on a Contact field set,
  `getSObjectField()` returned null, so `getDescribe()` on the result threw a
  `NullPointerException`. It now returns a token that describes the related
  object's field, and `getType()` and `getLabel()` report that field's type
  and label; `getFieldPath()` keeps the path. As on Salesforce, the member's
  token is not equal to the field's own token, and a set or map keyed by the
  field's token does not find it. A field set member serializes to JSON as
  `dbRequired`, `fieldPath`, `label`, `required`, `type` and `typeApex`, in
  that order.
- **`aer package mock` captures permission sets and permission set groups as
  `aer package create` stores them.** A mocked package's permission sets
  lacked the description, license, session activation setting,
  ViewAllFields, user permissions, tab settings, record type visibilities and
  custom metadata type access, and permission set groups were not captured.
  `aer package mock` now retrieves the package's permission sets and groups
  and stores them as `aer package create` does. A package's permission set
  group was loaded twice, with two companion permission sets, and when a
  subscriber permission set shared a package permission set's name, a package
  group's member resolved to either one from run to run. Each group now loads
  once, and a bare member name resolves within the group's namespace. `aer
  package unpack` writes permission set groups and every permission set
  element the source loader reads.

## v1.4.37 — 2026-10-22

- **Insert and update triggers run in chunks of 200 records.** An insert or
  update of more than 200 records saved every record before the first chunk's
  after triggers ran, so an after trigger of a 450-record insert counted 450
  records in every chunk where sfapex counts 200, 400 and 450. Each chunk now
  runs its before triggers, is saved, and runs its after triggers, workflow
  rules and after-save flows before the next chunk starts.  Under all-or-none,
  a record that a trigger or validation rule fails no longer stops the
  operation at that record: the other records of its chunk are saved and run
  their after triggers, the chunk is rolled back, the later chunks run, and the
  `DmlException` names every failed record. A workflow field update is saved
  after the re-fired before update triggers run, so a query in those triggers
  does not see the new value. `getDmlIndex()` on the exception
  `Database.update` throws reports the failed row instead of 0.
- **`NetworkMember`, `User.IsPortalEnabled`, `FeedItem.NetworkScope` and
  `FeedItem.Visibility` exist only with Experience Cloud.** The schema defined
  all four in every run, so code that checks for them to tell whether
  Experience Cloud is on always took its Experience Cloud branch. They are
  now added with the Experience Cloud feature, along with the
  `Network.NetworkMembers` child relationship. The feature is enabled
  automatically when Apex references `NetworkMember` or one of the fields in
  a SOQL `SELECT` or `WHERE` clause, an SObject initializer or a field token,
  when the source contains Network metadata, or when a source profile carries
  an Experience Cloud user license. Without the feature, a ConnectApi post
  reports the requested visibility, a stored feed element reads as
  `InternalUsers`, and the post header has no " to <org> Only" trailer, as in
  an org without Experience Cloud.
- **`Matcher` honors transparent and anchoring bounds.**
  `useTransparentBounds(true)` and `useAnchoringBounds(false)` were stored and
  ignored, so every search ran on the input sliced to the region:
  `(?<![a-z])tok` found `tok` in `xtok` with a transparent region starting at
  1, where sfapex finds nothing, and `^` and `$` matched at the region edges
  with anchoring bounds off. Lookahead, lookbehind and word boundaries now see
  the input outside a transparent region, and `^` and `$` match only at the
  ends of the input when anchoring bounds are off. `start()`, `end()`,
  `group()` and `split()` with a lookaround pattern returned wrong positions
  for non-ASCII input; they now return character indexes.
- **`Matcher.hitEnd()` and `requireEnd()` report the last operation.**
  `hitEnd()` was true only when the returned match reached the end of the
  input, and `requireEnd()` was never true. As in sfapex, `hitEnd()` is now
  true when the last `find()`, `matches()` or `lookingAt()` read the end of
  the input at any point, including a failed `find()` that tried every start
  position, and `requireEnd()` is true when an anchor or word boundary matched
  because the input ended. Code that searches a long text in pieces can use
  them to re-run a match that touches the edge of a piece.
- **A replacement naming a group that does not exist throws
  `StringException`.** `String.replaceAll`, `String.replaceFirst`,
  `Matcher.replaceAll` and `Matcher.replaceFirst` expanded `$2` with one
  group to nothing or left it as text, and read `$12` as group 12 where Java
  reads group 1 followed by a literal `2`. A group number past the group
  count, an unknown group name, a malformed `${...}`, a `$` with no reference
  and a trailing backslash now throw `System.StringException` with Java's
  messages, and only when a match is replaced; an input without a match is
  returned unchanged.
- **Dynamic SOQL binds every local declared before the query.** A variable
  declared in a `for` or `for-each` loop body was "Variable does not exist"
  in a `Database.query` bind after the loop. As in sfapex, a bind now reads
  variables of exited blocks and loops with the value they last held, catch
  variables and switch type bindings, and null for a declaration that never
  ran or for a for-each loop variable after its loop. The last declaration of
  the name before the query wins, and such a local takes precedence over a
  field of the same name.
- **`FilteredLookupInfo.getControllingFields()` returns plain field names.**
  It returned every filter item's field as written, so a `$Source.Project__c`
  filter reported `$Source.Project__c`, a target-object field counted as
  controlling, and a `$Source` reference in `valueField` was left out. It now
  returns each `$Source` field once, without the prefix, sorted, and
  `isDependent()` is true only when there is one, as in sfapex.
- **A subscriber class can override a packaged abstract method whose
  signature names a package inner type.** The override failed to compile with
  "must implement the abstract method", or at run time with "parent class ...
  does not have a method named", whether the package came from a `.pkg` file
  or a source directory loaded with `@ns`. A call with null arguments on the
  subclass was also reported as ambiguous between the override and the
  abstract method it overrides. A subscriber class may also extend a packaged
  abstract inner class (`pkg.Outer.Inner`).
- **`System.scheduleBatch` returns the `CronTrigger` Id and scheduled jobs
  store `TimeZoneSidKey`.** `scheduleBatch` returned the `AsyncApexJob` Id;
  it now returns the `CronTrigger` Id, as in sfapex, and `System.abortJob`
  with that Id aborts the job and deletes the trigger.
  `CronTrigger.TimeZoneSidKey` read null; `System.schedule` stores the
  scheduling user's time zone and `System.scheduleBatch` stores GMT.
- **User and group photo URL fields are filled on insert.** `SmallPhotoUrl`,
  `FullPhotoUrl`, `MediumPhotoUrl` and the banner fields of a `User` or
  `CollaborationGroup` were null, so reading the running user's
  `SmallPhotoUrl` threw a `NullPointerException`. They now hold the default
  image URLs sfapex assigns by key prefix
  (`https://<domain>.file.force.com/profilephoto/005/F` and the like), and
  each user banner rendition carries its own size code (`B`, `E`, `D`).
- **Describing record types no longer creates a Master `RecordType` row.**
  After `getRecordTypeInfos()` or its `ByName`, `ById` or `ByDeveloperName`
  variants on an object with no active custom record types, a `RecordType`
  query for that object returned a row with DeveloperName `Master`, where
  sfapex returns no rows. Describe still reports the Master `RecordTypeInfo`.
- **`System.Assert.areEqual` compares a `List<Id>` with a `List<String>`.**
  It raised "Comparison arguments must be compatible types: List<Id>,
  List<String>". As in sfapex, Id and String are compatible as List element
  types and Map value types and incompatible as Set element types and Map
  key types. List elements are equal only when the String is the Id's
  18-character form, Map values holding an Id and its text are never equal,
  and `areNotEqual` on two Maps compares their values the way `==` does.
- **`Map.put` accepts a typed null and a null key renders its value.** A
  cast of a null value such as `(Integer) noValue`, or a safe-navigation call
  on a null receiver, failed `Map<String, Integer>.put` with "type mismatch:
  expected Integer, got null". A map holding `null => 1` printed as `{null=}`;
  it now prints `{null=1}`.
- **A chatter feed record can name its author.** Assigning `CreatedById`,
  `CreatedDate` or `LastModifiedById` on a `FeedItem` or another feed object
  failed to compile with "Field is not writeable" unless Set Audit Fields upon
  Record Creation was on. The feed objects describe these fields as
  createable, so the assignment now compiles and the insert keeps the values.
  Assigning a field that is createable and not updateable on a record that
  carries an Id now fails with "Field is not writeable", as in sfapex.
- **An Id can be assigned on `Site` and the other setup objects.**
  `new Site(Id = x)` and `s.Id = x` failed to compile with "Field is not
  writeable: Site.Id", as did Id assignments on `SiteDetail`,
  `CustomPermission`, `TabDefinition`, `AppTabMember`, `ColorDefinition`,
  `IconDefinition` and `RecentlyViewed`. The other fields of these objects
  stay read-only.
- **A variable named `sObjectType` shadows the `SObjectType` shorthand.**
  `sObjectType.fields.getMap()` on a `Schema.DescribeSObjectResult` variable
  or parameter named `sObjectType` read `fields` as an object name and
  failed. The member is now resolved through the variable.
- **`XmlStreamWriter.writeStartDocument` accepts a null encoding or
  version.** A null or empty encoding or version raised an error Apex could
  not catch. A null or empty encoding is left out of the declaration, a null
  or empty version writes `1.0`, and both null or empty write
  `<?xml version="1.0" ?>`, as in sfapex.
- **An integer formula result takes its field's scale.** A formula on a
  number field with two decimal places whose result is an integer literal,
  such as the `0` of `IF(BLANKVALUE(Goal__c, 0) = 0, 0, 1 / Goal__c)`, read
  `0`; it now reads `0.00`.
- **`JSON.deserializeUntyped` keeps one entry for a repeated key.** A JSON
  object repeating a key produced a map whose `keySet()` and iteration listed
  the key once per occurrence. The map now holds the key once, in the
  position of its first occurrence, with the last value.
- **`short` is a reserved identifier.** A variable, field, parameter or class
  named `short` now fails to compile with "Identifier name is reserved:
  short", as it does on Salesforce.

## v1.4.36 — 2026-10-21

- **Unqualified `Cache.Org` and `Cache.Session` keys use the default
  partition.** `Cache.Org.put('key', value)` failed with "Invalid Key, Key is
  not properly qualified" even in an org with a default cache partition. As in
  sfapex, a key without the `namespace.partition.` prefix now reads and
  writes the default partition, and throws `OrgCacheException` or
  `SessionCacheException` when no partition is the default. Malformed keys
  raise the same exceptions as the org in the same order: an empty or null key
  throws `Cache.InvalidParamException`, a dotted key without three parts throws
  "not properly qualified", and a key that is not ASCII letters and digits
  throws "Failed Cache.Org operation for key ...". The `Cache.Partition`
  `get`, `put`, `contains` and `remove` methods reject empty, null and
  non-alphanumeric keys the same way, and `Cache.Session.isAvailable()`
  returns false in a test.
- **Line items fill `ListPrice` and quotes, service contracts and work orders
  total their lines.** An `OrderItem` inserted with a `PricebookEntryId` now
  takes its `ListPrice` from the entry's `UnitPrice`, and an insert that sets a
  different `ListPrice` fails with `FIELD_INTEGRITY_EXCEPTION`.
  `OpportunityLineItem`, `QuoteLineItem`, `ContractLineItem`,
  `WorkOrderLineItem` and `ProductConsumed` read `ListPrice` from the entry's
  current `UnitPrice`. An `OpportunityLineItem` insert requires exactly one of
  `UnitPrice` and `TotalPrice` and derives the other, and inserts and updates
  raise the sfapex errors for a zero quantity, both prices, no price, and
  an update that changes both prices or both `Quantity` and `Discount`.
  Contract lines, work order lines and products consumed compute `Subtotal`
  and `TotalPrice`. A `Quote`, `ServiceContract` or `WorkOrder` sums its lines
  into `Subtotal` and `TotalPrice`, computes `Discount` from them, and adds
  `Tax` and `ShippingHandling` to `GrandTotal`; products consumed do not count
  toward a work order's totals. Quote sync removes opportunity line items the
  quote does not link to.
- **A new `ContentVersion` updates its file's title, description, type and
  size.** Inserting a `ContentVersion` with the `ContentDocumentId` of an
  existing file left `ContentDocument.Title` at the first version's title. The
  file now shows the `Title`, `Description`, `FileType`, `FileExtension` and
  `ContentSize` of its latest version, so a PDF version of a text file makes
  it a PDF. A version inserted without a `Title` or `Description` takes both
  from the file, as in sfapex.
- **Package code can read its own feature parameters by bare name.**
  `FeatureManagement` methods called from a package's code with the
  parameter's unqualified name raised `NoDataFoundException`, whether the
  package came from a `.pkg` file, a source directory loaded with `@ns`, or a
  source directory loaded with `--default-namespace`.  A package's feature
  parameters now carry its namespace, and a subscriber parameter with the same
  bare name stays a separate parameter.
- **A ternary with a query in both branches can assign to a single SObject.**
  `Account a = cond ? [SELECT ...] : [SELECT ...];` failed with "Illegal
  assignment from List<Account> to Account"; only a query paired with `null`
  was accepted. A query assigned to a single SObject variable of a different
  type, such as `Contact c = [SELECT Id FROM Account];`, now fails to compile
  with "Illegal assignment from List<Account> to Contact" instead of failing at
  run time.
- **`aer package create` accepts an inner class as an interface type
  argument.** A class declaring `implements Database.Batchable<Item>` with its
  own inner class `Item` passed `aer test` but failed `aer package create`
  with "Class must implement the method". Type arguments in an `implements`
  clause, including one in an abstract parent class, now resolve in the class
  that declares the clause.
- **The `Matcher` regex limit counts the characters a matcher reads.** A
  matcher on a region of an input over 1,000,000 characters threw "Regex too
  complicated". As in sfapex, the count accumulates over the characters
  `find()`, `matches()`, `lookingAt()`, `replaceAll()` and `replaceFirst()`
  read from the same input, and starts over only for a new input.
- **`Matcher` positions are character indexes for non-ASCII input.**
  `region()`, `find(start)`, `start()`, `end()`, `regionStart()` and
  `regionEnd()` used byte offsets, so they returned and accepted wrong
  positions in strings with accented letters, emoji or other non-ASCII
  characters. They now use the same UTF-16 indexes as `String` methods.
  `clone()` keeps the matcher's region.
- **`\\Q` in a regex is an escaped backslash followed by `Q`.** A pattern
  containing `\\Q` failed with "trailing backslash at end of expression", and
  `\\Qx\\E` failed with "Illegal/unsupported escape sequence"; a class
  compiling such a pattern in a static field failed to load. Inside `\Q...\E`,
  `\_` now matches a backslash followed by an underscore, as in Java.
- **The language server no longer crashes when a file outside the project is
  opened during startup.** Opening such a file while the server was rebuilding
  a project from its cached index could crash it with "concurrent map
  iteration and map write".

## v1.4.35 — 2026-10-20

- **Financial Services Cloud defines `FinancialAccountParty`,
  `PartyProfileAddress` and `PartyScreeningSummary`.** With Financial Services
  Cloud enabled, declaring one of these objects failed with "Invalid type",
  and `PartyProfile` had no `PartyProfileAddresses` or
  `PartyScreeningSummaries` child relationship. The three objects are now in
  the schema, along with `FinancialAccount` and the `Banker` and `BranchUnit`
  objects its lookups reference. Their child relationships are available on
  `PartyProfile`, `FinancialAccount`, `Account` (`FinancialAccountParties` and
  `PersonFinancialAccountParties`), `Contact`, `Applicant`, `User`, `Location`
  and `Product2`. The fields the Financial Services Cloud developer guide
  documents are included, such as `PartyScreeningSummary.ApplicantId` and
  `PartyProfileAddress.IsCurrentAddress`, `IsNegativeAddress`,
  `IsPermanentAddress` and `IsVerified`.

## v1.4.34 — 2026-10-20

- **`PartyProfile` has its identity child relationships.** With Financial
  Services Cloud enabled, `p.IdentityDocuments` and
  `p.PartyIdentityVerifications` on a `PartyProfile` failed to compile with
  "Variable does not exist", and subqueries on them were rejected. The
  `PartyIdentityVerification` object is now in the schema,
  `IdentityDocument` has the `PartyProfileId` lookup, and `PartyProfile` has
  both child relationships.

## v1.4.33 — 2026-10-20

- **Every failing validation rule is reported.** When several validation
  rules fired on one record, aer reported only the first. As in sfapex,
  the `DmlException` and the `SaveResult` of a partial insert or update carry
  every error: the rules with an error display field first, then the others,
  each group in rule name order. `getNumDml()` counts a row with several
  errors once, and the `getDml` methods read the row's first error.
- **`--faketime` applies to every timestamp Apex can read.** DML audit
  fields, SOQL date literals and formulas followed `--faketime`, but the
  `CreatedDate` and `CompletedDate` of `AsyncApexJob` records (including
  scheduled jobs and flex queue entries), approval `CompletedDate`, a
  converted lead's `ConvertedDate` and the new opportunity's `CloseDate`,
  merge reparenting, `Database.getDeleted` and `getUpdated` results,
  `ContentVersion` and `ContentNote` `CreatedDate`, metadata deploy results,
  recently viewed records, `UserRecordAccess`, the TOTP check, and soft
  deletes used the real time. They now use the fake time. The org is also
  set up at the fake time, so fiscal periods surround the fake date and the
  default user and profile are not created after the fake now. With
  `--integration-tests`, a `--faketime` value that is not RFC3339 is reported
  as an error instead of being ignored.
- **A hierarchy custom setting holds one record per owner.** aer saved any
  number of records for the same `SetupOwnerId`, so a test that inserted two
  org defaults passed in aer and failed in sfapex. An insert for an owner
  that already has a record, or an update that moves a record to such an
  owner, now fails with `DUPLICATE_VALUE` "duplicate value found:
  SetupOwnerId duplicates value on record with id: <owner Id>".
- **`getInstance` returns a record owned by the requested owner.** For an
  owner with no record, `getInstance(profileId)` returned a new record owned
  by the running user, and for a user with no record whose profile had one,
  `getInstance` returned the profile's stored record, Id included, so
  inserting it failed with "cannot specify Id in an insert call". As in
  sfapex, `getInstance` returns a new record with a null Id owned by the
  requested owner, with field values merged from the records above it, and
  fills the blank fields of an owner's own record from the lowest record
  above it that sets each field.
- **Datetimes carry the Buddhist era for a `th_TH` user.** For a user whose
  locale uses the Buddhist calendar, `yearGmt()` adds 543 to a Datetime's
  stored year when the Datetime was built in that user's context. aer marked
  only `Datetime.newInstance`, `newInstanceGmt` with year arguments and
  `Datetime.parse`. It now also marks `newInstance(Date, Time)`,
  `newInstanceGmt(Date, Time)`, `newInstance(Long)`, `valueOf` of a Long,
  `valueOfGmt(String)`, `Datetime.now()`, `System.now()`, queried Datetime
  fields, and Datetimes read by `JSON.deserialize`,
  `JSON.deserializeStrict` and `JSONParser`. `Datetime.valueOf(String)` reads
  the written year as a Buddhist year, as `Datetime.parse` does, and the
  `add` methods keep the era of the value they are called on.
- **A Date before 1582 keeps its calendar date when it becomes a
  Datetime.** Assigning a Julian-calendar Date to a Datetime, comparing the
  two, or reading it from a flow Date variable shifted the day, so Date
  1477-08-21 became Datetime 1477-08-12. A `th_TH` user reaches such dates
  with modern years, since `Date.newInstance(2020, 8, 21)` stores
  1477-08-21.
- **Password policies come from Security settings.**
  `Site.getPasswordPolicyStatement` returned a fixed sentence,
  `System.setPassword` checked the default policy whatever the org set, and
  `System.changeOwnPassword` read only the minimum length. All three now use
  the `passwordPolicies` complexity and `minimumPasswordLength` from
  `Security.settings`, defaulting to `AlphaNumeric` and 8, with Salesforce's
  messages. A `Security.settings` file with an unknown complexity, a
  non-numeric minimum length, or XML that cannot be parsed stops the load
  instead of being skipped.
- **`Site` methods return what sfapex returns outside a site.**
  `getPathPrefix` returned `/site`, the base URL methods returned
  `example.force.com` URLs, `getPrefix` returned `site`, and `isLoginEnabled`
  and `isRegistrationEnabled` returned true.  `getPathPrefix` and the
  `getBase*Url` methods return `""`, `getPrefix`, `getCurrentSiteUrl` and
  `getCustomWebAddress` return null, and `isLoginEnabled` and
  `isRegistrationEnabled` return false.
- **`Crypto` accepts the AES CBC algorithm names.** `AES128-CBC`,
  `AES192-CBC` and `AES256-CBC` are accepted as other names for `AES128`,
  `AES192` and `AES256`, matched exactly as sfapex does. Any algorithm
  name containing `GCM` in any case gets the GCM argument rules before the
  name is checked: `encrypt` and `decrypt` reject a caller-provided IV, and
  `decryptWithManagedIV` checks for a 12-byte IV.
- **Transaction security policy conditions compile and run.**
  `TxnSecurity.AsyncCondition` is available, and the Real-Time Event
  Monitoring objects a policy evaluates (`ApiEvent`, `ReportEvent`,
  `SessionHijackingEvent` and nine more) are in the schema, with every field
  assignable from Apex so a test can build its input. The `TxnSecurity.Event`
  constructor stored a null or Id argument as an empty string; it now
  converts each argument to its field's type. `new TxnSecurity.Event()` fails
  to compile with "Constructor not defined", `Type.newInstance()` of it
  throws, and an event prints as `Event:[...]`.
- **`Type.forName` finds stdlib classes named like an SObject.**
  `Type.forName('TxnSecurity.Event')` returned the `Event` SObject, and
  `Dom.Document`, `DataSource.Order` and similar names resolved the same way.
  A name qualified by a namespace other than `Schema` now resolves to the
  class, and `Type.getName()` spells a stdlib namespace as sfapex prints
  it (`dom.Document`).
- **`Formula.builder()` requires declared globals.** `build()` accepted any
  global variable; as in sfapex, a global whose
  `FormulaEval.FormulaGlobal` is not passed to `withGlobalVariables` raises
  `FormulaValidationException` "Field $System.OriginDateTime does not exist.
  Check spelling." `FormulaEval.FormulaGlobal.values()` returned an empty
  list and now lists all nine globals. `$System.OriginDateTime` returned the
  current time and is now 1900-01-01 00:00:00 GMT.
- **`MIN` and `MAX` handle blank arguments.** They skipped a blank argument.
  In a formula that treats blanks as zero, a blank field counts as 0, so
  `MAX(blank, -2)` is 0; in one that treats blanks as blanks, any blank
  argument makes the result blank.

## v1.4.32 — 2026-10-19

- **A partial save retries the saved rows with before and after triggers.**
  In `Database.insert`, `update` or `delete` with `allOrNone` false, a row
  that failed in a before trigger, in validation or in an after trigger made
  aer rerun only the trigger phase that failed, and a row that failed
  validation on update still ran the after-update triggers and caused no
  retry. As in sfapex, the attempt is rolled back and the rows that saved
  go through a new attempt with both before and after triggers, up to three
  attempts.  An update whose after triggers fail several rows reports each row
  in its `DmlException` with the row's index and Id; it reported only the first
  error, under the wrong row and Id.
- **`-f <ClassName>` runs only that class.** A bare `-f` value matched as a
  substring of `Class.method`, so `-f AccountTest` also ran
  `LegacyAccountTest`. A value that names a test class now selects that class
  alone; a value that names no test class still matches as a substring.
  `-f` and `--skip` also ignore case, as Apex names do, so `-f accesslevel`
  selects the same tests as `-f AccessLevel`.
- **A database exported from an org keeps its own Automated Process user.**
  aer recognized only the Automated Process user it creates itself, so the
  first time it opened an exported database it added a second Automated
  Process user and profile. aer now uses the org's user, and `$Profile`
  reads the Automated Process profile for that user.

## v1.4.31 — 2026-10-18

- **Serializing a value that contains itself raises `JSONException`.**
  `JSON.serialize`, `String.valueOf` and `System.debug` of a map that
  contained itself ended the aer process with a stack overflow, losing the
  rest of the test run. As on sfapex, serialization throws a catchable
  `System.JSONException` "Cycle detected. Multiple references to ...". A value
  referenced more than once without a cycle serializes in full each time.
  Related changes:
  - Equality and hashing of a collection that contains itself throw the
    uncatchable `System.LimitException` "Maximum stack depth reached"
    instead of crashing aer. Queued and batch job state, `clone(true)`,
    Platform Cache, DataWeave input and `Security.stripInaccessible` keep
    cycles and shared references instead of crashing aer. Platform Cache
    `get()` returns the instance `put()` stored.
  - `String.valueOf` and assertion failure messages render a map, list, set
    or object that already appeared earlier in the same string as
    `(already output)`. A user-defined object lists every instance field,
    including unassigned fields as null and inherited fields as
    `<BaseClass>.<field>`, sorted by name.
  - `JSONGenerator.writeObject` reports the same errors as `JSON.serialize`,
    with Jackson's "(through reference chain: ...)" suffix, and a pretty
    generator writes arrays on one line (`[ 1, 2 ]`). Control characters are
    escaped as uppercase `\u00XX`.
  - A SOQL bind whose collection element type cannot be compared with the
    field fails with "Invalid bind expression type of ANY for column of type
    String", at compile time for inline SOQL and at run time for dynamic
    SOQL. Inline `LIMIT` and `OFFSET` binds must be Integers.
- **A subquery row holds no parent record for a null lookup.** In a child
  relationship subquery that selects a parent field, a child whose lookup was
  null held an empty parent record. `getPopulatedFieldsAsMap` listed it,
  `JSON.serialize` wrote it, and DML on the deserialized record failed with
  "Field name provided, Account, is not field for Contact".
- **Business hours that end at 00:00 run until midnight.** A business day
  stored with an end time of 00:00, such as a 24-hour day (00:00-00:00) or
  18:00-00:00, was read as having no hours, and `BusinessHours.add` looped
  forever on a calendar where every day was stored that way; `--timeout` did
  not stop it. Subtracting business hours also skipped the current day's
  closing time, so Monday 20:00 minus one hour on a 9:00-17:00 calendar gave
  Friday 16:00 instead of Monday 16:00. A `BusinessHoursSettings` file that
  Salesforce refuses to deploy (no default calendar, a day whose start is not
  before its end, or a calendar with no open day) now stops loading with
  Salesforce's message instead of being skipped.
- **Flow Get Records compares a Date field with a Datetime value.** A filter
  such as `Start_Date__c <= $Record.Some_Datetime__c` failed with "Invalid
  bind expression type of Datetime for column of type Date". As in the Flow
  runtime, the Datetime is converted to its GMT date.

## v1.4.30 — 2026-10-17

- **`SObject.put()` rejects the fields sfapex does not let it set.**
  `put()` accepted every field the schema allowed, so putting
  `Account.CreatedDate`, `SystemModstamp`, `IsDeleted` or
  `PermissionSet.IsOwnedByProfile` succeeded where sfapex throws
  `SObjectException` "Field <name> is not editable".
- **A custom setting's system fields describe as not createable.** Inside
  `System.runAs`, a custom setting's `IsDeleted` described as createable, so a
  factory that puts every createable field failed with "Field IsDeleted is not
  editable". A platform event's fields now describe as not updateable.
- **`EntityParticle` `IsCreatable` and `IsUpdatable` match an administrator's
  describe.** Fields such as `Account.PhotoUrl`, `LastViewedDate` and
  `Case.ClosedDate` were reported creatable, and the audit fields were never
  creatable even with Set Audit Fields upon Record Creation on.
- **Edit access to a master record allows deleting its detail records.** A
  user with edit access to the master through a Public Read/Write default or
  an Edit share failed to delete a detail record under `with sharing` or
  `USER_MODE` with `INSUFFICIENT_ACCESS_OR_READONLY`. sfapex permits that
  delete.
- **A junction object's access follows both of its masters.** Access to a
  junction record followed one of its two masters, chosen at random. The
  primary master is now the first by relationship order, and a user's access
  to a junction record is the lesser of their access to its two masters, for
  `UserRecordAccess`, DML, and query results.
- **A Queueable enqueued from a Finalizer starts a new chain.** It inherited
  the finalized job's `MaximumQueueableStackDepth`, so in a test a chain could
  continue where Salesforce throws `AsyncException` "Maximum stack depth has
  been reached." The job gets the default depth of a new chain unless the
  Finalizer passes `AsyncOptions`.
- **Workflow rules, approval entry criteria and assignment rules evaluate
  `includes` and `excludes`.** A criterion on a multi-select picklist never
  matched, so such a rule never fired and such an assignment rule entry never
  assigned. `includes` matches when any listed value is selected, `excludes`
  matches when any listed value is not selected, and commas and semicolons
  both separate the listed values.
- **`Schema.getGlobalDescribe()` has no entries under bare local names.**
  `getGlobalDescribe().get('Widget__c')` returned `pkg__Widget__c`. As on
  sfapex, it returns null, even in code running in the `pkg` namespace;
  use the qualified name.
- **`JSON.deserialize` converts members whose JSON key differs in case from
  the field name.** A key `"data"` for a field declared as `Data` stored the
  value unconverted, so a `List<Entry>` field held maps and a `String` field
  held a number. `JSONParser.readValueAsStrict` had the same problem.
- **Maintaining a contact's direct `AccountContactRelation` fires
  `AccountContactRelation` triggers.** Inserting a contact or changing or
  clearing its `AccountId` ran no relation triggers, and reassigning the
  account deleted the old direct relation. As on sfapex, the old direct
  relation is kept as an indirect relation, and the relation DML runs before
  the contact's after triggers.
- **Flow fixes.**
  - A Get Records filter that compares with the output of an Apex action
    whose outputs are stored automatically failed with "identifier not found
    in binding".
  - An Assignment that uses Add on a list property of an Apex-defined variable
    failed with "Incompatible types in ternary operator" in a record-triggered
    flow, and stored the element in place of a list in other flows. Adding to
    a null list property now starts from an empty list.
  - A record-triggered flow in which a decision's branches each set a field of
    the same Apex-defined or record variable dereferenced null in every branch
    after the first.

## v1.4.29 — 2026-10-15

- **Running more than one test in a large codebase requires a license.**
  Without a license, when the code under test has more than 100 non-test
  classes, interfaces, enums and triggers, `aer test` runs only when exactly
  one test method is selected, and otherwise stops before running anything
  with a license error that names the count and the number of selected tests.
  The count covers the unnamespaced source, source loaded into a namespace,
  and the packages the run selects tests from, but not packages the run only
  depends on. A smaller codebase keeps the 100-test limit, and a test method
  that limit refuses is now counted as skipped instead of failed.
- **Re-updating a user after non-setup DML no longer fails with
  `MIXED_DML_OPERATION` when no restricted field changes.** An update that
  wrote `UserRoleId`, `IsActive`, `ForecastEnabled`, `IsPortalEnabled`,
  `Username` or `ProfileId` was restricted even when the value was the one
  already stored, as on a user carrying the fields from its insert or a query.
  As on sfapex, the update is restricted only when it changes one of
  those fields.
- **The one-argument `Id.valueOf` checks the checksum suffix only from API
  54.0.** A class saved at an earlier API version gets an 18-character Id with
  a mismatched suffix back unchanged. `Id.valueOf(String, Boolean)` checks the
  suffix at every version, and `JSONParser.getIdValue` does not check it at
  any version.
- **`JSON.deserialize` fills properties that declare no setter.** A member
  whose property declares only a getter, such as `String myProp { get; }`,
  stayed null. The value is now stored and the getter returns it.
- **A `LimitException` raised in a trigger ends the transaction.** It was
  wrapped in a catchable `DmlException`, or recorded as a failed `SaveResult`
  under `allOrNone=false`, so the code kept running and a later, unrelated
  query was reported as the one that exceeded the limit.
- **An inserted row that already carries an Id is left out of `Trigger.new`.**
  `Database.insert` ran such a row through the before-insert triggers, and a
  keyword `insert` of a list rejected the whole statement before any trigger
  ran. As on sfapex, the row is rejected before the triggers run and the
  other rows save through the before and after insert triggers; an
  all-or-none call then fails naming the rejected row and rolls back, and
  `getDmlIndex()` reports that row instead of 0.
- **Passing an inline query that returns no rows to an SObject parameter
  throws `QueryException`.** A call such as `deleteObject([SELECT ...], false)`
  instead ran another overload of the method, or failed with "isSuccess()
  called on non-object instance".
- **A lookup cleared by deleting its target can be written back.** As on
  sfapex, an update that writes the deleted record's Id back into the
  lookup the delete cleared on that same record succeeds; writing it into
  another lookup still fails with `ENTITY_IS_DELETED`. A before update trigger
  that deletes the target of the record's own lookup no longer fails the
  update with `ENTITY_IS_DELETED`; the lookup stays null.
- **A person account's contact receives `Phone`, `Fax`, `Description` and
  `OwnerId`.** These fields are copied to the contact when the account is
  inserted and whenever an update sets them, and the contact's
  `IsPersonAccount` reads `true`.
- **An element read from `Database.query` is typed `SObject`.**
  `Contact c = Database.query(q)[0];` and `... .get(0)` now fail to compile
  with "Illegal assignment from SObject to Contact", as on sfapex, for
  `query` and `queryWithBinds` alike. Assigning or casting the whole result to
  a `List<Contact>` still compiles.
- **`String.valueOf` of a trigger record lists every field.** A `Trigger.new`
  or `Trigger.old` record printed as an empty record, so code that skipped its
  logic when `String.valueOf(Trigger.new[0])` equaled
  `String.valueOf(Trigger.old[0])` skipped it on every update. The record now
  lists every field in describe order, nulls included, with custom formula
  fields last. A defaulted Number field now reads with the field's scale in
  insert triggers (`0.00` rather than `0`).
- **Method calls on a field of a null SObject member throw
  `NullPointerException`.** `!holder.account.Contacts.isEmpty()` with a null
  `account` failed with an error Apex could not catch. Reading a child
  relationship of a null member throws `NullPointerException`, a child
  relationship read through a null parent relationship returns an empty list,
  and `!`, `-` and `~` with a null operand throw `NullPointerException`.
- **A Date equals a Datetime at GMT midnight on that date.** `==`, `!=`,
  `equals()` and `System.assertEquals` compared the Date with the Datetime's
  date in the running user's time zone; the relational operators already
  compared them in GMT.
- **Field default values can read `$Organization` fields.** A default such as
  `$Organization.PostalCode` was stored as its literal text, and the insert
  failed with `STRING_TOO_LONG` on a short text field.
- **Builtin constructors given null arguments throw sfapex's exceptions.**
  `new ApexPages.Message(severity, null)` failed with an error Apex could not
  catch, and the four-argument form rejected its component id argument, which
  `getComponentLabel()` now returns. `XmlStreamReader`, `StandardController`,
  `StandardSetController`, `KnowledgeArticleVersionStandardController`,
  `Compression.ZipReader`, `Auth.AuthConfiguration`, `ApexPages.Action`,
  `VisualEditor.DataRow` and `VisualEditor.DynamicPickListRows` now accept or
  reject null arguments as sfapex does, with its messages.
  `VisualEditor.DynamicPickListRows` keeps the list it was given, and
  `VisualEditor.DataRow` has a three-argument form taking `selected`.
  `Test.testInstall` with a null handler throws `NullPointerException` "Null
  script passed into Test.testInstall()", and `Type.isAssignableFrom(null)`
  throws `NullPointerException`.
- **Indexing after a short-circuited safe navigation returns null.**
  `m.get(key)?.getDescribe().referenceTo[0]` failed with an error Apex could
  not catch when `m.get(key)` was null, and a method call on the result threw
  `NullPointerException`. Indexing any other null throws
  `NullPointerException`.
- **Expressions are evaluated once, in sfapex's order.**
  `new MyException(next())` and `obj.equals(next())` called `next()` more than
  once, `next().count += 1` called it three times, and `items[i()]++` called
  `i()` twice. A plain assignment evaluates its right-hand side before the
  target, and a compound assignment its target first. A constructor evaluates
  its arguments before running field initializers, and a child class's
  initializer sees a parent field as null when the child declares a
  constructor. `record.Field.addError(msg)` no longer reads the field, so it
  works on an unqueried field.
- **More invalid code is rejected at compile time.** Extending a class that is
  neither virtual nor abstract, subscripting anything but a List ("Expression
  must be a list type: Map<String,Integer>"), and indexing a List with a
  non-Integer ("List index must be of type Integer: Long") now fail to
  compile, as on sfapex.
- **Date and Time method results are typed.** `endDate.addMonths(-1) + 1`
  failed with "Illegal conversion from Integer to Date" when `endDate` was a
  parameter.
- **`AccountContactRelation` references enable contacts to multiple
  accounts.** A static reference to `AccountContactRelation` enables
  `AccountSettings.enableRelateContactToMultipleAccounts` when no Account
  settings file is loaded; every such reference failed with "Invalid type".
- **`OpportunityLineItem.Discount` and `Subtotal` are available.** Reading
  `oppLine.Discount` failed with "Variable does not exist: Discount".
  `Subtotal` is read-only in Apex. No profile has field permissions on either
  field unless the org's metadata grants them.
- **History, Feed, Share and ChangeEvent objects stay readable across test
  methods.** When such an object was first used inside a test method, later
  tests could read no rows from it, or fail depending on test order.
- **Delete and undelete errors report the right row.** A single-record delete
  after a three-row insert reported "First exception on row 2".
- **Flow fix.** A Get Records element in a namespaced flow that lists a lookup
  without the namespace and reads a parent field through the namespaced
  relationship (`ns__Parent__r.ns__Kind__c`) left the parent field out of the
  query, and the flow faulted with `CANNOT_EXECUTE_FLOW_TRIGGER`.

## v1.4.28 — 2026-10-13

- **Classes implementing a packaged interface compile when the interface names
  package types.** A class implementing an interface from a `.pkg` or an `@ns`
  source directory failed with "must implement the method" for each method
  whose signature names a package inner class (`ns.Outer.Inner`) or a package
  custom object (`List<ns__Item__c>`), although the class declared every
  method.
- **A class can use an inner type of a grandparent class by its simple name.**
  When `Leaf extends Middle extends Base` named `Base`'s inner class `Item` as
  `Item`, `Leaf` sometimes failed with "must implement the abstract method",
  depending on the order in which source files were parsed.
- **Null operands of compound assignment and bitwise operators throw
  `NullPointerException`.** `-=`, `*=`, `/=`, `&=`, `|=`, `^=`, `<<=`, `>>=`
  and `>>>=` with a null operand, and `&`, `|`, `^`, `<<`, `>>` and `>>>` with
  a null operand, failed with an error Apex could not catch.
- **Adding to a map's Set value inside a loop over that Set completes.** In a
  class saved at API 62.0 or later, a loop such as
  `for (String k : m.keySet()) { for (String v : m.get(k)) { m.get(k).add(...); } }`
  raised `FinalException`. As on Salesforce, after `keySet()`, `values()` or
  `toString()` is called on a map, each `Map.get` result is a separate
  reference to the stored collection: a loop raises only for a change made
  through the reference it iterates, a Set loop does not visit the added
  element, and a List loop does.
- **Decimal sums keep the digits of a quotient.** `20.00 - (0.01 / 2)`
  returned `20.00` instead of `19.995`. On Apple silicon, `Math.pow(10, -2)`
  returned `0.009999999999999983` instead of `0.01`.
- **Platform event publish callbacks are called only through the interfaces
  they implement.** A callback passed to `EventBus.publish` that implements
  only `EventBus.EventPublishFailureCallback` failed with "method not found"
  when `Test.stopTest()` or `Test.getEventBus().deliver()` delivered the
  event, and a success-only callback failed the same way on
  `Test.getEventBus().fail()`.
- **Sharing reasons longer than 40 characters can be saved as a share's
  `RowCause`.** A namespaced sharing reason failed the insert with
  `STRING_TOO_LONG`. `RowCause` is now a restricted picklist of the object's
  sharing reasons and Salesforce's platform values, with `Manual` as the
  default, and accepts `Manual` and the sharing reasons in any letter case. A
  platform value fails with `FIELD_INTEGRITY_EXCEPTION` on `RowCause`, "cannot
  insert sharing row with this cause" on `AccountShare` and "Specified value is
  reserved and cannot be used" on other shares, and any other value fails as
  an invalid restricted picklist value.
- **Custom buttons and links are queryable.** Every `WebLink` query returned
  no rows. Each button and link in the object metadata is now a `WebLink` row
  with the values Salesforce stores, visible to tests without `SeeAllData`. In
  a namespaced org, the object, `DeveloperName`, `NamespacePrefix`, and the
  custom objects and fields in the URL's merge fields carry the namespace.
  An invalid webLink file fails the load instead of being skipped.
- **Flow fixes.**
  - A Create Records element that saves the records of a record variable or
    record collection variable failed with "Record create '...' has no object
    specified". The records are saved in one statement and receive their new
    Ids; a failed row faults the element with the first failure's status code
    and message. `$Flow.FaultMessage` and the `FlowException` of an unhandled
    fault carry Salesforce's message for a failed create.
  - A flow that reads a field a field-limited Get Records element did not
    select, or a field Apex did not query on records it passed into the flow,
    faults with "The flow failed to access the value for <reference> because
    it hasn't been set or assigned." A record-triggered flow that does so fails
    the save with `CANNOT_EXECUTE_FLOW_TRIGGER`.
  - A query that binds the list `Flow.Interview.getVariableValue` returns
    throws `System.UnexpectedException` "Bad rightOperand type", naming the
    `IN` or `NOT IN` operator, as Salesforce does.
  - A Collection Filter whose condition logic is a formula returned the whole
    collection. It now keeps only the items for which the formula is true.
  - Contains, StartsWith and EndsWith record filters with a variable value
    matched nothing, and a scheduled flow's start filters with these operators
    matched only the exact value. The value is matched as literal text, so `%`
    and `_` in it are not wildcards, and a null value matches every non-null
    field value.
  - A Get Records `NotIn` filter returned only the records it listed instead
    of excluding them.

## v1.4.27 — 2026-10-12

- **Dynamic SOQL errors for unknown fields and objects can be caught.** A
  `Database.countQueryWithBinds` call whose result was discarded or passed
  straight to another call raised a `QueryException` that `catch
  (QueryException e)` did not catch. A dynamic query of an object the schema
  does not define now throws `QueryException` "sObject type '<name>' is not
  supported" from `Database.query`, `countQuery`, `queryWithBinds` and
  `countQueryWithBinds`; `countQueryWithBinds` returned 0 and `queryWithBinds`
  failed with an uncatchable error. `Database.getQueryLocator` and
  `getQueryLocatorWithBinds` validate the query when the locator is created,
  and passing a list that is not an inline query to `getQueryLocator` is a
  compile error, "Argument must be an inline query".
- **Dynamic subqueries reject unknown child relationships.** A subquery could
  name a child relationship that has no name in Salesforce
  (`SELECT Id, (SELECT Id FROM TaskAccountId) FROM Account`) and return rows,
  and a subquery naming no relationship failed with an error Apex could not
  catch. Both now throw `QueryException` "Didn't understand relationship
  '<name>' in FROM part of query call", as sfapex does.
- **`NOT IN` semi-joins ignore nulls the subquery returns.**
  `Id NOT IN (SELECT AccountId FROM Contact)` returned no rows when any contact
  had no account. It now returns the accounts that have no contacts.
- **`getChildRelationships()` lists relationships in sfapex's order.**
  Relationships are ordered by child object API name, then by child field API
  name, case-sensitively. Code that picks the first relationship to a given
  child object used a different lookup than on sfapex when an object had two
  lookups to the same parent. With Person Accounts, Account no longer lists
  a second `Person` relationship for a Contact lookup that also references
  Account.
- **Standard Share objects have their own key prefixes and fields.**
  `getKeyPrefix()` returns `0Fy` for `OrderShare`, `70a` for `AssetShare`,
  `0T5` for `IndividualShare`, `0N2` for `UserShare`, `0vK` for
  `EngagementInteractionShare` and `0Jc` for `ForecastingShare`, and share
  records, `AccountShare` included, get Ids with their object's prefix.
  `AssetShare`, `IndividualShare` and `UserShare` have `AssetId` and
  `AssetAccessLevel`, `IndividualId` and `IndividualAccessLevel`, and `UserId`
  and `UserAccessLevel` in place of `ParentId` and `AccessLevel`, and
  `UserShare` has `IsActive`. With Asset Public Read/Write, inserting an
  `AssetShare` fails with `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY` and
  update and delete DML on `AssetShare` are compile errors.
- **A file is shown only to the users its links share it with.** Under
  `System.runAs`, a file with any `ContentDocumentLink` whose `ShareType` was
  not `I` was visible to every user. A file is now visible to the users its
  links name, to users who can access a record it is linked to, and to every
  user when it is linked to the organization.
- **A `ContentDocumentLink` can link a file to the organization.** Setting
  `LinkedEntityId` to the organization Id failed with
  `FIELD_INTEGRITY_EXCEPTION` "id value of incorrect type".
- **Deleting a record clears SetNull lookups on deleted children and
  `Contact.ReportsToId`.** A child already in the recycle bin kept the deleted
  parent's Id, and kept it after its own undelete. Deleting a contact left
  `ReportsToId` set on the contacts that report to it.
- **Clones of trigger records and subquery rows save their copied fields.**
  An update with a clone of a `Trigger.new` record wrote only the fields
  assigned after the clone. A clone of a child row from a parent-to-child
  subquery lost the lookup to its parent, so inserting it saved no parent.
  `List.deepClone()` copies records the same way.
- **Permission sets with a duplicate Name or Label are refused.** Inserting or
  updating a permission set whose `Name` or `Label` another permission set
  already has fails with `DUPLICATE_DEVELOPER_NAME` or
  `DUPLICATE_MASTER_LABEL`. A later row of the same DML statement repeating an
  earlier row's value fails with `DUPLICATE_VALUE`.
- **Lookup fields are inaccessible while the user cannot read the target
  object.** A field permission on a lookup gave access to it even when the
  running user could not read the object it references. Field describes,
  `USER_MODE` queries and `Security.stripInaccessible` now treat such a lookup
  as neither accessible, createable nor updateable, as sfapex does.
- **Usernames are validated, and renaming the running user no longer breaks
  later tests.** Insert and update require a `Username`, store it trimmed and
  in lower case, reject one that is not in the form of an email address with
  `FIELD_INTEGRITY_EXCEPTION`, and reject a duplicate with
  `DUPLICATE_USERNAME`. A test that changed the running user's `Username`
  made every later test fail with "user record not found".
- **Stubbed methods receive arguments converted to their parameter types.** A
  `StubProvider` created with `Test.createStub` received arguments as the
  caller passed them, so a 15-character String passed to an `Id` parameter
  arrived as that String, and mocking frameworks that match calls by
  `hashCode` missed it. Arguments now arrive as the declared type, and a
  String that is not an Id fails the call with `StringException`.
- **Flow fixes.**
  - A record-triggered after-save flow stopped after a Collection Filter or
    Collection Sort element.
  - A loop over a list property of an outer loop's item
    (`{!Loop_Results.errors}`) failed to compile.
  - A flow formula referencing another formula evaluated to null.
  - Number and Currency formula results are Decimals at the formula's scale,
    Date formulas are Dates and Date/Time formulas are Datetimes; a Date
    formula using `DATE()` serialized as "2024-07-01 00:00:00 +0000 UTC".
  - A property a flow assigned on an Apex-defined object read as null from
    Apex, and is now converted to the property's declared type.
  - In flow formulas, `TEXT()` of a Date returns `YYYY-MM-DD` and
    `DATEVALUE()` of text in that form returns the date.
- **A namespaced `Foo__ChangeEvent` reference resolves.** In code loaded with
  a namespace, a bare change event name named no object.
- **Large orgs start faster.** Loading source directories, parsing Apex, and
  building the test database take less time, most noticeably on PostgreSQL.
  Approval processes, assignment rules, Slack metadata and duplicate rules in
  directories aer ignores are no longer loaded, as other metadata there is
  not.

## v1.4.26 — 2026-10-11

- **`Database.update` and `Database.upsert` return a failed result for a row
  sharing refuses.** With `allOrNone` false, a row the running user could not
  edit threw `DmlException`. That row now gets a failed `SaveResult` or
  `UpsertResult` with status `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`
  and the message "insufficient access rights on cross-reference id:
  <15-character Id>", and the other rows save. With `allOrNone` true, the
  exception message includes the 15-character Id and `getDmlId` returns the
  record's Id. `ApexPages.addMessages` summarizes such an exception as
  "Insufficient Privileges".
- **Collections compare their members as sfapex does.** `==`, `equals()`
  and the `System.Assert` methods treated List, Set and Map members as equal
  when `==` on the two values would be true. Members of different numeric
  types (`Integer`, `Long`, `Double`, `Decimal`), Decimals of different
  scale, a Date and a Datetime, and Strings that differ only in case are now
  unequal. An Id and its String are equal as List and Set members and Map
  keys, but not as Map values.
- **Triggers see DateTime values without milliseconds.** A record inserted
  with `Datetime.now()` and saved again with the field unchanged had
  milliseconds in `Trigger.new` and whole seconds in `Trigger.old`, so a
  trigger comparing the two saw a change on every save. `Trigger.new` now
  holds the whole-second value in insert and update triggers; the caller's
  record keeps its milliseconds.
- **Doubles convert to Decimals as sfapex converts them.** A Double that
  met a Decimal lost digits: a Double holding `1234567.891` plus `0.1` was
  `1234568.0` and is now `1234567.991`. This applies to arithmetic, compound
  assignment, casts, assignment, SObject field values and `Decimal.valueOf`.
  Converting `NaN` or an infinity to a Decimal throws `MathException` "Cannot
  represent Double 'NaN' as a Decimal".
- **Doubles and Decimals print as sfapex prints them.** `JSON.serialize`
  and `JSONGenerator.writeNumberField` write a Double as `Double.toString`
  does (`2.2222222E7`, `1.0E-4`, and `Infinity`, `-Infinity` and `NaN`
  unquoted), and the generator keeps the fraction of a whole Double. A Decimal
  below `10^-6` prints in scientific notation (`1E-8`), and `1 / 10^12` no
  longer rounds to 0. `Decimal.format` and `Double.format` show at most three
  fraction digits, rounded half to even, and print `-0` and the infinity sign.
- **`instanceof` on a collection accepts user subtypes.** A `List<Child>` was
  not an instance of `List<Iface>` when `Child`'s superclass implements
  `Iface`. List, array, `Iterable` and Map value element types now accept a
  subclass, a sub-interface, or a class that implements the interface
  directly or through a superclass. Set element types must still match
  exactly.
- **Records whose child relationship lists hold the same records are equal.**
  Two records with equal fields that had each read a child relationship
  compared unequal and both stayed in a Set, so code that deduplicated custom
  metadata records through a Set processed a record twice.
- **`putSObject` leaves the lookup field unchanged.** Putting a queried parent
  (Id and Name) on a child record replaced the child's lookup field with that
  parent's Id. The lookup field now keeps its value in memory, and DML saves
  it. `put()` with a parent relationship name throws for any value.
- **SOQL filters exclude records whose owner has no Name row.** On Event,
  Task and Case, a condition on `Owner` (including `Owner.Id` and
  `Owner.Type`) matched records owned by a user created before the test, such
  as the running user, as though the owner's name were null. Such records are
  now filtered out, as sfapex does, including inside an `OR` whose other
  operand is true and inside child subqueries.
- **Flow Apex actions receive their inputs when the request class initializes
  a field.** Every input of a request class that declared a field with an
  initializer read as null.
- **An unknown type is reported as "Invalid type: X".** The type checker
  described an unknown type in its own words for each place it appeared, and
  reported an unknown return type without its class and line.
- **`ApexClass` records match Salesforce.** `LengthWithoutComments` counts the
  source as Salesforce does, interfaces and enums have `ApexClass` records,
  and every record has `IsValid` true and its file's API version.
- **Describe corrections.** `ApprovalSubmission` describes as deletable and
  undeletable. Objects whose deleted records skip the recycle bin
  (`CampaignMember`, `FeedItem`, `PermissionSet`, and the Share and Feed
  objects) describe as not undeletable.

## v1.4.25 — 2026-10-11

- **Errors inside aer are no longer caught by Apex `catch` blocks.** When aer
  itself failed (a builtin given input it did not handle, an unsupported
  construct, a schema defect), Apex code caught the error as an `Exception`
  with aer's own message. A test that wrapped the failing code in
  `try`/`catch` passed and hid the aer error. These errors now propagate past
  every `catch` block and fail the test with aer's message, so they show up
  and can be reported. Apex exceptions are caught as before.
- **Builtins throw sfapex's exceptions for null and invalid arguments.**
  Many builtins returned an aer error for a null or invalid argument, which
  Apex caught as an `Exception` with the wrong type and message. They now
  throw the exception sfapex throws, with its message, which Apex can
  still catch: a null argument to a builtin throws `NullPointerException`;
  invalid regexes, XML, URLs, cron expressions, hex strings, crypto algorithms,
  keys and IVs, Decimal scales, `Matcher` regions, `FlexQueue` job Ids, and
  `describeSObjects` names throw the matching typed exception; and conditions
  sfapex reports as uncatchable stay uncatchable. Affected areas include
  `Math`, `Crypto`, `BusinessHours`, `Location`, `Pattern`, `Matcher`, `JSON`,
  `JSONParser`, `Test`, `Database` query, cursor and DML methods, `Date`,
  `Datetime`, `String`, `TimeZone`, `EventBus`, `Search`, and `Schema`.
- **Unary minus, bitwise not, and index assignment on null throw
  `NullPointerException`.** `-record.Amount__c` on a blank field,
  `~nullValue`, and `values[i] = 'x'` on a null list returned an aer error.
  `~` on a `Long` now inverts its bits; it also returned an aer error.
- **A null cast to `Integer` passed to a builtin throws
  `NullPointerException`.** `dt.addSeconds((Integer) record.Number__c)` with a
  blank field returned an aer error.
- **`Integer.valueOf`, `Double.valueOf` and `Boolean.valueOf` throw
  `TypeException` for values they cannot convert.** `Integer.valueOf` of a
  `Datetime` returned an aer error. All three now throw "Invalid
  integer: X", "Invalid double: X" or "Invalid boolean or String: X", printing
  a Date or Datetime as sfapex does.
- **Password methods throw sfapex's exceptions.** `System.resetPassword`,
  `resetPasswordWithEmailTemplate`, `setPassword` and `movePassword` returned
  aer errors for a null Id, an Id that is not a user's, and an empty
  password. They now throw `NullPointerException`,
  `InvalidParameterValueException` "INVALID_CROSS_REFERENCE_KEY: invalid user
  id", "INVALID_ID_FIELD: invalid userId", and "INVALID_NEW_PASSWORD: password
  length must be greater than 0", as sfapex does.
- **Ids are validated as sfapex validates them.** aer accepted any 15 or
  18 alphanumeric characters as an Id. An invalid Id now throws
  `StringException` "Invalid id" from `Id.valueOf`, assignment, casts and
  `List<Id>` reads. `Id.getSObjectType()` on an Id whose prefix names no object
  throws `SObjectException` "Cannot locate Apex Type for ID: <id>"; it returned
  an aer error.
- **`JSONParser.readValueAs` throws `JSONException` for invalid JSON.**
  `readValueAs` and `readValueAsStrict` returned an aer error when the input
  stopped being valid JSON. They now throw `JSONException` with
  sfapex's message and location, and read the current token, close markers and
  end of input as sfapex does.
- **`Math` functions return sfapex's exact results.** `Math.tan(1.0)`
  returned `1.5574077246549025` where sfapex returns
  `1.5574077246549023`; `sin`, `cos`, `tan`, `exp`, `log`, `log10`, `pow`,
  `asin`, `acos`, `atan`, `atan2`, `sinh`, `cosh`, `tanh` and `cbrt` differed
  in the last digit on many arguments. They now match sfapex, as do
  `pow`'s special cases (`Math.pow(1, Infinity)` is NaN). A `Decimal` argument
  selects the `Decimal` overload; Decimals round half to even.
- **`Location.getDistance` matches sfapex's distances.** Distances now
  match sfapex to the last digit, including NaN for nearly antipodal
  points. The static `System.Location.getDistance(first, second, unit)` is
  available, and every form accepts an `Address` or a `Location` for either
  point.
- **`Crypto` supports the AES GCM and additional authenticated data
  forms.** AES256-GCM and the AAD overloads are available with sfapex's
  output layout, ECDSA signing and verification work with EC keys, only the
  algorithm names sfapex accepts are accepted, and bad padding and
  lengths throw `SecurityException`.
- **The flex queue holds 100 jobs.** `Test.enqueueBatchJobs` and
  `Database.executeBatch` reject jobs beyond the flex queue's 100, and
  `enqueueBatchJobs` rejects a count below one.
- **More standard overloads.** `Database.getCursor` with an access level,
  `Test.calculatePermissionSetGroup` with a list, and
  `DataWeave.Script.createScript` with a namespace are available.
- **A for-each loop over a collection it changes throws `FinalException`.**
  Adding to or removing from a List or Set inside a for-each loop over it
  throws the uncatchable `FinalException` when the loop next advances, at the
  line of the `for` statement.
- **SOQL currency literals.** Filters such as `Amount > USD5000` compare
  amounts, converting each record by its own currency in a multi-currency org.
- **Collection printing and sorting match sfapex.** A Set or Map prints
  its elements in natural order when they are all of one comparable kind,
  null first, and in insertion order otherwise. `Set.toString()` matches
  `String.valueOf`, a Blob in a collection prints as `Blob[size]`, and
  `List.sort()` on SObjects compares every field either record holds, sorting
  a missing one as null.
- **Serialized records carry `attributes.url`.** `JSON.serialize` of an
  SObject with an Id includes `/services/data/v<version>/sobjects/<type>/<id>`,
  and an `AggregateResult` serializes with its attributes and fields in SELECT
  order and prints as `AggregateResult:{n=a, c=1}`.
- **A blank number field equals zero in a BlankAsZero formula.**
  `Amount__c = 0` evaluated to null, so `IF` took its else branch.
- **A batch's scope has the element type of the collection `start()`
  returns.** A `Database.Batchable<Object>` whose `execute()` cast its scope
  back to the type `start()` returned failed with "Invalid conversion from
  runtime type List<SObject>".
- **Array-typed fields, parameters and return types behave as lists.**
  Calling `contains(null)` on a `static String[]` field called
  `String.contains` and now throws sfapex's error instead.
- **A property setter's `value` resolves to the property's type.**
  `set { d = value.date(); }` with a null value returned an aer error instead
  of throwing `NullPointerException`.
- **Trigger DML inside a workflow or approval field update is validated.** A
  field update's own save skips custom validation rules, but the saves made
  by the triggers it fired skipped them too. They are now validated, and an
  exception from such a trigger fails `Approval.process` with
  `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY`.
- **Record locks apply only with sharing enforced.** A locked record refused
  every update or delete by a user who may not edit it. Triggers and `without
  sharing` classes may now update and delete it; `with sharing` classes and
  code under `System.runAs` are refused.
- **Merging person accounts merges their person contacts.** Records that
  pointed at the losing person contact, such as a Task's `WhoId`, now point
  at the master's person contact, and the losing person contact is deleted
  instead of moved onto the master.
- **`IsPersonAccount` is set before insert triggers run.** Every Account in a
  before insert trigger's `Trigger.new` read `IsPersonAccount` false.
- **The All Internal Users group exists.** A query for the group of Type
  `Organization` returns it, and a record shared with it is visible to every
  internal user.
- **Inserting a `UserRole` fills sfapex's defaults.** `PortalType`,
  `DeveloperName`, and the account-owner and Case and Contact access levels
  are filled on the stored row, and a duplicate developer name fails with
  `DUPLICATE_DEVELOPER_NAME`. An access level below the org-wide default fails
  with `FIELD_INTEGRITY_EXCEPTION`, while `AccountShare` no longer rejects
  manual shares below the org-wide default. A developer name derived from a
  name that begins with a digit gets an `X` prefix, for groups and roles.
  `Organization.DefaultAccountAccess` and the other default access fields
  report the org's sharing models.
- **The Automated Process user has a profile.** Formulas, validation rules,
  and workflow criteria that read `$Profile` failed in platform event
  triggers. `$Profile.Name` is now 'Automated Process' and
  `UserInfo.getProfileId()` returns its Id.
- **Flow fixes.** A flow that referenced an Update Records element by name
  failed to load; the reference is now true when the element saved a record,
  false when it saved none or faulted. An Update Records input assignment of
  null is applied, so a required field set to null routes to the fault path.
  A Get Records or Update Records filter on a constant or `$Record__Prior`
  works, a text template that merges `$Flow.CurrentRecord` renders it as
  empty text, and a multi-line text template used as an email body or
  Chatter post compiles.
- **`System.Assert` with a null message throws `NullPointerException`**, as in
  sfapex. An exception thrown while building an assert message is no
  longer dropped.
- **`aer package create` accepts a sibling package in the same namespace.**
  A second package (`pkgB@ns`) built with `--package pkgA@ns.pkg` can
  reference the first package's classes.
- **`aer server` starts on PostgreSQL databases created by earlier
  releases.** It failed when creating the All Internal Users group.
- **Tests run faster.** Permission checks, profile reads, dynamic SOQL
  parsing, formula evaluation, method calls, exception construction, and
  SQLite's memory copies do less repeated work.
- **Large orgs start faster.** Building the test database for an org with
  thousands of roles and hundreds of profiles is faster.

## v1.4.24 — 2026-10-08

- **`JSON.deserialize` drops keys the target class does not declare.** A typed
  deserialize kept every member of the JSON object on the instance, and
  `JSON.serialize` wrote the undeclared members back out, so deserializing a
  subclass's JSON as its base class kept the subclass's fields. Members that no
  class in the target's hierarchy declares are now dropped, as in sfapex.
- **File access matches Salesforce for owners and shared users.**
  `UserRecordAccess` reported no access on a `ContentDocument` for every user,
  including the file's owner. The owner and any user the file is shared with
  through a `ContentDocumentLink` now get read, edit and delete access. Under
  enforced sharing (`runAs` or a `with sharing` class), deleting a file now
  fails with `INSUFFICIENT_ACCESS_OR_READONLY` for anyone but the owner; it
  succeeded for any user. A `without sharing` class can still delete it.
- **Deleting a parent no longer runs the child's validation rules.** Clearing
  a SetNull lookup on a child record evaluated the child object's validation
  rules, so a rule rejecting the change failed the parent's delete with
  `FIELD_CUSTOM_VALIDATION_EXCEPTION`. The lookup is now cleared without
  evaluating them.
- **A record-triggered flow's async path selects each field once.** A flow
  that read the same `$Record` field with different spellings (`Status__c`,
  `status__c`, `ns__Status__c`) failed on its async path with "duplicate field
  selected".
- **SOQL filters through a relationship use the related object's field.** In
  `WHERE Parent__r.Field__c ...`, the field was looked up on the queried object
  when it had a field of the same name, so a comparison was typed by the wrong
  field; `Parent__r.Actions__c INCLUDES ('x')` failed with "includes or excludes
  operator only valid on multipicklist field". The field is now resolved on
  the related object.
- **A trigger's top-level variables are checked as fields.** A loop or nested
  block variable reusing the name of a trigger's top-level variable failed to
  compile with "Duplicate variable"; it now compiles. Declaring a top-level
  variable twice now fails with "Duplicate field" in every trigger; in a
  trigger that declares methods it was not reported.
- **Bootstrap databases keep the org's Id prefixes.** When a bootstrap
  database holds custom object records with the org's key prefixes, new
  records of those objects now get Ids with the same prefix. Initialization
  fails with an error when a table's Ids carry more than one prefix, or a
  prefix that belongs to another table. A bootstrap database not in WAL
  journal mode failed to open with "attempt to write a readonly database"; it
  now opens.
- **Inserting a `ContentDocumentLink` is faster**, most noticeably on
  PostgreSQL.
- **Test runs on a `postgresqltest://` database start faster** when the
  database template is already cached.
- **A second checkout of a project reuses the first one's caches.** A new git
  worktree at the same commit no longer reparses every Apex file or rebuilds
  the schema, and touching a metadata file without changing its content no
  longer rebuilds the schema. A run that reused a cached schema described some
  fields as calculated and allowed deletes on some objects that do not allow
  them; it now describes them as an uncached run does.
- **Test progress percentages round down.** `aer test` progress lines and the
  `SIGUSR1` status line reported 100% while tests were still running; they now
  report 100% only once every test has completed.

## v1.4.23 — 2026-10-07

- **A variable declared in a `finally` block goes out of scope with the
  block.** Declaring the same name later in the method failed to compile with
  "Duplicate variable". It now compiles.
- **Custom settings can be upserted by `Name`.** `upsert rows Setting__c.Name`
  and `Database.upsert(rows, Setting__c.Name)` failed to compile with "Invalid
  field for upsert, must be an External Id custom or standard indexed field:
  Name". The `Name` of list and hierarchy settings now reports `isIdLookup()`
  true, and an upsert on it updates the setting record with that name.
- **`Flow.Interview` stays the system type in a namespace with a class named
  `Flow`.** In code loaded into a namespace that also declares a top-level
  class `Flow`, every `Flow.Interview` was read as an inner type of that class,
  and assigning an interview failed with "Illegal assignment from
  Flow.Interview to ns.Flow.Interview". `Outer.Inner` now names an inner type
  of the namespace's `Outer` only when `Outer` declares `Inner`, as in
  sfapex.
- **Apex can read `Id` on a platform event.** `event.Id` failed to compile with
  "Variable does not exist: Id". It now compiles, returns null on an event that
  has not been published, and throws `System.SObjectException` "Invalid field
  Id" once the event holds an Id: after `EventBus.publish` and on the events in
  a subscriber trigger's `Trigger.new`. `event.get('Id')` throws "Invalid field
  Id for <event>" even on an unpublished event; it returned null.
- **A list custom setting's `getInstance(name)` returns null for a name with no
  record.** Comparing the result with null crashed the test instead of
  evaluating to true.
- **Failed custom setting reads are reported.** When the query reading a
  setting's records failed, `getInstance()` returned an empty default record,
  `getAll()` and `getValues()` returned an empty map or null, and
  `getOrgDefaults()` returned an empty org-level record. `$Setup` in formulas
  and formula fields likewise read empty values. These now raise the error.
- **`$Profile` reports a missing profile.** When the running user had no
  `ProfileId` or the profile record did not exist, `$Profile` in formulas,
  workflow criteria, flows, default values and Visualforce read a stand-in
  profile named "System Administrator". It is now an error.
- **An Event with no profile default record type gets the Master record type.**
  aer assigned an active record type named `Marketing_Event` when one existed.
  An Event now gets a null `RecordTypeId`, like any other object whose profile
  names no default.

## v1.4.22 — 2026-10-07

- **Test use less CPU time.** Reads of the running user and profile, formula
  evaluation, permission loading, record reads and updates, and SQLite's own
  locking and memory allocation all do less work.
- **Slow SQL no longer fails tests after 5 seconds.** Every storage read and
  write had a fixed 5-second deadline, so on a host with busy CPUs tests whose
  Apex was correct failed with "timed out after 5s", and different tests failed
  on each run. An operation that runs longer now prints a warning naming it and
  continues, and only the test's `--timeout` stops it.
  `UserInfo.getUserId()` failing to load the running user ended the whole
  process from a static initializer, so later tests never ran and no summary
  was printed; it now fails only the test.
- **`Limits.getHeapSize()` follows sfapex's accounting.** A String, List,
  Map or object that the code drops is given back on the next heap read, so
  a cache that evicts entries to stay under a heap threshold sees its usage
  fall; before, a dropped value stayed counted, and such a cache evicted every
  entry. The sizes of values match sfapex: Integers, Decimals, Dates,
  Datetimes, Ids, Blobs, collection slots and Map entries, objects of Apex
  classes by their field count, static variables, live local variables, String
  literals (counted once however many places hold them), exceptions, enums, and
  class loads. Results of SOQL, SOSL, cursors, describe calls, custom metadata
  and custom setting getters, Platform Cache `get()`, `JSON.deserialize()`,
  `Dom.Document`, `HttpResponse`, `SingleEmailMessage`, `EventBus.publish()`,
  `Test.loadData()` and the `Database` DML methods are charged as sfapex
  charges them.  A queried Blob field costs its bytes; it was counted at about
  four times that, so code reading file bodies reached the heap limit early.
- **The Set `Map.keySet()` returns follows later changes to the map.** It was
  a copy taken when `keySet()` was called. It now reflects later `put()`,
  `remove()`, `clear()` and `putAll()` calls.
- **Platform Cache and custom setting getters return copies.** `get()` of a
  Platform Cache partition returned the cached object itself, so changing the
  returned value changed the cache. The first `get()` of an entry in a
  transaction now returns a copy, and later calls return that copy.
  `getValues()`, `getOrgDefaults()`, `getInstance()` and a list setting's
  `getAll()` return a new copy of the record on each call, and the record
  `getInstance()` resolves carries `IsDeleted`.
- **`Test.loadData()` inserts its rows.** The records it returned had no Ids
  and could not be queried, and no trigger or validation rule ran. The rows are
  now inserted as an insert statement inserts them, and the returned records
  carry their Ids and whatever before-insert triggers set. A row the insert
  rejects throws `System.SObjectException` with the error's message and inserts
  nothing, and in a namespaced org a CSV header naming a custom field without
  its namespace throws `System.StringException` "Unknown field: <header>". A
  static resource named on the command line by its content file is now loaded.
- **Object access is derived as Salesforce derives it.** Objects that
  `ObjectPermissions` rows cannot name took their access from rows anyway, so
  they were inaccessible to every user who was not a System Administrator.
  Their access now comes from the objects that control it: `OrderItem`,
  `OpportunityLineItem` and `QuoteLineItem` from their parent, `Product2` and
  `Pricebook2`; `WorkOrderLineItem` from `WorkOrder`; a share object from read
  on the object it shares; a field history object (`AccountHistory`,
  `X__History`) from read on the tracked object, with no create, edit or
  delete; and `CampaignMember`, `CaseStatus`, `AccountContactRole`,
  `CaseTeamMember` and about 180 others from the objects they depend on. An
  `ObjectPermissions` insert naming such an object fails with
  `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST`.
- **The builtin profiles hold the rows the same profiles hold in an org.** The
  19 standard profiles of internal users carry the `ObjectPermissions` and
  `FieldPermissions` rows Salesforce gives them; Standard User had read,
  create and edit on every standard object and Read Only read on every
  standard object. 13 standard profiles the builtin schema lacked were added,
  and `User.UserType` comes from the profile's user license.
- **Standard field describes report sfapex's flags.** `isCreateable()` and
  `isUpdateable()` of a standard field start from the flags sfapex
  reports, so create-only and read-only fields describe as they do in an org.
  A field sfapex does not let `FieldPermissions` rows name follows its
  object's access, as do the standard fields of a custom object (`Id`,
  `OwnerId`, `CreatedDate`) and the person account fields (`IsPersonAccount`,
  `Salutation`): a user with `Account` access alone got "No such column
  'IsPersonAccount'" from a `USER_MODE` query.
- **User-mode code reports sfapex's errors for an unreadable object.**
  `Database` DML methods with `allOrNone` false return failed results with the
  entity access message, and an upsert's result names the operation. A dynamic
  `WITH SECURITY_ENFORCED` query throws `QueryException` from an API 67.0 or
  later class, and `Security.stripInaccessible` says "No access to entity". A
  `USER_MODE` child subquery whose lookup field the user cannot read fails with
  "Didn't understand relationship 'Cases' in FROM part of query call".
- **`USER_MODE` queries through `ContentDocumentLink.LinkedEntity` read the
  `Name` entity.** An org custom object whose name sorts before `Account` made
  `LinkedEntity.Name` fail with "Didn't understand relationship" for a user
  who could not read that object. A `USER_MODE` `ContentDocumentLink` query
  leaves out links to records of objects the user cannot read. A new document
  is linked to its owner with `ShareType` I and `Visibility` AllUsers, also
  when it has a `FirstPublishLocationId`, which gets a `ShareType` V link.
- **`USER_MODE` queries of `EntityDefinition`, `FieldDefinition` and
  `EntityParticle` apply `LIMIT` and `OFFSET` to the rows the user can see.**
  `LIMIT 5` returned fewer than five rows when one of the first five was a
  field the user cannot read. A `USER_MODE` `COUNT()` returned an empty list, a
  `Fields` or `Particles` subquery returned every field, and `LIMIT 0` returned
  no rows where sfapex ignores it. An aggregate function with a field
  argument now throws "field QualifiedApiName does not support aggregate
  operator COUNT", `GROUP BY` fails with "Not supported for this sObject type",
  and `Database.getQueryLocator` throws "EntityDefinition does not support
  queryMore(), use LIMIT to restrict the results to a single batch".
- **SOSL applies the access mode, sharing and the `RETURNING` field list.**
  `WITH USER_MODE`, `AccessLevel.USER_MODE` and searches from API 67.0 or later
  classes check object and field access, and an unreadable object fails with
  `System.SecurityException` "Access to entity 'X' denied". Results honor the
  running user's sharing and hold only the `RETURNING` fields, a SOSL literal
  passed as a method argument is no longer wrapped in an extra list, and an
  inline search with no `RETURNING` clause is a compile error ("Entities should
  be explictly specified in SOSL call in Apex"). In a namespaced org a
  `RETURNING` object named without its namespace returns no rows.
- **`toLabel()` returns picklist labels, and picklist value translations are
  loaded.** `toLabel(field)` returned the stored API value, failed in child
  subqueries and `WHERE` clauses, and lost the field through a parent
  relationship. It now returns each value's label, in every clause. Picklist
  value translations from `CustomObjectTranslation`, `GlobalValueSetTranslation`
  and `StandardValueSetTranslation` metadata apply to `getPicklistValues()`,
  `ConnectApi.RecordUi.getPicklistValuesByRecordType` and `toLabel()` for a
  user whose `LanguageLocaleKey` matches the translation exactly.
- **`Database.queryWithBinds` and the other `...WithBinds` methods reject a
  bind missing from the `bindMap`.** A misspelled bind name bound null and the
  query ran; it now throws `System.QueryException` "Key 'name' does not exist
  in the bindMap", for binds in every clause and subquery. A bind written in a
  different mix of case than its key now finds the key.
- **`Database.merge` returns usable `MergeResult` lists and applies its
  `AccessLevel`.** `getMergedRecordIds()` and `getUpdatedRelatedIds()` failed
  with "size() called on non-list object", and `getUpdatedRelatedIds()` was
  always empty. It now lists the reparented Contacts, Opportunities, Cases,
  child Accounts, Tasks and `AccountContactRelation` rows the user can read.
  The update of the master record ignored the `AccessLevel`: from an API 67.0
  class a `SYSTEM_MODE` merge threw "Access to entity 'Account' denied".
- **Shares behave as sfapex's do on insert, delete and undelete.**
  Inserting a share whose parent, `UserOrGroupId` and `RowCause` match a stored
  share failed with `DUPLICATE_VALUE` from `Database.insert`, and the insert
  statement left the record's Id null; the stored share now takes the inserted
  access levels and its Id is returned. While a parent is deleted its share
  rows are hidden, and undeleting the parent restores them; before, a standard
  object's shares stayed queryable with a blank parent and a custom object's
  were removed for good. Deleting a parent whose recycled child had share rows
  failed with "FOREIGN KEY constraint failed".
- **`Database.emptyRecycleBin` keeps records from being undeleted.** A later
  undelete restored the record. It now fails with `UNDELETE_FAILED` "Entity is
  not in the recycle bin", and a second `emptyRecycleBin` fails with
  `INVALID_ID_FIELD`. `Database.undelete` of a list of Ids read the wrong
  record for every row after an Id not in the recycle bin, and
  `DmlException.getDmlIndex()` of a failed undelete returned 0 instead of the
  failing row.
- **DML rejects Ids with a bad checksum and dangling polymorphic parents.** An
  18-character Id whose last three characters are not its checksum fails with
  `MALFORMED_ID`, "id value of incorrect type", on the record's Id or on a
  reference field. `Note.ParentId`, `Attachment.ParentId`,
  `EntitySubscription.ParentId`, `TopicAssignment.EntityId` and
  `ContentVersion.FirstPublishLocationId` accepted an Id naming no record; they
  now fail with the status code each reports in an org.
- **`Database.insert` names the Id a record already carried.** With
  `allOrNone` true, the message reads "First exception on row N with id <Id>"
  and `getDmlId(0)` returns the Id, as the `insert` keyword already did. The
  rollback no longer clears the Id the caller set.
- **`LastModifiedById` is the `System.runAs` user on update.** An update inside
  `System.runAs(u)` recorded the default test user; inserts already recorded
  `u`.
- **`Limits.getFutureCalls()` counts `@future` calls.** It always returned 0,
  and any number of future calls was allowed. The 51st call in a transaction
  now throws `System.LimitException` "Too many future calls: 51".
- **Apex emails need a recipient.** `Messaging.sendEmail` accepted a
  `SingleEmailMessage` with no To, CC or BCC address and no
  `targetObjectId` treated as a recipient; it now fails with
  `REQUIRED_FIELD_MISSING`, "Add a recipient (To, CC, or BCC) to send an
  email.". A call that throws `EmailException` no longer counts toward
  `Limits.getEmailInvocations()`, and the eleventh call throws `LimitException`
  before its messages are checked.
- **A flow's Send Email action reads its recipient collections and actions
  follow fault connectors.** A record-triggered flow's Send Email action read
  only `emailAddresses`, so an email addressed through `emailAddressesArray` or
  `recipientAddresses` had no recipients and failed the save. It now combines
  all three, honors `recipientId`, `logEmailOnSend`, `relatedRecordId` and
  `saveAsActivity`, and no longer counts as an Apex email invocation. An
  action that threw failed the save even when it had a fault connector; it now
  takes the fault path with `$Flow.FaultMessage` set.
- **Person account fixes.** An update that changed `FirstName` or `LastName`
  left the stored `Name` unchanged, so validation rules saw the old name; it is
  now recomposed before the rules run, and triggers see a null `Name` in every
  context, as on sfapex. An `Account` built with `JSON.deserialize` and
  `"IsPersonAccount": true` returned false from `IsPersonAccount`; it now
  returns the value it carries, and its `Name` is discarded on insert and
  update as sfapex does. A person account inserted without `LastName`
  fails with `REQUIRED_FIELD_MISSING [LastName]`.
  `AccountShare.ContactAccessLevel` is read-only under Person Accounts, as it
  is in an org.
- **`CaseStatus` has a row for each `Case.Status` value.** It returned no
  rows, so `SELECT ApiName FROM CaseStatus WHERE IsClosed = true` found
  nothing. `TaskStatus` rows now come from the `Task.Status` picklist instead of
  two fixed rows.
- **`UserLogin` has a row for every user.** Code that freezes a user by
  updating its `UserLogin` row found nothing. Inserting or deleting a
  `UserLogin` is rejected as in sfapex, and deleting a record of any object
  that does not support delete throws a `TypeException`.
- **Task `CompletedDateTime` follows the status a task was created with.** It
  is set when a save leaves the task in a closed status different from its
  creation status, cleared when the status is open and different, and left
  alone when the status matches the creation status.
- **`LastActivityDate` counts only closed tasks.** An open task set the date
  and hid an earlier event or closed task, reopening a task did not clear it,
  and undeleting an activity did not recompute it. `Case`, `Asset`, `Order`,
  `Solution` and about 75 other standard objects no longer have the field, and
  a custom object has it only when activities are enabled.
- **Fields are listed in sfapex's describe order for custom objects.**
  `REQUIRED_FIELD_MISSING` errors and `fields.getMap()` iteration list a custom
  object's standard fields first, then its master-detail fields, then its other
  custom fields. A secondary master-detail field returns 1 from
  `getRelationshipOrder()`, and `isCustom()` returns true for `__pc` fields and
  `__s` components. `Opportunity.StageName` has no default, so an insert
  without it fails with `REQUIRED_FIELD_MISSING`.
- **A hierarchy custom setting's `Name` holds 80 characters.** A record
  inserted without a `Name` is named after the setting's label and level, such
  as "My Setting (Organization)", instead of its Id. A list setting's `Name`
  holds 38 characters, and a longer one fails with
  `FIELD_INTEGRITY_EXCEPTION` "Custom Setting Name too long.".
- **`getCompoundFieldName()` returns the compound field.** It returned null for
  every field; it now returns `Name` for `Contact.FirstName` and
  `BillingAddress` for `BillingStreet`. In a namespaced org a geolocation
  component's compound field carries the namespace, so a user granted read on
  `ns__Site__c` can read its latitude and longitude.
- **`Address.getLatitude()` and `getLongitude()` return null without
  coordinates.** They returned 0, and `JSON.serialize` wrote 0.
- **`Database.insert` recomputes formulas before after-insert triggers.** An
  after-insert trigger read a cross-object formula with the parent's value from
  before a before-insert trigger changed it. The `insert` keyword was not
  affected.
- **Compile checks.** Passing a field token such as `RecordType.SObjectType`
  where a `Schema.SObjectType` is expected, `deepClone()` on a list of
  non-SObjects, and comparing a collection with `<`, `<=`, `>` or `>=` are now
  compile errors with sfapex's messages. A custom relationship written with
  an upper-case suffix (`child.PARENT__R`) compiles in namespaced code.
- **`ContentNote` operations no longer count against the SOQL limit.**
  Inserting 51 or more notes in one statement threw "Too many SOQL queries:
  101".
- **More fixes.**
  - DataWeave `map`, `filter`, `reduce` and the other array functions return
    null for a null value instead of failing, and an expanded null object adds
    no fields.
  - `AggregateResult.get()` and `getPopulatedFieldsAsMap()` on a result built
    by `JSON.deserialize` no longer fail with an internal error.
  - `JSON.deserialize` into an SObject throws `JSONException` for a Blob field
    given as base64 text.
  - `User.UserPermissionsAvantgoUser` is defined, and the `UserPermissions*`,
    `UserPreferences*` and `EmailPreferences*` checkboxes are not groupable or
    sortable.
  - `PermissionSet.LicenseId` accepts a `UserLicense` Id.
  - A source directory's `Survey.settings` enables the Survey objects.
  - A formula on a subscriber object evaluated from package code no longer
    reads the fields of a package object with the same base name.
  - A user in a bootstrap database whose `ProfileId` names no `Profile` row now
    gets an error, instead of running with no profile permissions.
  - `aer server` failed with "sql: expected N destination arguments in Scan"
    reading a record after a deploy added a field to its object.

## v1.4.21 — 2026-10-02

- **`Limits.getHeapSize()` counts Strings returned by String methods.** Only
  Strings built with `+` and `+=` were counted, so `'x'.repeat(200000)`,
  `String.join()`, and `substring()` added nothing to the reported heap, and
  code that stops storing data near the heap limit never saw its usage grow.
  Every String now counts at its length plus a few bytes, as on sfapex, and
  stops counting once nothing refers to it: after the variable is reassigned
  or set to null, a list element is replaced, or the loop body that declared
  it ends.
- **SOQL supports `HOUR_IN_DAY`, and `convertTimezone()` applies inside every
  date function.** A query using `HOUR_IN_DAY` failed with "unsupported
  function". `convertTimezone()` was ignored inside any date function other
  than `DAY_ONLY`, so `HOUR_IN_DAY(convertTimezone(CreatedDate))` returned the
  GMT hour. `convertTimezone()` also used the running user's offset on the
  current date, so a record dated in the other half of the year was off by an
  hour where daylight saving time applies; it now uses the offset in effect at
  each record's own date and time.
- **Assertion failures print the values of a map with non-String keys.**
  `Assert.areEqual` rendered a `Map<Integer, Integer>` holding `{14=2}` as
  `{14=null}` in its failure message.
- **`getPopulatedFieldsAsMap()` omits null fields on every trigger record.** A
  field the DML set to null was left out of the map in before insert but
  included in after insert, before update, and after update. It is now left
  out in every trigger context, as on sfapex.
- **A Text formula field keeps its surrounding spaces on trigger records.** A
  formula such as `Label__c + ' ' + Parent__r.Name` with both fields blank
  read as null on a `Trigger.new` record. sfapex holds the untrimmed `' '`
  there and trims the value only when a query reads it; aer now does the same.
- **A flow's Update Records element saves all of the triggering records in one
  DML statement when another element follows it.** When a record-triggered
  flow ran an Update Records element followed by another element, such as one
  in a subflow that then calls an Apex action, the update was saved once per
  record. The updated object's triggers ran once per record and the action was
  called once per record. Five inserted records now reach the update as one
  DML statement of five records and the action as one call with five requests.
- **A future method called by a queueable enqueued in `@TestSetup` does not
  run.** aer ran it, so a queueable and a future method that enqueue each
  other repeated until every test method of the class failed with
  `LimitException: Too many async jobs enqueued for this apex test context`.
  As on sfapex, the queueable runs before the test methods and the future
  method it calls does not. A future method called directly in `@TestSetup`
  still runs, as does a queueable it enqueues.
- **Code coverage includes lines run by `@TestSetup`.** Lines executed by a
  setup method and the async jobs it started were not recorded. They now count
  toward the coverage of every test method of the class.
- **DataWeave `contains`, `startsWith`, and `endsWith` accept Datetime, Date,
  Number, and Boolean values.** A script testing a Datetime field with
  `contains "T"` failed with "contains expects array or string as first
  argument". These values are now read as their text, as on sfapex, and a
  null, object, or function argument fails with DataWeave's "You called the
  function" message.
- **An Apex object built by a DataWeave script keeps its fields after a
  write.** After Apex code assigned one field of an object a script created
  with `as Object {class: ...}`, every other field read back as null.
- **Filtered roll-up summaries are calculated for a package loaded from a
  source directory.** With a package directory loaded as `path@ns`, a roll-up
  summary field with filter criteria stayed 0. Packages loaded from a `.pkg`
  file were not affected.

## v1.4.20 — 2026-10-01

- **Trigger bodies and inline SOQL binds are type checked when source loads.**
  An undefined variable in a trigger failed only when the trigger fired, and a
  bind in an inline query that named an undefined variable, called an
  undefined method, or passed the wrong argument type failed when the query ran
  or did not fail at all.  aer now reports them as compile errors.
- **`with sharing` applies in batch and queueable jobs.** A job started inside
  `System.runAs` runs as the user who submitted it, but its queries applied no
  record sharing, so a `with sharing` batch received every row from the
  `QueryLocator` its `start` method returned. `with sharing` queries in a
  batch's `start`, `execute`, and `finish` methods and in a queueable now
  apply the submitter's sharing, and a batch's locator query applies it when
  the class that created the locator is `with sharing`. A `QueryLocator`
  created in an API 67.0 or later class runs its query in user mode. A
  user-mode query applies the running user's sharing in a class declared
  `without sharing` too, as sfapex does.
- **`ObjectPermissions.SobjectType` requires the object's exact API name.**
  Namespaced code inserting a row with a bare custom object name succeeded;
  it now fails with the restricted picklist `DmlException`, as it does in a
  namespaced org.
- **User-mode DML by a user who can read the object throws `TypeException`.**
  A user with Read but without the permission the operation needs got
  `System.SecurityException: Access to entity 'X' denied`, which sfapex
  raises only when the user cannot read the object. `Database.insert`,
  `update`, and `delete` and the `as user` keyword forms now throw
  `System.TypeException: DML operation INSERT not allowed on X` (or `UPDATE`
  or `DELETE`). With `allOrNone=false` nothing is thrown: each record fails
  with `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY`, or with `DELETE_FAILED` for a
  delete. A user-mode undelete by a user without Delete fails with "Entity
  type is not undeletable" instead of restoring the record. A user-mode upsert
  checks field access before object access, so an upsert that only inserts
  records needs only Create. `Database.delete(record, AccessLevel.USER_MODE)`
  ignored the access level and ran in system mode below API 67.0.
- **A user-mode update accepts a queried read-only field that is null.**
  Updating a record whose query populated a read-only field with null failed
  with "Operation failed due to fields being inaccessible". sfapex accepts
  the update and rejects it only when the field holds a value or the code
  assigned it.
- **`Database.update` with `allOrNone=true` keeps the error's field names.**
  When a trigger called `addError` on a field, the `DmlException`'s
  `getDmlFieldNames()` returned an empty list and its message ended in
  `: []`. It now lists the fields, as `Database.insert` and the `update`
  keyword do.
- **Aggregate queries count their rows in the query's own access mode and
  scope.** A `SYSTEM_MODE` `MIN()`, `MAX()`, `SUM()`, or `AVG()` query from an
  API 67.0 or later class that filtered on a field the running user cannot
  read failed with "No such column"; it now returns the aggregate. An
  aggregate with `USING SCOPE mine` charged every row matching its `WHERE`
  clause to the query-row limit rather than only the rows the user owns.
- **`System.abortJob` requires Modify All Data.** Aborting a batch, future, or
  queueable job by its `AsyncApexJob` Id now throws `System.SecurityException`
  ("User must have modify all data permission") for a user without Modify All
  Data, even for a job the same user enqueued. Passing the `AsyncApexJob` Id
  of a scheduled job throws a `StringException` directing the caller to the
  `CronTrigger` Id and leaves the schedule in place. Aborting a schedule by its
  `CronTrigger` Id, and a batch aborting its own job, need no permission.
- **A method named `void` can be called with a qualifier.** Calls written
  `obj.void(x)` or `Cls.void(x)` failed to parse, so `aer test` refused to
  load the source.
- **Test runs with `--db` release memory under system memory pressure.** On a
  host with no cgroup memory limit, a `--db postgresqltest://` run kept every
  test VM and its PostgreSQL connections open while available memory fell to a
  few GiB. aer now closes a returning VM when system memory usage reaches 90%
  and creates no new VM while projected usage is above 80%.

## v1.4.19 — 2026-09-30

- **Typed JSON deserialization reports member errors with sfapex's
  messages.** A value that did not fit its member's type failed with Go's error
  text, such as `strconv.ParseInt: parsing "x": invalid syntax`. An Integer
  member given text that is not a number now fails with `For input string:
  "x"`, and one given an object or array with "Illegal value for primitive". A
  class, List, Set, or Map member given a value of the wrong shape fails with
  "Expected <type> but found <token>", and an enum member with an unknown value
  fails with "The type <enum> does not have an enum value BLUE". Each message
  carries the member's location, as the date and datetime member errors do.
- **Messages name inner types with a dot and match sfapex's text.**
  `Type.newInstance()` on an abstract class or an interface fails with "X cannot
  be constructed", and on an enum with "X does not have a no-arg constructor";
  the interface and enum cases returned an object. `Enum.valueOf()` with an
  unknown value fails with "No enum value found called BLUE", and
  `@JsonAccess(...='never')` fails with "Type cannot be serialized" or "Type
  cannot be deserialized". `Assert.isInstanceOfType` and `isNotInstanceOfType`
  name the type with its namespace, as `Type.getName()` does. An object created
  by `JSON.deserialize` prints like one created with `new`
  (`Counter:[count=42]`). `++` and `--` on a null variable, field, or list
  element throw a `NullPointerException`. Stack traces, conversion errors,
  `Map.put` store errors, and the debugger render an inner type as
  `Outer.Inner` rather than `Outer$Inner`, and the debugger can step into an
  inner class constructor.
- **Inner exception types are named with a dot.**
  `BatchApexErrorEvent.ExceptionType`, `AsyncApexJob.ExtendedStatus`,
  `ConnectApi.BatchResult.getErrorTypeName()`, trigger "caused by" text, and
  test failure lines named an inner exception `FailingBatch$WidgetException`.
  They now give `FailingBatch.WidgetException`, the name `getTypeName()`
  returns, so code comparing `ExceptionType` with
  `WidgetException.class.getName()` finds a match.
- **`Type.getName()` of an inner enum in a namespace names the namespace
  once.** It returned `ns.ns.Outer.Color`; it now returns `ns.Outer.Color`.
- **Trigger coverage is reported for source loaded into a namespace.** With
  `--default-namespace` every trigger reported 0% coverage.
- **`aer test` can be paused without failing tests on the timeout.** Stopping
  a run with Ctrl-Z kept each test's deadline running, so every test in
  progress failed with "Apex CPU time limit exceeded" when the run resumed.
  Time spent stopped no longer counts toward the deadline. Sending `SIGUSR2`
  pauses the tests while the process keeps running, and a second `SIGUSR2`
  resumes them.

## v1.4.18 — 2026-09-29

- **A subscriber class may share its name with an installed package's
  namespace.** An org with a subscriber class `Pkg` holding an inner class
  `Widget` and a package `pkg` holding a top-level class `Widget` failed to load
  with "duplicate class declaration". Both classes now load, and a reference
  written `Pkg.Widget` resolves in the order the Apex compiler uses: an inner
  type in the executing namespace, then a namespace and top-level type, then an
  inner type with no namespace. This applies in every position a type is
  written, including array types such as `Pkg.Widget[]`, so JSON
  deserialization into such a field creates the subscriber's class.
- **`Type.forName` follows the documented namespace rules.** The two-argument
  `Type.forName(namespace, name)` treats its first argument only as a
  namespace, so `Type.forName('Garage', 'Car')` returns null even when an inner
  class `Garage.Car` exists. From package code, the one-argument form does not
  return a type of an org with no namespace, while the two-argument form with an
  empty or null namespace does.
- **A `catch` of an inner exception type inside `System.runAs` catches it.**
  A `catch (Outer.InnerException e)` inside a `System.runAs` block did not
  match the thrown exception.
- **Edit Read Only Fields lets a user edit read-only fields.** A user whose
  profile or permission sets grant Edit Read Only Fields, as the System
  Administrator profile does, can now edit every field they can read, including
  fields whose `FieldPermissions` deny edit. Describe,
  `Security.stripInaccessible`, and user-mode DML all honor it. Modify All Data
  now grants object access in user-mode DML and SOQL when no
  `ObjectPermissions` row exists, as it already did in describe.
- **An Admin profile in source adds to the builtin profile's permissions.** A
  profile file for a standard profile replaced the builtin profile's field and
  object permission lists, so an Admin profile naming a single field made the
  builtin read-only fields editable. The file's entries are now merged into the
  builtin lists by field or object, as a deploy does.
- **SOQL rejects `LIKE`, `INCLUDES`, and `EXCLUDES` on id fields** with
  "invalid operator on id field", at compile time for inline SOQL and as a
  `QueryException` for dynamic SOQL. Errors in subqueries and `HAVING` clauses
  are reported with sfapex's text. A misplaced `NOT` in dynamic SOQL fails
  with "unexpected token: 'NOT'" after `AND`, `OR`, or `NOT`, and with "missing
  value at" or "unexpected token" for a connector after the negated condition.
- **`MAX()` on a picklist field skips blank values.** A group containing a row
  with a blank picklist value returned null; it now returns the highest
  non-blank value, as Salesforce does.
- **Exceptions keep an empty or null message.** An exception constructed with
  `''` or a null `String` returned "Script-thrown exception" from
  `getMessage()` once thrown. It now returns `''` or null, and only an exception
  constructed without a message gets the default text. An uncaught exception
  prints "WidgetException: " or "WidgetException: null", `setMessage(null)` stores
  null, and `toString()` prints a custom exception by its simple class name,
  such as `WidgetException:[]: `.
- **A test failing on a permission denial for the default user prints a
  tip.** A `USER_MODE` or `WITH SECURITY_ENFORCED` query naming a custom field
  fails with "No such column" when the running user has no permission on the
  field, and the default test user's System Administrator profile has no
  permissions on custom fields. When a test fails on such a denial outside
  `System.runAs`, the run summary is followed by a tip listing the ways to
  grant access: an Admin profile in the project, `--assign-perms` or
  `--assign-psg`, or `System.runAs` as a user who has the access.
- **User-mode `EventBus.publish` without Create access reports a status
  code.** The `SaveResult` failed with "No access to entity: X" and no status
  code. It now fails with `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY` and "Access to
  entity 'X' denied", as sfapex does.

## v1.4.17 — 2026-09-28

- **Approval locks are stored and enforced.** `Approval.lock` and
  `Approval.unlock` returned success without recording anything, and
  `Approval.isLocked` always returned false. Locks are now stored, count as DML
  statements and rows, roll back with savepoints, and honor `allOrNone`.
  Locking a deleted record fails with `ENTITY_IS_DELETED`, and locking an Id
  with no record fails with `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`.
  Submitting a record for approval locks it, and final approval, final
  rejection, and recall keep or release the lock as the approval process's
  `recordEditability`, `finalApprovalRecordLock`, and
  `finalRejectionRecordLock` settings direct. Updating or deleting a locked
  record fails with `ENTITY_IS_LOCKED` unless the running user has Modify All
  Data or Modify All on the object, or is the current approver when the
  process allows it.
- **Sharing applies to parent records reached through relationship fields.**
  A query run with sharing returned every field of a parent record the running
  user cannot read. As in sfapex, the lookup Id is still returned, but the
  relationship holds only the parent's Id and name field when the query selects
  the name field, and is null otherwise.
- **`Database.delete` enforces record sharing.** A user could delete a record
  they cannot access through `Database.delete`, although the `delete`
  statement refused it. Every form now fails with
  `INSUFFICIENT_ACCESS_OR_READONLY`, in system mode as well, as a
  `DmlException` when `allOrNone` is true and a failed `DeleteResult`
  otherwise.
- **User-mode queries report relationship access failures as sfapex
  does.** Selecting `Parent__r.Secret__c` with an unreadable `Secret__c`
  failed with "No such column 'Parent__c'", and a path through an unreadable
  lookup returned rows. An unreadable field now fails with "No such column
  '<field>' on entity '<object that holds it>'", a path through an unreadable
  lookup fails with "No such relation '<relationship>' on entity '<object>'",
  and a path to an unreadable object fails with "Didn't understand
  relationship '<relationship>' in field path". The first failure in query
  order is reported, and `getInaccessibleFields()` names the object that holds
  what the user cannot read.
- **Record type defaults and availability follow the running user's
  profile and permission sets.** An insert without `RecordTypeId` on an object
  with one active record type got that record type even when the user's
  profile made none visible; it now stays Master unless the profile assigns a
  default or exactly one visible record type is available. Describe's default
  mapping is Master when the profile assigns no default.
  `RecordTypeInfo.isAvailable()` is true only for record types the user's
  profile or an assigned permission set makes visible, and changes under
  `System.runAs`. Setting `RecordTypeId` to null explicitly on insert fails
  the row with `INVALID_CROSS_REFERENCE_KEY` before triggers run, and an
  update that sets it to null keeps the stored record type.
- **`getRecordTypeInfos()` lists record types in label order with Master
  last.** The order changed from run to run. The `ByDeveloperName`, `ByName`,
  and `ById` maps iterate in the same order.
- **New records take the running user's currency in multi-currency orgs.** A
  source tree containing `objects/Order/fields/CurrencyIsoCode.field-meta.xml`
  left new Orders with a null `CurrencyIsoCode` and describe with no picklist
  values, and without that file new records took USD even with `--currency
  EUR`. `CurrencyIsoCode` is now set on insert from the running user's
  `DefaultCurrencyIsoCode`, then the corporate currency, before triggers run;
  an `OpportunityLineItem` takes its Opportunity's currency and an `OrderItem`
  its Order's. `UserInfo.getDefaultCurrency()` reads the same value, a new
  User without a `DefaultCurrencyIsoCode` gets the corporate currency, and
  describe lists the org's active currencies with the user's currency as the
  default.
- **Every custom object and custom setting has `CurrencyIsoCode` in a
  multi-currency org.** A query of `CurrencyIsoCode` on a custom object
  without a currency field failed, directly and in a subquery. Custom
  metadata types, platform events, and History, Feed, and Share objects do not
  get the field, as in sfapex.
- **`--timezone` and `--locale` set the organization's time zone and
  locale.** They set only the default user's; `Organization.TimeZoneSidKey`
  and `DefaultLocaleSidKey` stayed `America/Los_Angeles` and `en_US`. Users
  created by `System.runAs` take them too.
- **Platform event triggers run as separate subscribers and honor
  `PlatformEventSubscriberConfig`.** A config's `<user>` was ignored and every
  trigger ran as the Automated Process user; all triggers of an event ran
  together, so a `RetryableException` in one redelivered the batch to all of
  them. Each trigger now receives events as its own subscriber, as the config's
  user or the Automated Process user, with fresh governor limits and its own
  retry count and `EventBusSubscriber` position. Outside tests a trigger
  receives batches of its config's `batchSize`, or 2,000. A config naming a
  user that does not exist runs the trigger as the Automated Process user and
  prints a warning. In a test, fewer than 500 events can be published: the
  chunk of 200 that would reach 500 fails with `LIMIT_EXCEEDED`.
- **`PlatformEventUsageMetric` is available.** The object is queryable, and
  `aer server` records hourly and daily rows for custom platform events and
  change events published and delivered to CometD, Pub/Sub API, and `empApi`
  clients. A test sees the rows only with `SeeAllData`.
- **Long fields are typed as `Long`.** A queried long field came back as a
  `String`, and assigning one to an `Integer` or `String` compiled.
- **Aggregate operators on fields that do not support them fail to compile.**
  Inline SOQL such as `SELECT SUM(Name) ...` now fails with "field <name> does
  not support aggregate operator SUM", following relationship paths and
  covering `HAVING`; dynamic SOQL raises the same error at run time. Grouping
  by a non-groupable field and `USING SCOPE mine_and_my_groups` on an object
  other than `ProcessInstanceWorkItem` raise an `UnexpectedException` that no
  `catch` block handles, as in sfapex.
- **`NOT ... LIKE` keeps records whose field is null.** `NOT Field__c LIKE
  'x%'` left out records with a null `Field__c`. An empty pattern written in
  the query text is now rejected with "invalid LIKE value: ", at compile time
  for static SOQL and as a `QueryException` for dynamic SOQL; a bound empty
  pattern matches a null field.
- **Cursor governor limits are charged.** `Limits.getApexCursors`,
  `getApexPaginationCursors`, and `getApexPaginationCursorRows` always
  returned 0. A cursor and its rows are now charged when it opens, with no
  SOQL query counted then, and each `Cursor.fetch` and
  `PaginationCursor.fetchPage` counts a fetch call, a SOQL query, and the rows
  it returns. Both cursor kinds are limited to 50 per transaction and
  pagination cursors to 100,000 rows, with sfapex's `LimitException`
  messages. `getCursorWithBinds` and `getPaginationCursorWithBinds` with
  `AccessLevel.USER_MODE` now enforce object access.
- **A pagination cursor for a query with no results is empty.**
  `Database.getPaginationCursor` and `getPaginationCursorWithBinds` threw for
  a query that matched no records; they now return a cursor whose
  `getNumRecords()` is 0.
- **`JSON.serialize` of a `DescribeSObjectResult` writes every attribute and
  the `urls` map.** Only nine attributes were written. All 46 are now written
  in sfapex's order, followed by the object's REST resource URLs, so code
  that reads the org's API version from them finds it. Child relationship and
  record type entries use sfapex's keys.
- **`JSONParser` reads its input as a stream.** Invalid JSON produced no
  tokens, so a `nextToken()` loop never ended. The parser now returns the
  tokens before the invalid part and then throws a `JSONException` naming the
  problem and its location, and reads several top-level values separated by
  whitespace.
- **JSON deserialization into Apex classes skips transient fields.**
  `JSON.deserialize` and `JSONParser.readValueAs` set transient fields and ran
  transient property setters. `JSON.deserializeStrict` rejects a key that
  names no field with "Unknown field: <Class>.<key>" and one that names a
  transient field with "Field is not deserializable: <Class>.<field>",
  including in nested objects.
- **JSON deserialization into an SObject drops unknown keys ending in `Id`.**
  A key such as `entryId` became a field, and a later update failed.
  `JSON.deserializeStrict` now rejects it with "No such column".
- **Property getters run when a method called by an accessor reads the
  property.** A setter that called a helper reading the property gave the
  helper null instead of running the getter, for instance and static
  properties alike. Inside an accessor body the property name, `this.<name>`,
  and `<Class>.<name>` refer to the backing field.
- **Cast failures name types as sfapex does, and collection casts are
  checked.** "Invalid conversion from runtime type" messages omitted the
  namespace of built-in types (`System.SelectOption`); they now use
  sfapex's spelling, which code that parses the message depends on.
  Casting a value that is not a `String` or `Id` to `Id` throws "Invalid id".
  A list cast now requires a compatible element type, a set cast the same
  element type, and a map cast the same key type, so casting a
  `List<SelectOption>` to `List<Url>` fails. Casts between `List<Schema.X>`
  and `List<X>` succeed, and deserializing into an inner class named like an
  SObject (`List<Outer.AuthSession>`) produces instances of the class.
- **Casting a list to an SObject type follows the operand's static type.** A
  list typed `Object`, such as a value from `getPopulatedFieldsAsMap()`, no
  longer converts to its single row; it throws "Invalid conversion from
  runtime type List<Contact> to SObject". `(Contact) parent.Contacts`
  compiles. `instanceof` judges a list by its declared element type rather
  than its first element. `getPopulatedFieldsAsMap()` leaves out a child
  subquery that matched no rows, and `isSet()` throws "Invalid field" for a
  child relationship name.
- **Strings in `Id`-typed collections are converted where they are read.** A
  `Map<Id, String>` passed as a `Map<Id, Id>`, or a `List<String>` cast to
  `List<Id>`, now yields 18-character Ids when elements are read through the
  `Id` type and throws "Invalid id" for one that is not an Id.
  `new Set<Id>(m.values())` on such a map no longer throws "Invalid
  initializer type". `Map<Id, V>` methods and map literals reject a `String`
  key that is not an Id with "Invalid id: <key>". "Illegal assignment" errors
  print generic types without spaces (`Map<String,String>`).
- **Numeric return values take the declared return type.** An `Integer`
  returned from a method declared `Decimal` still divided as an `Integer`, so
  `days / 7` gave 1 instead of 1.428571.
- **Decimal arithmetic fixes.** `Decimal.valueOf('18') * 0.18` was rounded to
  3.2 instead of 3.24. `stripTrailingZeros()` left `45.0` unchanged; it now
  follows `java.math.BigDecimal`, so `4500.0` becomes `4.5E+3` and
  `toPlainString()` prints `4500`.
- **Dates and Datetimes support `+=` and `-=` with a day count.** Adding
  whole days to a `Datetime` adds 24 hours per day, as sfapex does, so a
  day crossing a daylight saving change no longer comes out as 23 or 25 hours.
- **A `Date` is accepted where a built-in method takes a `Datetime`.**
  `TimeZone.getOffset`, `Datetime.isSameDay`, `JSONGenerator.writeDateTime`,
  and `Map.put` into a `Map<String, Datetime>` failed for a `Date` argument;
  it is converted to midnight GMT. `JSONGenerator.writeDateTime` writes
  milliseconds, as `JSON.serialize` does.
- **`Datetime.format` pads numeric fields to the pattern's letter count.**
  `HHH` rendered `077` instead of `007` and `ddd` rendered `21` instead of
  `021`. The `W`, `D`, `k`, and `K` letters are now supported.
- **`TimeZone.getTimeZone` returns GMT for an unknown Id.** `getID()` returned
  the Id passed in; it now returns `GMT`, which code checks to detect invalid
  input.
- **`Formula.builder()` fixes.** In a static method of a class with an
  instance field named `formula`, `Formula.builder()` resolved to the field
  and failed to compile. `build()` now throws `FormulaValidationException` for
  a reference to a field the context type does not have. In code running in a
  namespace, bare custom field names in the formula resolve to the
  namespace's fields.
- **Formula `=` and `<>` with a blank date, datetime, time, or number are
  null.** Two blank dates compared as equal, so a validation rule such as
  `Date_End__c = Date_Start__c` rejected a record with both blank. Blank text
  still compares as the empty string.
- **Formula Time arithmetic is in milliseconds.** `Time - Time` gave
  fractional days and `Time + Number` shifted by days. The difference is now
  in milliseconds wrapped within a day, and a number shifts a Time by
  milliseconds, in selected values and in `WHERE`, `ORDER BY`, and aggregates.
- **Formula comparisons of a DateTime with `NOW()` work in `WHERE` clauses.**
  `Stamp__c <= NOW()` matched no rows and `Stamp__c > NOW()` matched every row
  on the same day, although the selected values were correct.
- **Formula fields filtered on `ISBLANK` over `$Setup` or `$CustomMetadata`
  can be queried.** Filtering on such a field failed with "unsupported ISBLANK
  argument type".
- **Roll-up summary filters on formula fields are evaluated.** A roll-up
  whose filter named a child formula field always came out 0. Undeleting a
  child queried with only its Id now recalculates its parent's roll-ups.
- **A formula field that declares a default value is rejected** with "Can not
  specify a defaultValue for CustomFields that have a formula".
- **`$Setup` and `$CustomMetadata` in field default values are evaluated.** A
  default of `$Setup.Setting__c.Field__c` was stored as the formula text, and
  inserts that left a Number field unset failed. The default now reads the
  running user's effective setting value, and takes the namespace in packages
  and namespaced source. `aer package edit field` has a `--default-value` flag.
- **`getPopulatedFieldsAsMap()` in before-insert triggers matches
  sfapex.** It listed fields set to null and null formula fields, and left
  out Checkbox fields; it now leaves out nulls and includes every Checkbox.
- **Time fields in child subquery rows are `Time` values.** They came back as
  their stored text, so `hour()` failed.
- **Writing a field on a grandchild subquery row keeps its other fields
  readable.** Reading another queried field threw "SObject row was retrieved
  via SOQL without querying the requested field".
- **`SObject.isSet` resolves field names without regard to case** and throws
  "Invalid field: <name>" for a name that is not a field.
- **`putSObject` checks the relationship.** Putting a record of a type the
  lookup cannot reference throws "Illegal assignment from <type> to <type>",
  and putting a record on a custom metadata relationship throws "Relationship
  <name> is not editable".
- **`getOrgDefaults()` without an org-level record has no populated fields.**
  `SetupOwnerId` was set to the org Id.
- **Custom metadata relationships to `EntityDefinition` and `FieldDefinition`
  hold durable ids.** A custom object's relationship held its API name, so a
  join against `EntityDefinition.DurableId` found no match; it now holds the
  15-character `01I` id, as in sfapex. A record naming an object or field
  the schema lacks is reported as invalid metadata, or skipped under
  `--skip-errors`. In user mode, `FieldDefinition` and `EntityParticle` leave
  out fields the running user cannot read, a custom metadata query leaves out
  records whose `FieldDefinition` relationship names such a field, and an
  `EntityDefinition` query that does not select `QualifiedApiName` no longer
  returns no rows.
- **Permission set group assignments point at the group's permission set.** An
  assignment inserted with only `PermissionSetGroupId` had a null
  `PermissionSetId`, so `PermissionSet.Name` on it was null. A group inserted
  from Apex has the `Updated` status, and adding a component marks it
  `Outdated`.
- **`Type.forName` resolves bare names only in `System` and `Schema`.**
  `Type.forName('test')` returned null; it now returns `System.Test`, and a
  bare name from another namespace (`SaveResult`) returns null.
  `Type.forName('string')` returns `String` and `Type.forName('int')` null.
- **A static field read through a qualified type name binds like the
  unqualified form.** `System.RestContext.request` failed with "undefined
  static field" when nothing had been assigned.
- **Built-in class fields are checked at compile time.** Reading a field a
  built-in class does not declare fails with "Variable does not exist" rather
  than at run time. About 100 missing fields and 200 superclasses of built-in
  classes were added or corrected, among them `defaultValue` and `url` on
  `ConnectApi.PicklistValues`. `ConnectApi` objects print their fields in
  sfapex's order. `ConnectApi.RecordUi.getPicklistValuesByRecordType` sets
  `defaultValue` and `url`, throws `INVALID_TYPE` for an object the user cannot
  read, leaves out unreadable fields, and returns `controllerValues` and
  `validFor` for dependent picklists.
- **`ApexClass` field describes match sfapex.** `ApiVersion` and
  `LengthWithoutComments` are not nillable, and `NamespacePrefix` is not
  createable or updateable.
- **`User` has the `DelegatedUsers` child relationship.**
- **`System.AccessLevel` values compare by identity and print as sfapex
  does.** An `AccessLevel` carried through a queueable is distinct from the
  original in `==`, `equals`, sets, and map keys, and `String.valueOf` renders
  its fields.
- **`Quiddity.RUN_INTEGRATION_TESTS` is available.** Anonymous Apex runs as
  `ANONYMOUS`, `@IntegrationTest` methods run as `RUN_INTEGRATION_TESTS` with
  a 25 MB heap limit, `Quiddity.values()` uses the org's order, and
  `getQuiddityShortCode` returns the org's code for every constant.
- **`AsyncInfo` reports the configured queueable delay and maximum depth in
  tests.** They were null for every queueable run by `Test.stopTest()`.
- **A failed async job's `AsyncApexJob` keeps its phase status in a test.** A
  queueable that throws during `Test.stopTest()` stays `Processing`, and a
  batch keeps the status of the phase that threw, as in sfapex; aer wrote
  `Failed`. "No more than one executeBatch can be called from within a test
  method" cannot be caught.
- **One round of deferred async work runs after a test method.** A queueable
  → future → queueable chain started in `Test.stopTest()` ran every hop and a
  long chain failed with "Too many async jobs enqueued". A future method's
  exception stack trace starts at the future method.
- **Queueables may implement `Database.RaisesPlatformEvents` and
  `Messaging.InboundEmailHandler`.** `System.enqueueJob` threw
  `AsyncException` for them.
- **Cache partitions are validated.** `Cache.Org.getPartition` and
  `Cache.Session.getPartition` created a partition for any name; an undefined
  partition now throws sfapex's "Invalid partition" exception. A bare name
  such as `'Default'` is qualified with the running code's namespace, or
  `local`. A cache partition passed to `aer test` as a single file is loaded.
- **`Matcher.replaceAll` and `replaceFirst` read Java replacement syntax.** An
  escaped `\$` was kept as a backslash, and `$1x` was read as a group named
  `1x` rather than group 1 followed by `x`.
- **An unclosed character class inside a group throws `StringException`.**
  `Pattern.compile('([a')` crashed the run.
- **`TriggerOperation.valueOf` throws `NoSuchElementException`** for a name
  that matches no constant.
- **Compound assignments work as constructor arguments.** `new
  Counter(depth += 1)` failed to compile.
- **`new List<Item>(arr)` copies an inner-class array element by element.** It
  returned a one-element list holding the array.
- **`Messaging.renderStoredEmailTemplate` fails for deleted records** with
  `EmailTemplateRenderException` "ENTITY_IS_DELETED".
- **Flow Send Email actions honor their recipient and logging inputs.**
  `recipientId`, `relatedRecordId`, `logEmailOnSend`, `recipientAddresses`,
  and `emailAddressesArray` were ignored, so a logged email created no Task.
  An action with no recipients faults with "0 recipients". A flow email no
  longer counts toward `Limits.getEmailInvocations()`.
- **Record-triggered flow apex actions run in element order and batch across
  the trigger.** An action that ended a flow ran once per record; each action
  now runs once with the requests of every interview that reaches it, in
  element order, and an invocable method without parameters runs once per
  batch. Output parameter mappings (`outputParameters`) are assigned to their
  flow variables.
- **A record-triggered flow fault from an apex action is a `DmlException`.**
  An exception an action threw reached the DML caller as its own type; it is
  now wrapped in the `CANNOT_EXECUTE_FLOW_TRIGGER` `DmlException` sfapex
  raises.
- **An after-save flow's Custom Error element fails the save** with
  `FIELD_CUSTOM_VALIDATION_EXCEPTION` and rolls back, or fails only that record
  in a partial save.
- **Flow fixes.** A loop's `assignNextValueToReference` variable is assigned
  on each iteration. `Flow.Interview.getVariableValue` returns a list of the
  class for an Apex-defined collection, with the class's field names. In
  namespaced source, a record variable holds the namespaced object type.
  `Flow.Interview.createInterview(namespace, name, inputs)` finds flows by
  namespace, including a packaged flow from subscriber code.
- **Package files must be named for a namespace.** A file such as
  `ns1-patched.pkg` loaded under the namespace `ns1-patched`, and every
  reference to it failed. Loading or writing such a file is now an error that
  explains how to name it, and a type check failure naming an unregistered
  namespace adds a tip listing the registered ones.
- **`aer package mock` accepts Activity formula fields that reference a field
  only Task or Event has.**
- **A subscriber's `Outer.Inner` reference stays the subscriber's class** when
  a package loaded from source (`path@ns`) declares a class of the same name.
- **Classes nested in a test class are left out of coverage totals.**
- **`Task.Owner` and `Case.Owner` resolve for the default user outside
  tests.**
- **DataWeave additions.** Type directives, `is`, `as`, `dw::core::Types`,
  parameter defaults, overloaded functions, `Key` values,
  `multipart/form-data`, doctype declarations, and the `dw::module::Mime`,
  `dw::module::Multipart`, `dw::xml::Dtd`, and `dw::Runtime` introspection
  functions are supported. Writing a `Key` as `application/apex` fails as in
  sfapex. Keys written to an Apex class match its fields without regard to
  case, an undeclared key fails with "Invalid field", and an `Integer` field
  takes whole numbers only.

## v1.4.16 — 2026-09-24

- **Apex values reach DataWeave in the forms sfapex passes them.** A `Map`
  kept only its `String`-keyed entries, an Apex object's fields came out in an
  arbitrary order, `Decimal` values lost precision, a `Datetime` did not work
  with the temporal operators, and `Set`, `Time`, `Date`, `Id` and enum values
  were not converted. Map keys are now converted to text, object fields are
  written in name order, and each type arrives as its DataWeave equivalent.
  Inputs read as `application/json`, `application/xml`, `application/csv` or
  `text/plain` accept only a `String`, `Id` or `Blob` and fail other values with
  sfapex's error, and selecting a collection held by a `Map` passed as
  `application/java` fails as in sfapex. Numbers are formatted with the
  Java locale data sfapex uses, and `now()` reads the clock in GMT.
- **A comment after an input directive's MIME type no longer breaks a
  DataWeave script.** A header line such as
  `input message application/java // accepts both XML and JSON` failed with
  `undefined variable: accepts`.
- **User-mode upsert reports field access failures like insert and update.**
  `Database.upsert` with `AccessLevel.USER_MODE` threw `SecurityException`
  "Access to entity ... denied" when a record wrote a field the running user
  cannot edit. It now throws a `DmlException` with
  `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY` when `allOrNone` is true, and with
  `allOrNone=false` returns a failed `UpsertResult` for each failing row while
  the other rows are upserted. Missing create or edit access on the object
  still throws `SecurityException`.
- **Single-record user-mode DML with `allOrNone=false` returns a failed
  `SaveResult`.** `Database.insert` and `Database.update` with
  `AccessLevel.USER_MODE` threw a `DmlException` for a single record that
  wrote a field the running user cannot edit, even with `allOrNone=false`.
- **Assigning a permission set to a user twice fails with `DUPLICATE_VALUE`.**
  A second `PermissionSetAssignment` for the same user and permission set was
  inserted; it now fails as in sfapex, and with `allOrNone=false` only the
  duplicate row fails.
- **Each site has a guest user.** `Site.GuestUserId` was null. Each site now
  has a guest user with `UserType` `Guest`, no role, and the site's guest
  profile ("<site label> Profile"), which is created with the Guest license
  when source does not define it.
- **Guest users cannot have a role.** Inserting a guest user with a
  `UserRoleId`, or adding a role to an existing guest user, fails with
  `FIELD_INTEGRITY_EXCEPTION` "Guest Users cannot have a user role". Moving a
  user who is not a guest user onto a guest profile fails with
  `FIELD_INTEGRITY_EXCEPTION` "Changing User Type from ... is not allowed".
- **SOQL `INCLUDES` and `EXCLUDES` follow sfapex's semantics.** An item
  naming several values joined by semicolons (`INCLUDES ('AAA;DDD')`) matches a
  record that selected all of them in any order; it matched only when the
  values were stored next to each other in that order. `EXCLUDES` returns
  records with nothing selected, while `NOT (... INCLUDES ...)` does not. A
  null bind inside the parentheses matches records with nothing selected. The
  following forms are now rejected with the platform's errors: a value list
  supplied as a bare literal or bind instead of written in parentheses in the
  query, a `List` or `Set` bound inside the parentheses, and `INCLUDES` on a
  field that is not a multi-select picklist. A SOQL syntax error in
  `Database.queryWithBinds` is reported as a `QueryException`.
- **External Service registration fixes.** A schema with a `$ref` naming
  nothing the schema declares failed to load and printed library log lines in
  the middle of `aer test` output. The operations that use such a reference are
  now dropped, each reported as a registration warning, and the rest of the
  service class is generated; the error names each unresolvable pointer and its
  line. A `$ref` into another document or a `trace` operation fails the
  registration, as in Salesforce. `HEAD` and `OPTIONS` operations are
  generated, a class is generated only for a definition an operation uses, and
  an operation with no parameters and no request body has no `_Request` type or
  method argument.
- **Coverage counts the `return` line of `return [SELECT ...]`.** When the
  query started on the line after `return [`, or the query was followed by a
  method call or field access (`return [SELECT ...].size()`), the return line
  was reported uncovered even when it ran.

## v1.4.15 — 2026-09-23

- **DataWeave scripts can call functions from the org's other DataWeave
  resources.** A call such as `exampleDataWeaveUtils::generate(true, order,
  textParam)` failed with `DataWeaveScriptException: undefined variable`; the
  module is now loaded from the DataWeave resource of that name, as in
  sfapex. XML output keeps elements in declaration order, includes the XML
  declaration, and honors the `skipNullOn` and `indent` writer properties, and
  an Apex `Map` input is written in insertion order.
- **Related records in subquery rows carry their own Ids.** A subquery row
  took each related record's Id from the first relationship the subquery
  joined, so selecting a formula that references the parent together with
  `Product2.Name` in an `OrderItems` subquery gave `Product2` the Order's Id,
  and `Owner` in a `Contacts` subquery that also selected `Account.Name` got
  the Account's Id. A relationship two levels deep (`Account.Owner`) had no Id.
  A selected parent lookup no longer appears twice in the row.
- **Name-pointing relationships behave as `Name` records.** `Task.What`,
  `Task.Who`, and the `Owner` of Task, Case, and Lead are typed as `Name`, both
  at compile time and at run time: `getSObjectType()` returns `Name`,
  `String.valueOf` prints `Name:{Id=..., Name=...}`, `JSON.serialize` types
  them as `Name`, and casting one to `Account` throws a `TypeException`.
  Assigning, casting, and `instanceof` against an object the relationship can
  point at still compile. When test data isolation hides the related record,
  such as the running user, the relationship is left out of the queried record
  even if only its Id was selected, as in sfapex.
- **Queried related records print their fields in `SELECT` order.** Related
  records printed as `Account:{}`; they now print the Id and then the selected
  fields in the order the query named them.
- **`JSON.serialize` writes a subquery row's parent lookup first.** A child
  row's lookup to its parent (`AccountId`, `WhatId`) is written first, whether
  or not the subquery selected it, as in sfapex.
- **SObject type mismatches fail to compile.** Passing an SObject of another
  type, the `SObject` base type, or a `Name` record where a specific SObject
  type is expected is a compile error, as is returning a final primitive with
  no conversion to the return type. `instanceof` between two different concrete
  SObject types is reported as always false and a cast between them as
  incompatible. Collection types in error messages print without spaces between
  type arguments (`Map<Id,Account>`).
- **Undeleting a list with records of several types runs each type's triggers
  on its own records.** Every type's triggers received the whole list, so an
  Account trigger saw Opportunities.
- **Changing a class or trigger's `-meta.xml` file takes effect on the next
  run.** A changed API version in a meta file was ignored until another file
  changed.
- **Flows reading a field through a polymorphic branch
  (`Owner:User.CreatedDate`) read it from the branch's object.**

## v1.4.14 — 2026-09-22

- **`Datacloud.FindDuplicates` reports match confidence the way sfapex
  computes it.** Every match previously reported a confidence of 100.0.
- **Duplicate results carry the engine, errors and additional information.**
  A `DuplicateResult` serializes with camelCase keys as in sfapex, and
  includes `matchEngine` (`ExactMatchEngine` when every rule item is exact,
  `FuzzyMatchEngine` otherwise), `errors` and `additionalInformation`, with one
  field diff per differing field. `isAllowSave` follows the rule's insert or
  update action according to whether the record has an Id.
- **`JSONParser` reads fields in the order they were written.**
  `JSON.createParser` returned an object's fields in an arbitrary order, and
  `skipChildren()` stopped early when objects and arrays were nested inside
  each other.
- **A reference to an undefined name that starts with an uppercase letter
  fails to compile.** Such a name, for example a constant a class no longer
  declares, compiled and failed only when the line ran. It now reports
  "Variable does not exist" at compile time, as does an undefined name inside
  a map literal's keys or values.

## v1.4.13 — 2026-09-21

- **Child subqueries without `ORDER BY` return rows in insertion order.** They
  were sorted by `CreatedDate` descending, to the second, so two children
  inserted in different seconds came back newest first. They now come back in
  the order they were inserted, as in sfapex.
- **The `TZ` environment variable sets the default user's time zone on every
  run.** With no `--timezone` configured, the default user takes its time zone
  from `TZ`, but a run reused the cached database built under an earlier run's
  `TZ`, so a changed `TZ` was ignored.

## v1.4.12 — 2026-09-21

- **`TimeZone.getDisplayName()` returns sfapex's display names.** It
  returned the time zone Id, such as `America/Los_Angeles`, or `UTC` for GMT.
  It now returns the current GMT offset, the long name for the season in
  effect, and the Id, as in `(GMT-07:00) Pacific Daylight Time
  (America/Los_Angeles)`.
- **US time zones keep their standard and daylight abbreviations in formatted
  datetimes.** From 2026-11-01 `America/Vancouver` stays on UTC-7, and aer
  rendered that period as `MST` in `format('z')` and `formatLong()`. These now
  render `PST`, as sfapex does.
- **`Type.forName` returns null for an SObject the calling class's API version
  does not have.** For example, `Type.forName('FlowDefinitionView')` returns
  null in a class before API 46.0. `JSON.deserialize(json, null)` now throws
  `NullPointerException`, as in sfapex.
- **Exceptions thrown by a `StubProvider` from `toString` reach the caller.**
  `String.valueOf(stub)`, `+`, and `+=` on a stub whose type overrides
  `toString` returned the default stub string when the provider threw. The
  exception now propagates.
- **Async jobs still queued when a test method returns are run.** A batch,
  queueable, or `@future` job enqueued without a following
  `Test.stopTest()` was dropped. It now runs at the end of the test method, and
  an uncaught exception from the job fails the test with the exception's own
  message.
- **Reading an unselected parent lookup on a subquery child row throws.** A
  child row from a parent-to-child subquery returned the parent Id for its
  lookup back to the parent even when the subquery did not select it. Reading
  that field with dot notation or `get()` now throws `SObjectException`, as in
  sfapex, and `getPopulatedFieldsAsMap()` still includes it.

## v1.4.11 — 2026-09-21

- **Queues can own Orders, and queue ownership rules are enforced.** Setting
  `Order.OwnerId` to a queue failed with `FIELD_INTEGRITY_EXCEPTION`, "Owner
  ID: id value of incorrect type"; `Order.OwnerId` and `Macro.OwnerId` now
  accept a queue or a user, and `ApprovalWorkItem` has an `OwnerId` field. On
  insert and on an update that changes the owner, after before triggers run, a
  queue that does not list the record's object fails with `INVALID_OPERATION`,
  "Queue not associated with this SObject type", and any other group type fails
  with `INVALID_CROSS_REFERENCE_KEY`; an Order accepts any group as its owner.
  Previously the check ran only on insert, before before triggers, and was
  skipped for `Database.insert` with `allOrNone` set to `false`.
- **Deleting a queue or its `QueueSobject` row is refused while the queue owns
  records.** Deleting a `QueueSobject` row while its queue owns records of that
  object, or deleting a queue that owns records of an object it lists, fails
  with `DELETE_FAILED` and names up to five of the records, ordered by Id, as
  sfapex does. Deleting a group also deletes its `GroupMember` and
  `QueueSobject` rows, where it previously failed. A queue-owned record other
  than an Order is reassigned to the deleting user when it is deleted, and an
  undeleted record keeps its stored owner.
- **Queue-owned Cases and Orders give the queue read access to their
  Account.** A group that owns a Case or an Order on an Account gets an
  `AccountShare` row with `RowCause` `ImplicitParent` and Read access, which is
  added, moved, and removed as the record's owner or Account changes and as the
  record is deleted and undeleted.
- **`Opportunity.ExpectedRevenue` is calculated.** The field was always null,
  so a filter on it matched no rows. It is now `Amount * (Probability / 100)`
  on every save, computed in double arithmetic without rounding to two decimal
  places (12345.67 at 7% is `864.1969000000001`, as in Salesforce), recomputed
  after before-save automation changes either value, and updated when line item
  totals change `Amount`.
- **Exceptions thrown by static property setters reach the caller.** A static
  property setter that threw had its exception discarded and the assigned value
  was stored anyway. The exception now propagates and the property keeps its
  previous value.
- **A Visualforce component property setter that throws fails the email
  render.** When a component controller's setter threw while an `assignTo`
  attribute was applied, the render finished with the property unset.
  `Messaging.renderStoredEmailTemplate` now throws
  `System.EmailTemplateRenderException` with the original message under
  `EMAIL_TEMPLATE_MERGEFIELD_ERROR`, as sfapex does. The attribute value
  also no longer overwrites what the setter stored.
- **Approval process and orchestration flows no longer break the test run.** A
  flow with process type `ApprovalWorkflow` or `Orchestrator` generated a class
  that failed to compile (for example "Method does not exist: do_Recall" for an
  approval recall path). These flows now do nothing when their entry criteria
  are met.  Support for Approval Process and Orchestration flows will be added
  in v1.6.

## v1.4.10 — 2026-09-19

- **An order's products are locked by the status category, not the literal
  `Draft` status.** A custom Order Status value grouped under Draft in the
  `OrderStatus` standard value set (for example "Order Processing") was treated
  as activated, and inserting an `OrderItem` on such an order failed with
  `ENTITY_IS_LOCKED`. `Order.StatusCode` is now derived from the Status value's
  category, and products are locked only when that category is Activated.
  Inserting an order whose status category is Activated fails with
  `FAILED_ACTIVATION` on `Status`, as in sfapex. `OrderStatus` records are
  queryable and follow the `Order.Status` value set, and the System
  Administrator profile holds `ActivateOrder` and `EditActivatedOrders`;
  neither permission lifts the lock.
- **Assignment rules are loaded from source and run on `Case` and `Lead`
  saves.** `assignmentRules` files were not read, so a query for an active
  `AssignmentRule` returned no rows and the assignment rule header on
  `Database.DMLOptions` had no effect. Each rule now has an `AssignmentRule`
  record. With `useDefaultRule` the object's active rule runs, and with
  `assignmentRuleId` the named rule runs whether or not it is active; setting
  both fails the DML with an uncatchable `UnexpectedException`. The first
  matching entry's queue or user becomes the owner, a matching entry with no
  assignee keeps the owner, and a record no entry matches goes to the org's
  default user.
- **`FlowOrchestrationInstance` and `FlowInterview` have their full field
  sets without Health Cloud metadata.** `FlowOrchestrationInstance` carried
  only `Id`, `Name`, and the audit fields unless the org's source included
  Health Cloud, so `new FlowOrchestrationInstance(TriggeringRecord = ...)`
  failed with "Variable does not exist: TriggeringRecord".
- **A property read through a `Schema.SObjectType.<Object>` chain has its own
  type.** Every expression starting with `Schema.SObjectType.` was typed as
  `Schema.DescribeSObjectResult`, so assigning
  `Schema.SObjectType.Contact.RecordTypeInfosByName.get('X').RecordTypeId` to
  an `Id` failed with "Illegal assignment from Schema.DescribeSObjectResult to
  Id".
- **Multi-currency is detected from validation rules and formula fields, and
  roll-up summaries describe with the type of the field they summarize.** A
  validation rule or formula field referencing `CurrencyIsoCode` was rejected
  at startup, or dropped under `--skip-errors`, because the field did not exist
  yet; such a reference now enables multi-currency in `aer test`, `aer exec`,
  and `aer server`. An object whose only currency field is a roll-up summary
  now receives `CurrencyIsoCode`. A `SUM`, `MIN`, or `MAX` roll-up of a
  currency, percent, date, or datetime field describes as `CURRENCY`,
  `PERCENT`, `DATE`, or `DATETIME`, and a `COUNT` describes as `DOUBLE` with
  precision 18 and scale 0, where roll-ups were previously typed as double or
  string from the operation alone. `aer server` also applies a detected feature
  to objects loaded or deployed after the detection.
- **`OrderShare` has `OrderId` and `OrderAccessLevel` when Order's sharing
  model is Private or Public Read Only.** `OrderShare` carried the
  custom-object share fields `ParentId` and `AccessLevel`, so code written for
  an org with a private Order failed with "Variable does not exist: OrderId"
  and "Didn't understand relationship 'Order' in field path". It now has
  `OrderId`, `OrderAccessLevel`, `UserOrGroupId`, and `RowCause`, with `OrderId`
  traversed as `Order` in SOQL. When Order is Public Read/Write, `OrderShare`
  does not exist, as in sfapex.
- **`MiddleName` and `Suffix` are available on `User`.** Referencing either
  field on `Lead` or `Contact` enabled it, but `new User(MiddleName = ...)`
  failed with "Variable does not exist: MiddleName". A reference on `User` in a
  constructor, a field access, or a SOQL field path now enables the fields on
  `User`, `Contact`, and `Lead`.
- **A lookup filter comparing two checkboxes matches, and a lookup filter
  failure reports `FIELD_FILTER_VALIDATION_EXCEPTION`.** A filter item
  comparing a checkbox on the source record to a checkbox on the target never
  matched, so a filter joining such an item with AND rejected every record with
  "Lookup filter failed for field <name>". Checkbox items are now compared as
  Booleans. A failed filter surfaced as `UNKNOWN_EXCEPTION` in a
  `DmlException`, or `STORAGE_FAILED` in a `Database.Error`, with no field
  names. It now reports `FIELD_FILTER_VALIDATION_EXCEPTION`, names the lookup
  field, and carries the filter's error message, or "Value does not exist or
  does not match filter criteria." when the filter defines none.

## v1.4.9 — 2026-09-17

- **`aer package mock` captures a package's custom permissions.** A subscriber
  permission set or permission set group that enables a managed package's
  custom permission (`pkg__Can_Unmerge`) failed to load with "In field:
  customPermission - no CustomPermission named ... found" when the package came
  from `aer package mock`, which never queried `CustomPermission`. The mock now
  stores the namespace's custom permissions and the grants each of the
  package's permission sets holds. `aer package list` shows a Custom
  Permissions section, and `aer package unpack` writes
  `customPermissions/<Name>.customPermission-meta.xml` and the
  `<customPermissions>` entries in each permission set.
- **`--skip-errors` no longer drops validation rules on `Task` and `Event` that
  reference custom fields defined on `Activity`.** With `--skip-errors`, rules
  with unresolvable references were pruned before the `Activity` fields were
  copied onto `Task` and `Event` and before `RecordTypeId` gained its
  `RecordType` relationship. Rules are now checked after those fields exist,
  and every removed piece of metadata is reported once under an "invalid
  metadata" header.
- **A validation rule whose name is longer than 40 characters is rejected.**
  Salesforce refuses such a rule at deploy ("Value too long for field:
  fullName maximum length is:40"); aer now reports it during startup whether
  or not the rule is active, and drops it under `--skip-errors`.

## v1.4.8 — 2026-09-16

- **Reopening a persistent database no longer duplicates `FieldPermissions`
  rows.** Every full startup against an existing `--db` database ran the profile
  and permission set seeding again and inserted each field permission a second
  time. Seeding now skips a field that already has a row for the parent and
  updates the row only when its read or edit flag differs, so a database opened
  twice holds the same `FieldPermissions` rows as one opened once.
- **Class loading against a shared PostgreSQL database no longer reads the
  whole `ApexClass` table once per class.** The first VM to load into a
  PostgreSQL pool treated every class as already having a row and looked each
  one up with a full table read, so a project with several thousand classes
  spent minutes in "startup: loading classes" where SQLite took under two
  seconds. Classes not yet in the table are now inserted directly, and the
  `ApexTypeImplementor` table is read once per load instead of once per class.
  The skipped lookup also matched names loosely and bound a namespaced class to
  an unnamespaced `ApexClass` row of the same name; the namespaced class now
  gets its own row.
- **Built-in Revenue Cloud contract types are seeded only into empty tables.**
  Every full startup against an existing `--db` database inserted the built-in
  `ContractTypeConfig` records again and wrote the built-in `ContractType` and
  `ContextUseCaseMapping` field values back over user edits. A database copied
  in with `--bootstrap-db` whose contract type has a DeveloperName other than
  `Default` gained a second, seeded Default type with its own configs, and a
  database holding more than one `ContractType` could take the wrong one as the
  default. The built-in records are now written only when the type's table is
  empty. The default `ContractType` is resolved by DeveloperName, and the
  built-in `ContractTypeConfig` records are skipped when no Default type exists.

## v1.4.7 — 2026-09-16

- **`aer test` no longer hangs at startup on Windows.** When a permission set
  or custom application file was empty or could not be identified as metadata,
  aer searched the file's parent directories without stopping at the drive
  root, so a run given an absolute path stayed at "startup: building schema..."
  with no further output. The search now stops at the root of the drive.

## v1.4.6 — 2026-09-11

- **A list custom setting's `getAll()` returns its records in creation order in
  a read-only map.** The map was built by iterating an Id-keyed map, so two
  consecutive `getAll()` calls in one test method could return differently
  ordered key sets. The map now iterates in creation order as on sfapex: a
  bulk insert keeps its list order, later inserts append, updating or renaming a
  record keeps its position, and deleting a Name and reinserting it moves it to
  the end; `values()` follows `keySet()` order. The returned map is also
  read-only: `put`, `putAll`, `remove`, and `clear` throw an uncatchable
  `System.FinalException` "Collection is read-only", matching sfapex. A copy
  made with the `Map` constructor stays mutable.
- **A rejected update no longer breaks the next update of the same record.** An
  explicitly nulled field was remembered against the record's Id and reapplied
  to later saves, so after `Database.update(new Contact(Id = id, LastName =
  null), false)` was rejected, an unrelated `Description`-only update of that
  same Contact failed with `REQUIRED_FIELD_MISSING` for `LastName` even though
  the stored `LastName` was still populated. Explicit nulls now travel only on
  the record being saved, so a sparse update touches only the fields it sets,
  and a lookup cleared by a successful update stays cleared.
- **REST queries with a child subquery return only the fields the subquery
  selected.** A query such as `SELECT Id, (SELECT LastName FROM Contacts) FROM
  Account` answered with every field on the root record and, on each child
  record, every field aer had populated, the Id, the foreign key, and a nested
  copy of the parent, with no `attributes` on the child. Child records are now
  narrowed to the subquery's own field list and carry `attributes` (`type` and
  `url`), the root record is narrowed to its own selection, and a subquery that
  matches no rows answers `null`. `Profile` also gained its `Users`,
  `MobileSettingsAssignments`, and `OrgEmailAddressSecurityItems` child
  relationships, so `SELECT Id, (SELECT Username FROM Users) FROM Profile` type
  checks.
- **Packaged lookup filters, field sets, list views, and global-variable
  formulas resolve to the package's own fields.** These reference package fields
  by their bare names, and the package merge left them unqualified. Loading such
  a package into source developed in its own namespace (`--default-namespace
  app`) applied the consumer's namespace to them instead and failed with
  "unresolvable lookup filter references"; without a consumer namespace, a
  packaged list view reported the unprefixed object name, a field set member
  path read the unprefixed field, and a formula reaching a package field through
  `$CustomMetadata`, `$Setup`, `$ObjectType`, `$User`, `$Profile`,
  `$Organization`, or `$UserRole` evaluated to null. Each reference is now
  qualified with the owning package's namespace when the package defines the
  object or field it names. A packaged formula referencing a geolocation or
  address component (`Site__Latitude__s`) now loads, and a packaged Activity
  formula referencing a standard field only the sibling activity object defines,
  such as `CallDurationInSeconds` on the Event copy, no longer keeps the package
  from loading.

## v1.4.5 — 2026-09-11

- **`ConnectApi.ChatterFeeds` batch reads return stored feed items and
  comments.** `getFeedElementBatch`, `getCommentBatch`, and the pre-31.0
  `getFeedItemBatch` reported every Id as "Resource not found.", so a
  `FeedItem` inserted through DML in a `SeeAllData` test could be read with
  `getFeedElement` but not in a batch. Each Id is now answered in the order
  given: a stored `FeedItem` or `FeedComment` is a success result, an Id whose
  key prefix is not the batch's object is an error result "Invalid identifier:
  <id>", and an Id with the right prefix that names no record is "Resource not
  found.". A stored feed item is a `ConnectApi.FeedItem` from every entry point
  that returns a `ConnectApi.FeedElement`, so casting the result to
  `ConnectApi.FeedItem` succeeds.
- **`Crypto.generateDigest` computes SHA3 digests.** Passing `SHA3-256`,
  `SHA3-384`, or `SHA3-512` threw `System.SecurityException` "SHA3-512
  MessageDigest not available"; each now returns the digest as on Salesforce,
  in any spelling Salesforce accepts.

## v1.4.4 — 2026-09-10

- **SOSL `LIMIT` clauses apply to fixed search results.** A top-level `LIMIT`
  and a `LIMIT` inside a `RETURNING` clause were parsed and then ignored, so
  `Search.query`, `Search.find`, and an inline `[FIND ...]` returned every
  record set with `Test.setFixedSearchResults`. The per-object limit now caps
  that object's results after its `WHERE` and `ORDER BY`, and the top-level
  limit caps the total across all returned objects, filling each object one
  record at a time in `RETURNING` order. A `:bind` in either limit is
  evaluated.
- **Dynamic SOQL rejects expression binds and reports unknown binds the way
  sfapex does.** `Database.query`, `countQuery`, `getQueryLocator`, the
  cursor methods, and their `AccessLevel` variants accepted any Apex expression
  as a bind, so a query string containing `:record.Id` or `:new List<Id>{...}`
  ran on aer and failed on sfapex. A bind is now read as an identifier:
  `:new ...` throws `System.QueryException` "unexpected token: 'new'", a dotted
  path such as `:record.Id` or `:this.value` throws "Variable does not exist:
  record.Id", a bare `:this` reports "Variable does not exist: this", and a
  bind naming no variable throws "Variable does not exist: nope" instead of an
  internal error. Inline SOQL and `queryWithBinds` are unchanged.
- **Every standard object that supports record types reports the Master
  record type.** `getRecordTypeInfos()`, `getRecordTypeInfosByDeveloperName()`,
  and the other record type accessors returned nothing for Case, Opportunity,
  Campaign, Contract, Order, Product2, Asset, Quote, and several hundred other
  standard objects when the org defined no record types for them, so
  `.get('Master')` returned null. Each now reports the synthetic Master record
  type (Id `012000000000000AAA`), matching sfapex, while `RecordTypeId`
  stays out of the describe field map, SOQL, and `FieldDefinition` until the
  org defines a record type for the object.
- **A Get Records filter can compare against a `$Flow` system variable.** A
  record-triggered flow whose lookup filter used a value such as
  `$Flow.CurrentDateTime` failed at runtime with "bind expression evaluation
  failed: undefined variable: $Flow", on the synchronous path and the
  asynchronous path alike. The value is now computed before the query and
  bound as a typed variable.
- **Apex sharing reasons shipped in a managed package work.** A package's
  sharing reasons were dropped when the package was merged, so
  `Schema.Obj__Share.RowCause.Reason__c` failed with "Variable does not exist:
  Reason__c". A packaged reason is now namespaced like a custom field: in a
  namespaced org the token evaluates to `ns__Reason__c` whether written bare,
  qualified, or in a different case, the share row stores that value, and the
  share object's `RowCause` picklist lists it. `RowCause.manual` evaluates to
  `Manual`.
- **A future method invoked from a queueable runs after the test method, not
  inside `Test.stopTest()`.** `Test.stopTest()` ran every job a job enqueued,
  so a queueable that invoked a future method drained the whole chain before
  the test's assertions ran. Matching sfapex, a future invoked from a
  queueable, a finalizer, or a trigger fired by the queueable's DML now runs
  once the test method returns, together with any job it enqueues; a future
  the test body invokes still runs inside `stopTest`. A future called from a
  batch job's `execute()` or from another future throws the catchable
  `System.AsyncException` with sfapex's message naming the class and
  method, and a future called from `finish()` throws `System.LimitException`
  "Too many future calls: 1".
- **An inherited field shadows an enclosing class's field of the same name.**
  An inner class extending a class that declares a field, inside an outer
  class declaring a field with the same name, bound a bare reference to the
  outer class's field whenever the inherited field came from a superclass, so
  a method call on it failed with "Method does not exist". The superclass
  chain is now searched before the enclosing classes, as in Apex.
- **Submitting a record whose object has no approval process fails with
  `NO_APPLICABLE_PROCESS`.** Such a submission was recorded as an ad hoc
  request to the given next approver and succeeded. Matching sfapex,
  `Approval.process` now throws "Process failed. First exception on row 0;
  first error: NO_APPLICABLE_PROCESS, No applicable approval process was
  found.: []", and with `allOrNone=false` returns a failed `ProcessResult` with
  that error and writes no `ProcessInstance`.
- **`aer package create` resolves inner types reached through a superclass and
  class arguments of generic types.** A class extending an inner class can
  name that class's sibling inner types unqualified, and a class extending a
  top-level class can name its inner types unqualified; `aer package create`
  rejected both with "Invalid type" or "unknown type" although `aer test`
  accepted them. A declared type mixing an SObject and a package class, such as
  `Map<Generator, List<Account>>`, was reported as "Illegal assignment from
  Map<ns.Generator, List<Account>> to Map<Generator, List<Account>>". Both
  shapes now build.

## v1.4.3 — 2026-09-09

- **An instance field declared as a single SObject and initialized from a query
  holds the row, not a list.** A field such as
  `User user = [SELECT MobilePhone FROM User WHERE Id = :UserInfo.getUserId()];`
  held the whole one-element result list, while assignments, local declarations,
  and static field initializers already took the single row.
- **`$Organization` fields resolve in formulas, and a bare Id reference in a
  text formula renders as the 15-character Id.** `$Organization.Id` evaluated
  to the whole `$Organization` object, so a formula field such as
  `CASESAFEID($Organization.Id)` displayed "$Organization:[Id=..., Name=...]";
  each field now reads from the org's `Organization` record, including fields
  `UserInfo` does not expose. A text formula whose whole expression is an Id or
  lookup field returned the 18-character Id while the same field inside a
  concatenation was already trimmed to 15 characters; both now render the
  15-character Id, matching Salesforce, for `$User.Id` and `$Organization.Id` as
  well as record fields, and a queried value agrees with a filtered one. A
  formula field referencing `$Organization` can be filtered on; it previously
  evaluated to null in a `WHERE` clause.
- **A formula field that reads through a polymorphic type qualifier can be
  filtered on.** Filtering on a formula such as
  `IF(ISBLANK(Parent__r.Owner:Queue.QueueName), …)` failed with "unsupported
  ISBLANK argument type", because the `Owner:Queue` segment was not recognized
  when the formula's field path was typed. Equals and `LIKE` filters on such a
  formula now work.
- **A DateTime subtraction against a `$CustomMetadata` value can be filtered on
  under PostgreSQL.** A formula subtracting a DateTime custom metadata value
  from a DateTime field failed with "cannot cast type interval to numeric" on
  PostgreSQL and silently gave 0 on SQLite, because a `$`-prefixed reference was
  typed as unknown. `$CustomMetadata` and `$Setup` references are typed from the
  referenced object's field and `$Label` references as text, so the subtraction
  yields a difference in days on both. The custom metadata record's developer
  name is matched exactly: Salesforce rejects a formula whose record segment
  differs in case from the record, and aer no longer accepts it either.
- **Same-named profiles and permission sets from several source directories
  merge entry by entry.** When two source directories both defined a profile,
  such as a base profile plus an overlay adding field permissions, the later
  directory's entry lists replaced the earlier one's.  A profile file is a
  partial representation, so the entries now merge by key the way a deploy
  does: the earlier directory's entries are kept, a later directory's entry
  replaces the one with the same object, field, record type, tab, or permission
  name, and a later default record type clears the earlier default for that
  object.
- **A null text value compares as the empty string in formula equality.** A
  comparison between a null text value and non-blank text returned null, so a
  validation rule such as `Parent__r.Text__c <> 'x'` never fired through a null
  `Parent__c` lookup and `Note__c <> 'x'` never fired for a blank text field.
  Matching Salesforce, `<> 'x'` is true, `= 'x'` is false, and `= ''` is true
  for a null text value. A numeric comparison with a blank operand still yields
  null.
- **A trigger reloaded after its file changed runs.** The server and watch mode
  re-parse a changed trigger file and update the running program in place, but a
  trigger loaded from source was reloaded without the name bindings it needs, so
  the first DML that fired it crashed on `Trigger.isBefore`.
- **Apex parses about twice as fast.** Every file was parsed with the parser's
  most expensive prediction mode. Files are now parsed with the cheaper mode
  first and re-parsed with the full one only when that fails, and `instanceof` no
  longer makes every type name in the file more expensive to read. The language
  aer accepts is unchanged, and syntax errors are reported as before.

## v1.4.2 — 2026-09-07

- **A user-mode update no longer skips the field-access check on a
  master-detail field that a relationship field populated.** Querying
  `Parent__c` together with a field reached through it, such as
  `Parent__r.Name`, marked the lookup field as relationship-populated, and the
  user-mode payload check treated it as a relationship container and left it
  out, so an update of a non-reparentable master-detail field that sfapex
  rejects succeeded. Whether a payload key is a relationship container is now
  decided from the schema, so the master-detail field is checked either way.

## v1.4.1 — 2026-09-04

- **A Get Records inside a subflow costs one query per batch, not one per
  record.** A converted flow ran each triggering record's subflow through to
  completion before the next record's had begun, so a Get Records inside the
  subflow ran a separate SOQL query for every record and exceeded the query
  limit. The interviews of a trigger batch now advance through a subflow in
  lockstep the way the calling flow's own elements do, so a querying element
  inside a subflow costs one query per element per batch. A subflow inside
  a Loop still runs in place, as the Flow runtime does not bulkify loop bodies,
  and interviews that Apex starts one at a time are never batched together, so
  each still consumes its own query.

## v1.4.0 — 2026-09-04

Changes in v1.4.0 that are not part of the v1.2.x patch line.

### New capabilities

- **PostgreSQL storage backend.** The `exec`, `test`, and `server` commands
  accept `--db postgres://…` (or `postgresql://…`) to run against a PostgreSQL
  database instead of the embedded SQLite store, and `--db postgresqltest://`
  starts a private, disposable PostgreSQL server for the run (a local
  PostgreSQL installation is required). The schema is created with identity
  columns and PL/pgSQL triggers, the formula and SOQL function surface
  (`DATEVALUE_TZ`, `ADDMONTHS`, format and distance functions, Id prefix
  lookups) is installed at bootstrap, and text comparison uses a collation
  matching sfapex.  On the server, each pooled VM opens its own connections and
  transaction so concurrent requests run in parallel instead of serializing on
  one storage handle, and `SELECT … FOR UPDATE` takes real row locks scoped to
  the queried object's table, bounded by a lock timeout that surfaces as
  a `QueryException` with `UNABLE_TO_LOCK_ROW`, matching sfapex.
- **Server landing page redesigned as an endpoint browser.** The authenticated
  landing page is now a self-contained dark/light single-page endpoint browser. A
  sidebar groups the development tools and API surface into categories with live
  filtered counts, a search box (focusable with `/`, clearable with Escape)
  filters endpoints by path or description, each path can be copied to the
  clipboard, and a theme toggle persists across reloads. Endpoint data is built
  server-side from the live routes, including dynamic Apex REST discovery. The
  status indicator polls a cheap, auth-free endpoint and flips from a green
  'Running' dot to a red 'Stopped' dot when the server stops responding, pausing
  while the tab is hidden. The default Salesforce API version the server exposes
  is raised from 60.0 to 67.0 across the `--api-version` default, the core
  fallback, and the SOAP and Bulk v2 fallbacks.
- **`.aerrc` config files for default flags.** Default flags can be set in
  `.aerrc` files so they need not be repeated on every invocation. Files are
  consulted in increasing precedence: `$XDG_CONFIG_HOME/aer/aerrc`, `~/.aerrc`,
  then `./.aerrc`. Flags are injected after the resolved subcommand and before
  the user's own arguments, so an explicit command-line flag wins; a flag not
  defined on the invoked command is dropped, so one file can hold defaults for
  several commands. Blank lines, comments, and lines not starting with a dash are
  ignored, environment variables are expanded, and `AER_NO_RC` skips all config
  files. A new global `--help-aerrc` flag explains how the config file works.
- **`--allow-email` delivers `Messaging.sendEmail` over real SMTP.** By default
  `Messaging.sendEmail` is mocked — addresses and bodies are validated the way
  sfapex does, but no message leaves the process. A new `--allow-email` flag
  on `exec` and `server` delivers real email over SMTP, configured by
  `AER_SMTP_HOST`, `AER_SMTP_PORT`, `AER_SMTP_USER`, and `AER_SMTP_PASSWORD`
  (defaulting to a local MTA on `localhost:25` with no authentication).
  Recipients come from the To/Cc/Bcc lists, record-Id and `targetObjectId`
  recipients resolve to their Email field, and the From is resolved from the
  org-wide email address or the running user. The outcome is logged to stderr
  either way, and Apex still observes a successful `SendEmailResult` when email
  is discarded because the flag is not set.
- **VS Code extension derives source paths, namespace, and replacements from
  `sfdx-project.json`.** A new `aer.useSfdxProject` setting (on by default)
  derives source paths from `packageDirectories`, the default namespace from
  `namespace`, and applies `replacements` by staging source into a temp
  directory before running, mirroring the aer sf plugin. Explicit
  `aer.sourcePaths` and `aer.defaultNamespace` settings still take precedence.
  This is wired through the language server, test runner, watch mode, and
  debugger; staging maps failure locations back to the real files and watch mode
  mirrors edits into the staging directory.
- **VS Code extension honors `unpackagedMetadata` and `apexTestAccess` from
  `sfdx-project.json`.** When `aer.useSfdxProject` is enabled, each package
  directory's `unpackagedMetadata.path` is loaded alongside the packaged source
  and staged with it when replacements apply, so tests compile and run against
  that metadata across the language server, test runner, watch mode, and
  debugger. `apexTestAccess.permissionSets` are passed to aer as
  `--assign-perms`, combined with the `aer.assignPermissionSets` setting.
- **VS Code Test Explorer shows Apex code coverage.** A new "Run Apex Tests
  with Coverage" profile in the VS Code extension runs the selected tests with
  `aer test --coverage` and reports covered and uncovered lines to VS Code, so
  they appear in the editor gutter and the Test Coverage view. Unit and
  integration selections merge, with a line counted as covered when either run
  executed it. The coverage JSON now lists each class's covered lines in a
  `coveredLines` field alongside the uncovered lines. The extension's minimum
  VS Code version rises to 1.88.0, where the test coverage API was finalized.
- **`SIGUSR1` prints live test-run status.** Sending `SIGUSR1` to a running
  `aer test` process (`kill -USR1 <pid>`) prints a one-line status summary to
  stderr without waiting for the periodic progress output. During setup it
  reports the current phase (schema and package loading, VM pool
  initialization) and elapsed time; once execution starts it reports test
  counts.
- **Server deployments accept every metadata type aer loads from source.** The
  deploy endpoints previously handled only Apex classes, single-file custom
  objects, and `CustomField`/`CustomObject` destructive changes. Deployment
  zips are now extracted and imported with the same metadata walker used at
  startup, so objects and fields in metadata and source formats, triggers,
  flows, flexipages, workflow rules, permission sets, profiles, custom metadata
  records, queues, labels, value sets, static resources, Visualforce pages,
  email templates, reports, and dashboards can be deployed at runtime. The
  pipeline compiles Apex against the merged schema, validates `package.xml`
  members the way the Salesforce Metadata API does (missing members fail per
  component; unmodeled types become warning components), migrates storage
  tables for the deployed objects, and commits only on success.
  Deployments queue in `Pending` status, apply serially, run as the
  authenticated deploying user, and roll back on failure; `checkOnly` validates
  without applying.
- **Revenue Cloud (Agentforce Revenue Management) support.** The full Agentforce
  Revenue Management SObject suite (general ledger and accounting-period
  objects, transactions and journals, billing, payments, usage management,
  contracts and their documents, the product catalog, and quote, order,
  rate-card, and fulfillment lines) is modeled behind the `RevenueCloud`
  feature. Enabling the feature also enables the B2B Commerce objects these
  records reference. sfapex's field derivation and status validation are
  reproduced: `GeneralLedgerAccount.Name` and `AccountingPeriod.Name` recompute
  when their source fields change on update, `Order.Status` is restricted to
  `Draft` and `Activated` with `Order.StatusCode` derived from it,
  `FulfillmentOrder.StatusCategory` derives from `Status`, and an
  `AccountingPeriod.EndDate` referenced by a `LegalEntyAccountingPeriod`
  becomes read-only.
- **Server dev-tool pages share the landing page design.** The preview
  (`/dev/lwc`, `/dev/uibundle`), monitoring (`/dev/events`,
  `/dev/jobs`), and inspect (`/dev/explorer`, `/dev/mocks`) pages now use the
  same dark-default, light-override design as the redesigned landing page, with
  a persistent theme toggle whose choice follows the user across pages.
- **UI Bundle GA support.** The Data SDK shim resolves
  `@salesforce/platform-sdk` (the GA rename of `@salesforce/sdk-data`) and
  exposes the GA `graphql.query` and `graphql.mutate` API while staying callable
  in the older beta form. Bundles are served at the GA application URL
  `/app/c__<bundleName>` alongside the `/dev/uibundle` preview, authenticated
  by the session cookie. Source-tree walkers now skip `node_modules` and hidden
  directories.
- **Analytics REST API, and a much broader report engine behind it.** The
  Analytics REST subset now covers `analytics/reports`,
  `analytics/reports/<id>` with `factMap`-shaped results,
  `analytics/reports/<id>/describe`, `analytics/dashboards`, and
  `analytics/dashboards/<idOrDevName>`, which returns dashboard metadata plus
  per-component report results, memoizing runs so components sharing a source
  report execute it once. Dashboard components run in the dashboard's running
  user context: a `SpecifiedUser` dashboard resolves its stored running user
  (failing when that user does not exist) and `LoggedInUser`/`MyTeamUser`
  dashboards resolve the session user, so user-scoped report filters reflect
  the right user. The report engine gained row-level formulas
  (`customDetailFormulas`), joined (MultiBlock) reports, bucket-field criteria,
  criteria on joined-child columns with boolean filter logic decomposed across
  the join, Record Type filters compared by developer name, lookup filters
  compared by the related record's name, filter literals typed from the
  filtered field's schema type rather than guessed from the value, the full
  `UserDateInterval` timeframe vocabulary, activity reports over the Task/Event
  union including their polymorphic Who and What columns, the campaign-member
  and "Activities with <Object>" report families, custom report types with a
  custom child or an Activities join, multi-hop relationship-terminating
  columns, and the legacy report column token vocabulary (`CUST_`, `FK_`,
  `ADDRESS1_`, `OWNER_ROLE`, and the rest). Fields the running user cannot read
  are dropped from a report instead of failing the query, matching Salesforce,
  and `contains`/`does not contain` filters match per comma-separated entry
  with blank values handled the way Salesforce handles them.
- **Per-test Apex code coverage.** Salesforce records which test method covered
  which lines of each class; aer now reports the same. `aer test --json
  --coverage-per-test` emits a `perClassCoverage` field listing the covered and
  uncovered lines of every class a test touched, and the server serves
  `ApexCodeCoverage`, `ApexCodeCoverageAggregate`, and `ApexOrgWideCoverage`,
  populated for asynchronous runs and for synchronous `runTests` unless the
  request sets `skipCodeCoverage`.
- **`--locale` sets the org's default locale.** The `exec`, `test`, and `server`
  commands accept `--locale`, mirroring `--timezone`. It seeds the default
  user's `LocaleSidKey` and becomes the fallback everywhere `en_US` was
  hardcoded: `UserInfo.getLocale()`, `Integer.format()`, `runAs` users, the
  `Organization.DefaultLocaleSidKey` record, and flow interviews.
- **`--currency` sets the org's default currency.** The `exec`, `test`, and
  `server` commands accept `--currency`, validated against the ISO 4217 codes.
  `UserInfo.getDefaultCurrency()` resolves the running user's
  `CurrencyIsoCode`, then the corporate `CurrencyType`, then the user's
  `DefaultCurrencyIsoCode`, then this value. With `MultiCurrency` enabled the
  configured currency becomes the corporate `CurrencyType` at a conversion rate
  of 1.0, and the seeded `DatedConversionRate` rows match.
- **`--assign-psg` assigns permission set groups to the default user.** `aer
  test` and `aer server` accept a repeatable `--assign-psg`, the permission set
  group counterpart of `--assign-perms`. Each value is a `DeveloperName` or
  `NamespacePrefix__DeveloperName`.
- **`--bootstrap-db` merges rather than replaces.** Copying bootstrap data no
  longer deletes the target's rows first. A bootstrap row whose Id already
  exists is ignored, rows the target holds beyond the bootstrap data are left
  alone, and re-running the copy is a no-op. The old wipe deleted the seeded
  `admin@aer.local` and Automated Process users on every restart with `--db
  --bootstrap-db`, which then failed startup with
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`. A table with no `Id` column
  shared with the target is skipped with a warning, since re-running the copy
  would duplicate its rows.
- **A `.pkg` file given as a source path loads as an unmanaged package.**
  Passing one directly (`aer test force-app fflib.pkg`), or leaving one inside
  a source directory, no longer requires `--package`/`--package-dir`. Its
  contents load exactly like source code, modeling an unmanaged package whose
  components belong to the org: they take the path's `@ns` suffix or the
  default namespace rather than the package file's own name, and test classes
  inside the package are discovered and run like source tests. This works the
  same way for `aer test`, `aer exec`, and `aer server`.
- **The server supports more Tooling API endpoints.**
  Tooling queries return `ApexClass`, `ApexSettings`, and
  `MetadataComponentDependency`, whose rows come from the dependency graph with
  class members rolled up to their classes and entity types mapped to
  Salesforce metadata component types. `MetadataContainer`, `ApexClassMember`,
  and `ContainerAsyncRequest` implement the container save path: a deploy
  applies every member body atomically, reports parse failures as component
  messages, restores the previous code when the request fails or is check-only,
  and swaps the deployed class into the running program so the new body is what
  executes. `runTestsSynchronous` runs a test class inline, recording coverage
  for the follow-up `ApexCodeCoverage` queries.
- **Test suites run from `.testSuite-meta.xml` metadata.** Test suite metadata
  in `testSuites/*.testSuite-meta.xml` loads into queryable `ApexTestSuite` and
  `TestSuiteMembership` records, and tests can be selected by suite: `aer test
  --suite <name>` runs the classes a suite names, and the server's
  `runTestsAsynchronous` accepts `suiteNames` and `suiteids` in both the
  comma-separated and array forms, so `sf apex run test --suite-names` works
  against a running server.
- **`--seed-session-token` registers a pre-shared session token.** `aer server`
  accepts `--seed-session-token` (or `AER_SEED_SESSION_TOKEN`) to register a
  token as an authenticated session for the default admin user at startup, so a
  client that already holds it can log in without an interactive flow, e.g.  `sf org
  login access-token`.  The token must be in session-id form
  (`00D000000000000!` followed by characters matching `[A-Za-z0-9_.]`).
- **REST and Bulk writes run the full DML pipeline.** A record written through
  the REST or Bulk endpoints now fires the same triggers, flows, workflow rules,
  and validation rules an Apex insert would, and each row reports its own
  errors. Retired automation stays retired: an inactive trigger neither runs nor
  appears as an `ApexTrigger` record, and only a flow's active version runs;
  `Draft`, `Obsolete`, and `InvalidDraft` versions load as metadata and are
  never executed.
- **Record-triggered flows convert Transform elements.** A Map builds one output
  per source member, binding `Source[$EachItem]` to the member being mapped,
  both in direct references and inside formulas; `Count` and `Sum` reduce a
  collection named through an `aggregationValues` input parameter to a scalar,
  and reducing an empty collection gives zero.
- **`aer test --skip-mixed-dml-validation` turns off the `MIXED_DML_OPERATION`
  check.** sfapex skips that check for tests run as part of a deployment or
  validation, and the new flag, listed under the `test` command's execution
  options, reproduces the same leniency for a local run.
- **A package's own metadata enables the org features it needs.** Building,
  validating, or loading a package whose metadata references a feature-gated
  field or object failed with errors such as "field CurrencyIsoCode does not
  exist" for a validation rule or formula, or "references unknown sObject" for
  a lookup to `ConsumptionSchedule`, unless the matching `--feature` flag was
  passed. `aer package create` and every `.pkg` load path (`test`, `exec`,
  `server`) now infer the features a package implies, e.g. MultiCurrency from a
  `CurrencyIsoCode` reference, PersonAccounts from a lookup filter naming a
  person-contact field, and the feature owning any feature-gated object a
  reference resolves through, and enable them before the package's references
  are resolved.
- **`aer package edit` changes a package in place.** `aer package edit trigger`
  adds or replaces a trigger in a package, reading the source from stdin or an
  editor and storing it the way `package create` does, and `aer package edit
  field --display-format` records an auto-number display format.

### Fixes and performance

- **The async job worker only wakes when async work was enqueued.** Every
  `executeAnonymous` request signaled the async job worker, which ran three
  full `AsyncApexJob` table scans per wake even for workloads that never
  enqueue async work, keeping database connections busy under high
  throughput. The worker is now signaled only when the execution actually
  persisted a deferred async job, and each wake performs a single scan with
  the queued-status filtering done in SQL.
- **Concurrent server requests no longer share a storage transaction.** Pooled VMs
  share one storage instance on the SQLite backends, and the storage executor
  attached every operation to whichever transaction happened to be open on it.
  Code that issued an operation without owning a transaction used a concurrent
  request's transaction, so its work was committed or rolled back with that
  request and failed once the owner finished first. Under concurrent Apex REST
  and `executeAnonymous` load this produced 500s, lost writes, and
  "transaction has already been committed or rolled back" errors. There are now
  two explicit transaction boundaries: Apex execution owns its transaction per
  VM with savepoint nesting, and direct-storage units of work (REST row
  handlers, LDS record operations, bulk and Bulk v2 processors, the async job
  worker, SOAP undelete, login auditing, storage sync) run inside a single
  `RunInTransaction` helper that commits on success and rolls back on error.
- **Apex REST requests no longer leak pooled VMs.** The Apex REST handler
  checked a VM out of the pool for every request but never returned it, so each
  leaked VM permanently consumed a pool slot. Once the pool reached its maximum
  the server deadlocked and Apex REST requests, deployments, and OAuth
  token requests blocked forever; the SOAP undelete and `runTests` handlers
  leaked the same way. Those handlers now release their VM when the request
  finishes. The handler also resolved the session user while holding a VM,
  which required a second pool VM for the query; at the pool maximum, every VM
  was held by a request waiting for its second VM. The user is now resolved
  before checkout.
- **Code deploys no longer panic against in-flight execution.** Pooled VMs
  share the base VM's code registry by pointer, so a metadata deploy that
  reloaded the registry in place changed the class ASTs every pooled VM was
  executing, and a request VM running during the swap panicked when it
  evaluated a newly deployed class absent from its resolved binding. The
  storage phase of a deploy already quiesced request work, but the code-swap
  phase did not; it now holds the request-VM gate across applying and reverting
  Apex artifacts and destructive changes, so new requests queue and load the
  new program on their next acquisition. A reloaded VM's program version is
  also recorded in the same critical section as the assets it loaded, so
  a deploy landing mid-load cannot leave a VM marked current while holding the
  older program.
- **Code-only deploys no longer force a full schema reload.** Every deployment
  that introduced changes rebuilt the base VM and bumped the schema version,
  forcing every pooled VM into an expensive schema reload on its next
  acquisition. Deploying an Apex class was misclassified as a schema change and
  repeated deploys stalled every subsequent request behind a schema reload. The
  base-VM rebuild and version bump are now gated on an actual schema change.
- **Warm runs restore a cached workspace image.** The parsed, canonicalized,
  and type-checked program is snapshotted into a workspace image keyed by
  source identity, so a rerun over unchanged sources skips parsing,
  canonicalization, semantic analysis, flow and external-service class
  generation, AST line info, and type-check validation. The symbol graph and
  binding result are stored alongside it, so a warm run also skips symbol
  resolution.
- **Package merges no longer re-migrate the whole database.** Merging each
  package schema into a VM ran a full storage migration over the entire merged
  schema, re-inspecting every table's columns and re-applying every generated
  index and trigger. Migration is now scoped to the tables a merge actually
  touches.
- **Persistent databases restart without re-migrating and reseeding.** A server
  started against a `--db` database re-migrated every table and reseeded all
  metadata on every restart, even when nothing had changed. A startup
  fingerprint over the schema, package schemas, and startup options is now
  recorded after a full startup; a later start whose fingerprint matches
  attaches storage without migration, skips metadata seeding, and reconstructs
  its in-memory state from the existing rows. Any input change produces a
  different fingerprint and falls back to the full path.
- **A persistent database survives an aer upgrade.** The synthetic
  `admin@aer.local` user is recreated at startup and its id advances whenever
  metadata is loaded, so after an upgrade or a schema-cache version change the
  id aer computed no longer matched the one the database held, and startup
  aborted while loading standard metadata so upgrading aer required rebuilding
  the database. A persisted default user or profile id that resolves to no
  record is now dropped and re-resolved against the actual database.
  Separately, a `Profile` copied in by `--bootstrap-db` whose `CreatedById`
  references a user that was not copied no longer aborts startup with a foreign
  key error.
- **Fields named after reserved SQL keywords are stored and queried
  consistently.** A field such as `IdpEventLog.Timestamp` is stored in an
  underscore-prefixed column, but the storage layer and the SOQL-to-SQL
  generator kept two disagreeing lists of reserved words, so the column was
  written as `_Timestamp` and queried as `Timestamp`. Both now share one
  reserved set and one column-to-field mapping.
- **Server REST writes require an authenticated session and apply the profile's
  default record type.** REST sObject create, update, and delete now resolve
  the request's session token to a real user and run in that user's context,
  rejecting the request with 401 when no valid user can be resolved; they
  previously ran with no user context, so records were created with no default
  record type and profile-driven access checks resolved against nobody. Create
  assigns the profile's default record type when one is not supplied, matching
  Salesforce. The LWC and UI bundle preview routes reject stale and expired
  sessions consistently rather than serving a page whose data operations would
  then fail. Session tokens issued against a persistent `--db` database are
  themselves persisted, so a login survives a server restart.
- **Custom rich text fields describe as rich text.** The source importer mapped
  custom `Html` fields to plain `String` fields; they are now imported as
  `textarea` with `htmlFormatted` set, which also drives
  `extraTypeInfo = richtextarea`, matching how Salesforce describes them.
- **`Owner.Type` no longer reports null for user-owned records.** The SQL
  generator's multi-target lookup branch shadowed the `Owner.Type`
  User/Queue discriminator, joining `Group`'s own `Type` column and yielding
  null wherever the owner was a user. `Owner.Type` now resolves through the id
  prefix.
- **Two LWC compiler fixes.** A class field whose initializer contained a
  template literal with a `${...}` interpolation had its removal range run past
  the end of the enclosing class, deleting later methods and producing invalid
  JavaScript. A base class exported by name rather than as the default export
  was treated as a utility module, so its `@track`/`@api`/`@wire` decorators
  were never stripped and every component extending it broke. The
  `getObjectInfo` wire adapter now also returns `recordTypeInfos` and the
  default record type id, so component code iterating them no longer throws.
- **The LWC preview no longer loads its stylesheet from the network.** Every
  preview fetched the Salesforce Lightning Design System stylesheet from
  unpkg.com, a live network dependency; the same version is now vendored and
  served by the dev server.
- **Repeated class deploys keep dependent classes working.** A class deploy or
  watch reload re-resolves only the changed classes and their dependents, but
  the re-resolved classes recorded no dependency edges of their own, so after
  the first deploy aer no longer knew what depended on the changed class. A
  second deploy then left the dependents bound to deleted symbols, and a
  chained access through a static property whose name shadows an inner
  interface threw a `NullPointerException` at runtime.
- **An Apex class keeps one Id across the Tooling API, the Data API, and Apex.**
  A program load now updates the existing `ApexClass` rows instead of deleting
  and reinserting them, and the server takes each class's id from its row rather
  than inserting a second row to obtain one. Id assignment is also serialized,
  since concurrent callers each assigned a different id to one class and
  registered it under every one of them, repeating the class in later query
  results.
- **A Tooling query returns the fields it selected and nothing else.** Selecting
  `Id` from `ApexClass` answered with every class body, including the subfields
  of a relationship. A record's `attributes.url` carries its id even when the
  query does not select `Id`, and a row with no id of its own, such as an
  aggregate, carries no url.
- **Session tokens are accepted in the classic `OAuth <sessionId>` scheme.** The
  CometD client behind `sf apex get test` sends that scheme on every streaming
  request and was rejected with `invalid_session` even though its REST calls
  authenticated; `Bearer` is still accepted. Request paths with repeated slashes
  are also collapsed before dispatch instead of answering with a 307 redirect,
  which clients joining an instance URL that ends in a slash to an absolute path
  could not follow. Encoded slashes (`%2F`) are preserved.
- **The seeded Organization is named "aer Organization".** It was "Test
  Organization", which `UserInfo.getOrganizationName`, `$Organization.Name`, a
  query against the `Organization` singleton, and
  `ConnectApi.Organization.getSettings` all reported. The server also sets a
  `Server` response header of `aer/<version>` on every response, including 404s
  and unauthenticated routes.
- **A record-triggered flow saves once per element, not once per record.** The
  Flow runtime advances every interview of a trigger batch element by element,
  so a record DML element saves the records built by all of them in one DML. aer
  ran each interview to completion instead, so a Create Records element inserted
  once per triggering record, firing the created object's triggers again for
  each one. Any flow that saves records now runs as a generated handler class
  whose interviews suspend at a DML element and resume after the save, so one
  DML covers the batch, with save batches deduplicated by Id. An update of the
  triggering record still folds into the save already in progress as one
  batched follow-up update per trigger batch.
- **A flow formula converts the functions and references it names, or the
  conversion fails.** `REGEX(text, pattern)` converts to `Pattern.matches`,
  matching the text end to end, with an unset text matched as the empty string
  and an unset pattern never matching. A function aer does not model no longer
  falls through to a bare identifier or emits the formula's own source text as
  an Apex literal.  A formula's expression is also converted to the data type
  the formula declares, so a formula declared `Date` whose expression adds
  a day to a datetime field no longer feeds a `Datetime` to every `Date`
  target.
- **A `{!$Name}` merge field naming no global variable renders as literal
  text.** Such a reference resolves only against Flow's global variables, so a
  text template holding `{!$link_formula}` renders those characters while
  `{!link_formula}` renders the formula's value. aer emitted the reference as an
  invalid identifier, and the generated class failed to compile with
  "Variable does not exist: $Name". A text template's value is also built as a
  real expression rather than a literal holding generated Apex source, which had
  assigned the source text to the field the template fed.
- **A flow value assigned to a text field is rendered in the running user's
  locale.** A Boolean renders as `true` or `false`, a Number and a Datetime
  through their locale-aware `format()`, and a Date in the locale's long date
  form, for every locale and language a user can be assigned. A formula that
  offsets a Date by a Number converts to `addDays` over the whole part, which
  is what Flow does with the fraction, and assignments to formula and roll-up
  fields are dropped, since Flow's runtime ignores them while Apex refuses to
  compile one. A flow loaded into a namespace now resolves field types
  namespace-first, which had left a namespaced flow with no field types and
  therefore no conversions at all.
- **A flow variable's default is applied when the interview starts.** A declared
  default became a field initializer on the generated handler class, so a
  default reading the triggering record ran before the handler was given one and
  the flow failed with a null dereference. Defaults are now assigned at the top
  of the interview, so each interview of a trigger batch computes its own from
  its own record.
- **A flow polymorphic qualifier converts and types the field behind it.** A
  formula reference like `Owner:User.Alias` used to reach the generated Apex
  verbatim, which is not Apex syntax; it now becomes the same guarded read an
  element reference builds, reading the field only when the related record is of
  that type and giving null otherwise. The qualifier also names the branch's
  type, so `Owner:User.CreatedDate` is a `Datetime` and converts on assignment
  to a `Date` target, while an Id reads as an Id.
- **A flow implies the optional features of the objects it names.** Flows are
  converted before the run applies optional features, so a text formula function
  over an Id-typed lookup on a feature-gated object generated Apex calling a
  `String` method on an `Id`. The objects a flow names in its metadata now imply
  their feature the way a static Apex reference does, in `aer test`, `aer exec`,
  and `aer server` alike, and a warm run's cached flows carry the objects they
  name.
- **A polymorphic relationship in SOQL selects only `Name` entity fields.** A
  field selected through `What`, `Who`, or `Owner` used to resolve against the
  relationship's first `referenceTo`, so `What.Amount` returned null for every
  task instead of being rejected with "No such column 'Amount' on entity
  'Name'". Reading a branch's own fields still takes a `TYPEOF`, whose projected
  numeric fields no longer panic on their packed decimal representation.
- **`Pattern.matches` and `Matcher.matches` anchor the pattern.** Both found the
  leftmost match and then checked whether it covered the whole input, so an
  alternation whose shorter alternative matched first reported no match: the
  regex `[a-zA-Z0-9]{15}|[a-zA-Z0-9]{18}` matched only the first fifteen
  characters of an eighteen-character Id. The pattern is now anchored the way
  Java anchors it for `matches()`, leaving capture group numbering unchanged,
  and `Matcher.matches()` matches the current region rather than the whole
  input.
- **A `static final String` initialized with a literal is a compile-time
  constant.** sfapex inlines it into its use sites, so a static initializer
  declared above such a field still reads its value and the field's own
  declaration is not an executable location for coverage. aer evaluated static
  fields in strict declaration order, so a class whose constructor read a
  constant declared below it saw null.
- **Apex comparison and equality operators share one precedence level, evaluated
  left to right.** aer's parser bound the relational operators tighter, as Java
  does, so `(a < 0) != (b < 0)` re-parsed as `((a < 0) != b) < 0`. A bare
  `instanceof` operand of a comparison is now rejected, since `instanceof` is
  non-associative with those operators, and an ordering comparison of Booleans
  is rejected with the message sfapex uses for it.
- **Approval process and workflow criteria match on a record's record type.** A
  criteria item on the `RecordType` pseudo-field named no field of the object,
  so it read as null and every process gated on a record type was skipped,
  failing submission with `NO_APPLICABLE_PROCESS`. The comparison now
  substitutes the record's record type `Name`.
- **A nested formula field is inlined at every reference, not just the first.**
  The SQL generator marked a referenced formula field visited for the rest of
  the enclosing expression, so every reference after the first was treated as a
  circular reference and emitted as a bare column. A formula field has no stored
  value, so those references evaluated to null: a formula like
  `IF(NOT(ISBLANK(a)), b, IF(c, b * 1.15, b))` over a formula field `b` produced
  null for rows taking either `ELSE` branch, `SUM()` over them returned null,
  and a `WHERE` filter on the formula matched nothing.
- **An `Iterator<T>` parameter accepts `List<T>.iterator()`.** Return type
  inference had an iterator case for `Set<T>` but none for `List<T>`, so the
  argument reached overload resolution typed as a bare `Iterator`, which matches
  no `Iterator<T>` parameter: constructors raised `IllegalArgumentException` and
  a method overload silently selected a different candidate.
- **`Task.AccountId` and `Event.AccountId` derive from a contact `WhoId`.** An
  activity linked only to a contact came back with a null `AccountId`, so rollup
  code grouping activities by account silently counted nothing. When the
  `WhatId` does not own the derivation, the `WhoId` contact's account
  supplies it, and a Lead `WhoId` supplies nothing. Updating an activity no
  longer clears a correct `AccountId` at every `WhatId` dead end, and moving a
  contact to another account takes its activities with it.
- **State and country validation applies only where the repo has the picklists.**
  A `*StateCode` / `*CountryCode` component field exists only when State and
  Country/Territory Picklists are enabled; aer carried them on every address
  compound unconditionally, so describes reported fields the repo does not have
  and every insert was validated against picklists the repo had never enabled.
  With the picklists on, a compound `*Country` / `*State` text field holds the
  picklist entry's integration value and nothing else, so a label or an ISO code
  is rejected as an invalid country or state rather than resolving and then
  failing with a mismatched code. Turning the picklists on later restores the
  component fields verbatim.
- **A new record takes the org's default country in every address compound.**
  Address Settings' default country is stamped on each address compound of a new
  record whether or not the record carries an address, so a state supplied
  without a country resolves within that default instead of raising the
  country-required error, and a state belonging to another country is rejected
  as an invalid state. A person account takes the default in its person
  addresses; a business account leaves those blank.
- **The server's test bookkeeping no longer re-migrates the database.**
- **A database whose table name differs only in case is repaired on open.**
  SQLite compares identifiers case-insensitively, so a table stored under an
  object's older spelling satisfied `CREATE TABLE IF NOT EXISTS` for the
  canonical one; migration reported success, the startup fingerprint was
  written, and the next startup matched it, skipped migration, and failed
  validation with "missing table QueueSobject".  The migrator now renames such
  a table to its canonical spelling, preserving rows, indexes, and triggers,
  before generating DDL and before validating a database that skipped
  migration.
- **Legacy SQLite feed tables are replaced with views during migration.** A
  database created by an older aer version holds entity feeds, `ContentNote`,
  and picklist masters as real tables, where the current generator emits views
  over their backing tables. On SQLite the conversion silently did nothing, and
  the following write-through trigger failed with "cannot create INSTEAD OF
  trigger on table: AccountFeed". The legacy table is now dropped before the
  view is created, matching the PostgreSQL path.
- **A failed insert names the field and value the database rejected** instead of
  reporting the bind parameter's position. Bootstrap data also merges users on
  their username as well as their Id, so a bootstrap file captured from an org
  no longer leaves two users sharing a username once the target has assigned its
  own admin a different Id.
- **The web extension's wasm binary is 20% smaller**   The API server, the
  LWC/Aura preview bundler, package authoring, and the VS Code launcher were
  all reachable from the wasm build and retained; they are excluded now.
- **A null `Boolean` used as a condition throws `NullPointerException`.** The VM
  treated it as false; sfapex throws `System.NullPointerException` from `if`,
  `while`, `do`-`while`, and `for` conditions, the ternary condition, either
  evaluated operand of `&&` and `||`, and the right operand of `&=`, `|=`, and
  `^=`. Short-circuiting still skips the right operand. `Blob.valueOf(null)`
  likewise throws with "Argument cannot be null." instead of returning a Blob
  built from "<nil>". A checkbox field still reads `false` however the null
  arrived and one read through an empty parent relationship
  (`Contact.Account.Flag__c` where `AccountId` is blank) is `false` rather than
  null; only the untyped `get()` reports the stored null.
- **Comparing a `List<SObject>` with an `SObject` assigns the list first.** The
  same rule as `Account a = [SELECT ...]`: a one-row list equals the record it
  holds, an empty list raises "List has no rows for assignment to SObject", and
  a longer one raises "List has more than 1 row for assignment to SObject".
  Only the comparison's own operands unwrap; elements compared inside a
  collection do not, and all four assertion methods report the unwrapped record
  in their failure messages.
- **`System.Assert.areEqual` raises `TypeException` for runtime types sfapex
  refuses to compare** rather than reporting a failed assertion. Two enum
  constants are equal when their names match, whatever types they belong to, and
  the enum check runs only on the branch where an assertion is about to fail,
  which is why `areNotEqual` accepts constants `areEqual` rejects. `areEqual`
  converts a `String` compared with an `Id` and raises `StringException` for an
  unparseable one, while `areNotEqual`, the legacy `assertEquals`, and `==`
  leave both arguments alone. Casting an enum value to `Object` is allowed.
- **Member reads off a record are validated against the schema.** Fields, parent
  relationships, and child relationships are checked for standard and custom
  objects alike, a variable of the base `SObject` type exposes only `Id`, and
  reading `SObjectType` or `Fields` off a record is rejected. Type references, a
  `Schema`-qualified declared type, polymorphic traversals, and the
  `UserRecordAccess` relationship every record exposes keep resolving. External
  objects now carry the `ExternalId` and `DisplayUrl` fields sfapex adds
  implicitly.
- **A name-pointing relationship resolves only to a record whose `Name` row the
  transaction can see.** A polymorphic `Owner` pointing at a pre-existing user
  is null in a test while a queue the test created resolves, and reading a field
  off the unresolved relationship reports null rather than dereferencing null.
- **DML writing a reference to a record in the recycle bin fails with
  `ENTITY_IS_DELETED`.** Delete sets `IsDeleted` rather than removing the row,
  so an insert or update whose lookup pointed at a deleted parent succeeded.
  The row now fails with "entity is deleted".
- **Deleting a parent clears every `SetNull` lookup on a child at once.** When
  one child row referenced the deleted parent through more than one `SetNull`
  lookup, none of them were cleared: the clearing pass wrote a full-row update
  per relationship, each tripped the deleted-reference check on the sibling
  lookup still pointing at a record deleted in the same operation, and the
  errors were silently swallowed. Clearing now collects every field to clear per
  child record and writes one sparse update, and errors propagate.
- **An update's validation rules see the merged record.** A validation rule sees
  the record as it will be saved, but internal callers update sparsely, and
  evaluating such a payload by itself read every untouched field as null,
  firing rules incorrectly. Only the copy handed to validation is merged; the
  record that reaches storage stays sparse, so the write still touches just the
  fields the caller set.
- **User-mode DML no longer check FLS for custom-setting fields.**
  Writing a populated custom setting under `USER_MODE` failed with the
  inaccessible-fields `DmlException` even for an admin. No `FieldPermissions`
  row can exist for a custom-setting field, and sfapex doesn't check FLS once
  the running user has custom-setting access, matching the read-side exemption
  the SOQL permission check already applied.
- **Async jobs and platform event subscribers run with their own mixed-DML
  state.** Each executes in its own transaction, so the enqueuing or publishing
  transaction's state does not apply to it and its DML does not poison the
  caller. A future job executed at `Test.stopTest` inherited the state and
  failed with `MIXED_DML_OPERATION`, and a subscriber delivered through
  `Test.getEventBus().deliver()` failed silently after the test body had written
  a restricted `User` field.
- **A missing approval approver is named.** An approval step assigns a specific
  user by username, and a username with no `User` means the org data is
  incomplete. The submission now fails with "Approval step X references Y, which
  doesn't exist as a user.", the message Salesforce raises when the process is
  deployed, instead of the misleading `REQUIRED_FIELD_MISSING
  [nextApproverIds]`, and the failure is raised even when another approver in
  the step resolves. The `Approval` builtins also spelled their Id collections
  `List<ID>`, so comparing one with a list built in Apex raised "Comparison
  arguments must be compatible types: List<Id>, List<ID>"; they use the
  canonical `Id` spelling now.
- **A `Document` insert may omit `DeveloperName`.** sfapex generates a
  unique developer name for the record, so aer's required-field validation was
  rejecting inserts that succeed on sfapex.
- **A standard profile file in source merges into the builtin profile record.**
  A source tree shipping `Standard.profile-meta.xml` created a second `Profile`
  record under the file name, and at load the builtin record was skipped in
  favor of the source one.  Standard User lost its builtin `ObjectPermissions`
  rows, so reassigning an Opportunity to a Standard User owner failed with
  `TRANSFER_REQUIRES_READ`. The file name is now canonicalized to the profile's
  display name so the record merges in place and keeps its object permissions;
  the same mapping serves the custom-permission profile lookup, and `ReadOnly`
  maps to Read Only.
- **`Schema.describeTabs()` reports each tab's own icon.** Every tab got one
  hardcoded standard icon URL, so the `substringBetween('custom/', '.svg')`
  idiom parsed a null out of a custom object's tab and threw a
  `NullPointerException`. A tab's icon now comes from the object's `CustomTab`
  motif and objects with no custom tab motif keep the generic standard icon.
- **Person account fields retrieved as type-less stubs resolve to their real
  types.** A source directory retrieved from an org with Person Accounts carries
  the standard person fields as stubs holding only attributes such as history
  tracking, with no type element, so a field like `PersonEmail` stayed
  type-unknown and skipped email-format validation. Stubs are now filled from
  the builtin definitions, preserving the stub's history tracking flag. Type
  checking also auto-enables Person Accounts from any Person-prefixed field
  reference, not just `PersonContactId`, `IsPersonAccount`, and the `__pc`
  suffix, so a class that assigns `PersonEmail` on an `Account` variable
  type-checks without loading a wider workspace.
- **`JSON.deserializeUntyped` types integral numbers within `Integer` range as
  `Integer`.** Every integral JSON number came back as `Long`, so casting one
  out of the resulting `Map` reported "Invalid conversion from runtime type Long
  to String" where Salesforce reports `Integer`. Values outside
  `Integer.MIN_VALUE`..`Integer.MAX_VALUE` are still `Long`.
- **Empty JSON input reports sfapex's no-content message.**
  `JSON.deserialize`, `JSON.deserializeStrict`, and `JSON.deserializeUntyped`
  raised "Malformed JSON: EOF" for an empty or whitespace-only string. The
  methods now throw "No content to map to Object due to end of input".
- **`List.sort()` works on custom metadata records.** Sorting a list built by
  `getAll()` or `getInstance()` threw "ListException: One or more of the items
  in this list is not Comparable." because those records are object instances
  rather than SObject instances in the VM. They are now exempt from the
  `Comparable` requirement and compared with the default SObject ordering, where
  standard fields such as `DeveloperName` and `Label` break ties between records
  whose custom fields are equal.
- **Bind variables work in SOQL `INCLUDES` and `EXCLUDES` value lists.** The
  parser had no case for the parenthesized value list, so `Field__c INCLUDES
  (:var)` was stored as one raw text literal, never evaluated, and the
  multiselect field was compared against the literal text ":var", matching
  nothing. Each element is now built as a real expression, and multi-value lists
  desugar into `OR` (`INCLUDES`) / `AND` (`EXCLUDES`) of single-value
  comparisons.
- **`Test.setFixedSearchResults` honors the `RETURNING` clause's `ORDER BY`.**
  Only the `WHERE` filter was applied, so records came back in
  fixed-search-result order. The clause's fields and `ASC`/`DESC`/`NULLS`
  modifiers now order the results, specs carrying an `ORDER BY` but no `WHERE`
  are processed too, and the `WHERE` clause is parenthesized when spliced so a
  top-level `OR` cannot escape the Id filter.
- **`DataSource.QueryContext` and `DataSource.SearchContext` extend
  `DataSource.ReadContext`.** Reading `context.maxResults` in an external object
  handler failed with "undefined field: DataSource.QueryContext.maxResults"; the
  inherited `maxResults`, `metadata`, and `offset` fields now resolve at compile
  time and at runtime.
- **`<apex:attribute>` applies its `default=` and types the value.** A component
  reference that omitted the attribute left the controller property null, and a
  null `Boolean` property then threw from any condition reading it. Markup
  carries every attribute value as text, so the value is converted to the
  attribute's declared type whether it comes from `default=` or from the
  component reference; a `Boolean` follows `Boolean.valueOf`, where only "true"
  is true and any other text, empty included, is false rather than null.
- **`Date` and `Datetime` merge fields render the way Salesforce renders a
  `java.util.Date`.** In GMT, so 1980-02-03 renders as "Sun Feb 03 00:00:00 GMT
  1980" rather than in ISO form, matching the Java-flavored rendering `Decimal`
  already had.
- **Visualforce email template markup is compiled when the template is saved.**
  A component attribute expression naming a property nothing provides now fails
  the insert with `FIELD_INTEGRITY_EXCEPTION`, as it does in an org. Those
  expressions compile against the template's own controller rather than the
  component's, so only a merge-field root or a variable the markup introduces
  resolves.
- **A property's declaration line counts as covered.** An auto-accessor runs no
  statements of its own, so all four accessor entry points now record the line
  against the class declaring the property.
- **Workflow formulas resolve global variables.** A reference like `$Label.Name`
  in a field-update or criteria formula silently evaluated to blank, so formula
  field updates wrote null. Bare `$Label` references are qualified with the
  workflow's namespace only when that namespace defines the label.
- **A workflow field update whose formula produces a number saves.** An
  increment such as `Counter__c + 1` failed with "DmlException: invalid numeric
  value for field", because the raw evaluator result was placed on the record
  instead of an Apex `Decimal`.
- **A formula field referencing `$CustomMetadata` can be filtered on.** The
  value evaluated correctly when selected, but the formula compiled to `NULL`
  when inlined into a `WHERE` clause, so filtering on such a field matched no
  rows even though the queried value was true. Checkbox values inline as the
  dialect's boolean literal.
- **`DATEVALUE(DATETIMEVALUE(text))` works on the SQLite backend.** The
  conversion feeds SQLite's `DATETIME()` output — "YYYY-MM-DD HH:MM:SS" in GMT —
  into `DATEVALUE_TZ`, which only parsed RFC3339 strings and failed the formula
  with a parse error. The space-separated form is now parsed as UTC.
- **Converted Process Builder processes save records in lockstep.** An action
  group's Update Records queried and saved once per record, and each save
  cascaded its own round of the object's other automation. Processes now run on
  the same lockstep driver as flows with record DML, which saves each element's
  records for the whole batch in one statement; two action groups updating the
  same record stay safe, since separate elements save in separate rounds. An
  Update Records element naming a variable also no longer drops its
  `inputAssignments`.
- **A flow Get Records that binds a value from an earlier element bulkifies.** A
  handler Get Records only bulkified when its filter bound a direct `$Record`
  field; a bind reading a field off an earlier element fell back to a keyed
  cache, one query per distinct value. It now chains off the earlier element's
  combined query, whose rows already cover everything the batch can reach.
- **Apex actions and subflows inside a converted flow are bulkified.** An apex
  invocable action ran once per interview, so an invocable that publishes a
  platform event per call blew the publish-immediate DML limit on a 200-record
  batch; the element now suspends like a DML element, the driver makes one call
  carrying every interview's request, and each interview reads its own row of
  the returned outputs. A Get Records inside a subflow likewise executed and
  counted one SOQL query per record, blowing the 101-query limit; it now costs
  one query per element per batch. Elements inside a Loop, which the Flow
  runtime does not bulkify, still count every time.
- **An after-save flow whose Get Records binds a per-record value no longer
  queries once per record.** Routing every record-saving flow onto the lockstep
  path lost the query hoisting those flows used to get, so a 200-record insert
  blew the 101-query limit. Such lookups are now shared across the batch. A
  save can change what a shared lookup would return, so the lookups are
  re-run after each round of saves and an interview resuming afterwards sees
  the rows that round wrote. Flows off the lockstep path, such as those with a
  Loop element, keep their inline queries.
- **A flow variable's default is assigned where the triggering record is in
  scope.** A default reading the triggering record became a field initializer on
  the generated handler class and ran in the constructor, before the handler was
  given a record, so the flow failed with a null dereference. It is now assigned
  at the top of `execute`, and every interview of a trigger batch computes its
  own.
- **A Get Records element with manual output assignments reads as a Boolean.**
  Salesforce exposes such an element's name as true when a record was found and
  false when none was. The converter emitted a bare identifier, which failed
  symbol resolution with "identifier not found in binding" on the handler path
  and compiled as `SObject == Boolean` on the trigger-body path, so a found
  record still took the not-found branch. A lookup the interview never reached
  leaves the Boolean null, matching neither `EqualTo true` nor `EqualTo
  false`.
- **A loop with converging branches no longer recurses forever.** The
  handler-class generator emitted a connector from inside a loop body back to
  the loop element as a call to the loop's own method, restarting the for-each
  from the first item until the VM's recursion limit tripped. Such back-edges
  now return so the enclosing for-each advances to the next item; connectors
  that enter a loop from outside its body still start the loop, and nested loops
  resolve through their own body membership.
- **`CONTAINS` in a converted flow formula is null-guarded.** It converted to a
  bare `String.contains` call, which threw a `NullPointerException` when the
  field was null; the formula engine returns null there, and `NOT`, `AND`, `OR`,
  and `IF` treat a null argument as non-truthy, so the converted Apex now
  evaluates to false instead of faulting.
- **`Reports.ReportManager.describeReport` requires the Run Reports user
  permission**, throwing `reports.UnsupportedOperationException` like
  `runReport` does.
- **A saved report filter on a field the running user cannot read is dropped.**
  The run succeeds and the results widen to the unfiltered rows; only runtime
  filters supplied through `Reports.ReportMetadata` are access-checked, with
  `reports.InvalidFilterException`. Filter columns resolve the way the query
  builder resolves them: row-level formula and bucket columns are skipped,
  standard tokens such as `CUST_CREATED_DATE` and `RECORDTYPE` resolve to the
  fields they query, and relationship traversals are checked through the related
  object. Dropping a filter also clears the boolean filter whose indexes no
  longer line up.
- **The second run of an unchanged workspace is now faster.** A run with
  packages used to need three runs before it started up at full speed, because
  each run warmed only part of the cache and one part was rebuilt on every
  transition. One run now warms all of it, and every later unchanged run starts
  from it.
- **Runs with `--package` and `--package-dir` get the fast startup path too.**
  The workspace image, the snapshot that lets a warm run skip parsing and type
  checking, was unavailable to runs with packages, which always paid full
  startup. A changed package still invalidates the image. Runs with namespaced
  source, `--default-namespace`, coverage, watch, or `--skip-errors` remain
  excluded.
- **A flow's Update Records element saves through the DML pipeline.** It wrote
  straight to storage, so the target object's triggers, workflow rules, and
  record-triggered flows never ran on the records it saved. It now saves like
  an Apex update of the same records, and the records an element saves are
  collected across a flow-triggered batch and saved in a single DML, matching
  how the Flow runtime advances a trigger batch's interviews in lockstep.
- **A flow interview's Create Records element saves through the DML pipeline.**
  Like Update Records above, a Create Records element run by the interview
  engine inserted with a direct storage write, so triggers, workflow rules, and
  record-triggered flows never ran on the record and the insert consumed no DML
  limits. It now saves through the pipeline, counts one DML statement and one
  row (per iteration inside a Loop), and a row-level failure becomes the
  element's fault. Under a namespace, the element's object and field names now
  resolve against the executing namespace, so triggers and validation rules
  keyed by the qualified name match.
- **`$Flow.CurrentDate` and `$Flow.CurrentDateTime` carry typed values in
  interviews.** They resolved to pre-rendered text, so assigning one to a date
  field stored a literal string. They now carry `Date` and `Datetime` values,
  and conversion to text happens where a value is assigned to a text target: a
  `Date` renders in the locale's long form ("August 30, 2026"), a `Date/Time`
  as `Datetime.format()` does, numbers render grouped for the locale keeping
  their display scale, and an Id becomes fifteen characters when it becomes
  text (a lookup assignment still stores the full Id).
  `Flow.Interview.getVariableValue` returns a `Datetime` (midnight GMT) for a
  Date-typed flow variable, matching Salesforce.
- **Flow date and datetime literals compare as dates, not text.** A decision
  comparing a `Datetime` field against a `dateTimeValue` literal failed with
  "invalid operands for <", and a `dateValue` literal read as null, so a record
  filter using one matched nothing. Both now resolve to real `Date`/`Datetime`
  values in interviews and in generated Apex, and a Create Records element's
  input assignments no longer drop date, datetime, and number literals.
- **Flow interview null handling matches the Flow runtime.** A null passed into
  an interview from Apex through safe navigation (e.g.
  `Trigger.oldMap?.get(record.Id)` on insert) now reads as null, so an Is Null
  decision takes the null branch. A collection Get Records element that matches
  nothing stores null rather than an empty list, and a null passed for a
  collection input becomes an initialized empty collection, so Is Null on it is
  false.
- **A reference to an unexecuted flow element resolves to null in interviews.**
  Reading a field off an element that was defined in the flow but skipped on
  the taken path raised "unknown flow variable"; the Flow runtime resolves it
  to null. Genuinely unknown names still raise an error.
- **Post to Chatter and primitive-list Apex actions run in flow interviews.**
  A Post to Chatter action fell through to "Unsupported flow action type" and
  took its fault path; it now creates a `FeedItem` with the action's text on
  the subject record and exposes the new Id as `<element>.feedItemId`, working
  in a data-siloed test without `SeeAllData`. An Apex action whose
  `@InvocableMethod` takes a list of a primitive or SObject type now receives
  the flow's value as that list (or a one-element list) instead of a
  wrongly-built wrapper instance.
- **Get Records output assignments can target a record variable's fields.** A
  Get Records element storing field values into `Var_Rec.Field` threw a
  `NullPointerException` when the record variable had no value yet; the record
  is now created on the first field write, as the Flow runtime does, in both
  the matched branch and the `assignNullValuesIfNoRecordsFound` branch.
- **Flow formulas written as brace-wrapped expressions, and `BEGINS`, now
  convert.** A record-triggered flow whose formula could not be translated was
  dropped whole. Formulas like `{!TEXT($Record.Type__c) = 'Turn'}` or
  `({!$Record.Name = 'Alpha'}) || ({!$Record.Name = 'Beta'})`, merge-field
  braces around a whole expression, which Salesforce evaluates as parentheses,
  now convert, as does `BEGINS`, which maps to case-sensitive `startsWith` with
  a null operand yielding false.
- **Generated flow locals for custom objects are valid identifiers.** An
  Update, Create, or Get Records element names a local after its object, and a
  custom object's `__` is illegal inside an Apex identifier, so a flow touching
  `MyObject__c` failed to compile with "Invalid character in identifier". The
  underscore runs are now collapsed.
- **Workflow rules evaluate all criteria before running any field update.** A
  rule's criteria are checked against the record as saved, so a rule no longer
  fires on a value another rule's field update wrote in the same pass. The
  matching rules' field updates still run in sequence and do see each other's
  writes.
- **A workflow rule's record type criteria match.** Setup stores a record type
  condition as a criteria on `RecordTypeId` whose value is the record type's
  *Name*, and aer compared it against the 18-character Id, so rules keyed off a
  record type silently never fired. The comparison now matches the record type
  name.
- **Approval process entry criteria can read formula fields.** A criterion
  comparing a formula field always saw it as blank, so a process gated on one
  rejected every record and an explicit submission failed with
  `NO_APPLICABLE_PROCESS`. The formula fields the criteria read are now
  calculated on the target record before evaluation, and a failure to load the
  record or calculate a formula propagates instead of becoming a silent
  `NO_APPLICABLE_PROCESS`.
- **A formula referencing another formula field respects each formula's own
  blank treatment.** The referencing formula's "treat blank fields as zeroes"
  setting leaked into the referenced formula's operands (a blank-as-blank
  `Amount1__c - Amount2__c` computed `0 - 5` instead of null), while a
  blank-as-zero referencing formula never zeroed a blank referenced formula in
  SQL, so `SUM()` over such a formula returned null where reading the field
  directly returned 0. Both paths now agree: the outer setting applies to the
  referenced formula's result, not its operands.
- **Formula comparisons of decimal fields are numeric.** A stored decimal
  compared as text in generated SQL, so a comparison like `Amount__c > 0` was
  true for a stored zero and the formula took the wrong branch. A formula
  reading a field of a related object that another formula's query projection
  had only partially loaded read blank; the related record is now reloaded
  whenever it cannot answer the dependency path. `AND()` and `OR()` with a
  single argument no longer abort the translation (which surfaced as a null
  value in a `SELECT` and a `QueryException` in a `WHERE`).
- **A blank string in a SOQL `IN` list matches null.** SOQL treats `''` as
  null, so `Field IN ('A', '')` matches rows whose field is empty and
  `NOT IN` excludes them. The rule already applied to `= ''` and `!= ''` but
  not to `IN` lists, whether the empty string is a literal or arrives through a
  bind.
- **`!=` date comparisons match rows where the field is null.** SOQL treats
  null as a value that differs from everything, so `Date__c != TODAY` matches
  records with an empty field. The generic `!=` path already included them, but
  the four date-specific comparison paths (date ranges and Date/DateTime
  literals and binds) dropped them, returning no rows for unpopulated fields.
- **A queried relationship stays null after its lookup Id is reassigned.**
  sfapex never rebinds a queried parent relationship when code writes the
  relationship's lookup Id field: a relationship that joined null stays null
  for the row's lifetime, even after a successful update. aer hydrated the
  newly referenced parent and then threw "SObject row was retrieved via SOQL
  without querying the requested field" when code read through it.
- **`getSObject` throws for a queried-but-empty lookup.** After
  `SELECT Id, AccountId` on a contact with no account,
  `getSObject('Account')` returned null where sfapex throws
  `SObjectException`. The dynamic path now matches direct field access.
- **Inserting a record with a populated Id fails the way sfapex reports
  it.** The rejection was a bare internal error with status code
  `UNKNOWN_EXCEPTION` (and `INVALID_FIELD` from `Database.insert`). It is now a
  regular `DmlException` with status code `INVALID_FIELD_FOR_INSERT_UPDATE`,
  the message "cannot specify Id in an insert call" naming the failing row and
  the Id it carried (reported by `getDmlId`), and a matching `Database.Error`
  from the `Database.insert` paths.
- **A blank text value is normalized to null before insert.** The `insert`
  keyword and the REST and Bulk entry points now normalize `''` to null before
  the DML pipeline runs, as `Database.insert` and every update path already
  did, so a `before insert` trigger gated on the field being null fires when
  the caller assigned an empty string.
- **Duplicate `ContentDocumentLink` rows are rejected, and a merged loser's
  links hide with it.** A link is unique per (`ContentDocumentId`,
  `LinkedEntityId`); inserting a second one fails with `DUPLICATE_VALUE`
  naming both ids in 15-character form. A merge no longer moves the losing
  record's links onto the master: they stay bound to the loser, hidden like
  any deleted entity's links, and undeleting the loser restores them. Deleting
  a link directly hard-deletes it, and linking a deleted entity is refused with
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY` rather than
  `ENTITY_IS_DELETED`.
- **Async work enqueued by platform-event triggers during `Test.stopTest()`
  runs.** A job that a subscriber trigger enqueued while `stopTest()` delivered
  queued events was dropped, so a failure in it never surfaced. It now runs
  after the test method returns, and an uncaught exception in it fails the
  test. Jobs the test enqueues itself still run inside `stopTest()` and throw
  there, and a failing job no longer stops the remaining queued events from
  being delivered.
- **Template email sends validate before rendering, and an empty template body
  is allowed.** `Messaging.sendEmail` rejected a message whose body comes from
  an email template with "Email body is required"; sfapex accepts a
  template send even when the template has no body. A template message without
  a `targetObjectId` now fails with "REQUIRED_FIELD_MISSING, Missing
  targetObjectId with template" unless an explicit `plainTextBody` or
  `htmlBody` exempts it.
- **`EncodingUtil.base64Decode` decodes one continuous bit stream.** Input
  carrying padding in the middle failed with "illegal base64 data"; sfapex
  skips whitespace and `=` wherever they appear, emits whole bytes from the
  remaining six-bit values, and drops trailing bits that do not fill a byte, so
  `'QUJDRA==QUJDRA=='` decodes to nine bytes. Only the standard alphabet is
  recognized: the URL-safe `-` and `_` raise `System.StringException`
  ("Unrecognized base64 character: -"), and rejections are catchable Apex
  exceptions rather than internal errors.
- **A null String into the JSON parser raises `NullPointerException`.**
  `JSON.createParser`, `JSON.deserialize`, `JSON.deserializeUntyped`, and
  `JSON.deserializeStrict` returned a raw internal error for a null input that
  only `catch (Exception)` could catch; all four now throw
  `System.NullPointerException` with the message "null input to JSON parser".
- **`Decimal.valueOf(null)` reports "Argument cannot be null."** The null
  String overload threw `NullPointerException` with the generic "Attempt to
  de-reference a null object" instead of the message
  `Integer.valueOf(String)` and `Blob.valueOf` already produce.
- **Extending a built-in exception other than `System.Exception` is a compile
  error.** A class extending, e.g., `System.CalloutException` compiled in aer
  but fails to deploy to Salesforce; the type checker now reports "Non-virtual
  and non-abstract type cannot be extended". A user exception may still extend
  `System.Exception` or another user exception.
- **`StandardSetController.getListViewOptions` reports the SObject's list
  views.** It returned an empty list for every controller. It now returns one
  `SelectOption` per `ListView` record on the controller's SObject and an
  SObject with no list views reports the single built-in option
  `000000000000000AAA` labelled "All". `getFilterId` answers with the first
  option's value until a filter is set, and constructing a controller from an
  empty untyped `List<SObject>` is rejected with "Record set cannot be empty."
- **`try` and `catch` lines count as executable coverage locations.**
  Salesforce reports the `try` line and each `catch` line of a try statement as
  coverage locations. aer counted none of them, so a class with a try/catch
  reported fewer executable lines than the org.
- **Optional-feature fields replace type-less field stubs from source.** An
  sfdx source tree may keep a bare `<fullName>` stub file for a standard field
  retrieved for history tracking or field permissions. When the field only
  exists under an optional feature, the stub used to survive as the field's
  definition: `Contact.Division` described as a createable text field instead
  of the read-only "Division ID" picklist (so filling every createable field
  failed with `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST`), and the
  Territory2 lookup fields had no type or relationship. The Division and
  Enterprise Territory Management features now install their definitions over
  such stubs.
- **Metadata records import in a stable order.** Records imported from a
  source tree were appended in directory-iteration order, which varies run to
  run, and a record's position decides its row Id. Records are now ordered by
  source path, so the Ids depend on the source tree alone.
- **Rows a test class did not write are hidden from tests without
  `SeeAllData`.** Apex test data isolation is a filter over query results, and
  aer applied none of it: committed org rows from a bootstrap database visible
  to every test, so a test could match a pre-existing record and fail its own
  insert with `DUPLICATES_DETECTED`. In a test without `SeeAllData`, a row the
  test class has not inserted or updated is now hidden from SOQL by Id and by
  field, from `countQuery`, aggregates, query locators, SOSL, semi-joins on
  either side, child relationship subqueries, and duplicate-rule matching, and
  a visible row's parent traversal into a hidden row selects as null. Setup and
  metadata objects (`User`, `Profile`, `RecordType`, `Group`, `Folder`,
  `EmailTemplate`, `ListView`, `Period`, `BusinessHours`, `Division`, and
  others) stay visible.
- **`Limits.getHeapSize()` counts query results and batch scopes.** It moved
  only for string concatenation, `List.add`, and `Map.put`, so every query
  measured a heap delta of zero, and a batch `execute()` started at zero heap,
  so a batch that flushes partial output when the heap fills never flushed.
  Query results are now counted.
- **Dropping a query result from a collection or field releases its heap.**
  Release was hooked only on overwriting a local, overwriting a static, and
  `List.clear`, so every other way of dropping the last reference left the heap
  charged for the rest of the transaction. `List.remove`, overwriting a `List`
  element, `Map.remove`, overwriting a `Map` value, and nulling an instance
  field now release as well.
- **Saving half a geolocation is rejected.** Setting a latitude without its
  longitude (or the reverse) now raises `FIELD_INTEGRITY_EXCEPTION` naming the
  missing half, on address compounds and custom Location field components
  alike. The update path validates the merged pre-save record, so supplying one
  half against a stored other passes while clearing one half fails.
- **Apex identifier shape is validated at every declaration site.** The rule
  rejecting a leading or trailing underscore and a double underscore covered
  class names, method names, parameters, and locals, but not for-each loop
  variables, catch variables, fields, properties, or enum constants, so aer
  accepted code that fails to deploy.
- **Scheduled jobs run at `Test.stopTest()` regardless of their cron
  expression.** A job was run only when its cron expression matched the current
  date. sfapex runs every job scheduled with `System.schedule`, whatever
  the expression says and whether it was scheduled before or after
  `Test.startTest()`; only `System.abortJob` prevents the run.  A job that
  throws propagates its exception out of `Test.stopTest()`, rolls back only its
  own DML, stops the scheduled jobs after it, still lets queued queueables run,
  and fails the test even when the method catches the exception; its
  `AsyncApexJob` stays `Queued` and its `CronTrigger` `WAITING`.
- **`Database.executeBatch` deep-copies the batchable's state.** The
  serialization clone copied field values shallowly, so objects nested in batch
  fields were shared with the caller's instance and a results buffer mutated
  during `execute()` leaked its rows back into the caller's reference. Values
  are now deep-copied with aliasing and cycles preserved, so `Database.Stateful`
  accumulation still works across a job's chunks.
- **`Test.createStub` stubs survive being queued with a batch job.** The
  serialization clone treated stubs as non-serializable and reset them to their
  field initializers, so a stateful batch that received stubs through its
  constructor ran with null dependencies when `Test.stopTest()` executed the
  job. sfapex preserves injected stubs across batch queueing; only
  `@IsTest` class instances are lost.
- **Multi-argument `System.Url` constructors are implemented.** Only
  `Url(spec)` existed, so `new Url(context, spec)` failed with "URL constructor
  requires 1 argument". `Url(context, spec)`, `Url(protocol, host, file)`, and
  `Url(protocol, host, port, file)` now work: a null context throws a
  `NullPointerException` even for an absolute spec, a spec carrying a protocol
  stands alone, a query-only spec truncates the context path at its last slash,
  other relative specs resolve against the context, and a port of `-1` means no
  explicit port.
- **Instance field access binds to an inherited property, not a same-named
  subclass static.** Apex names are case-insensitive, so a subclass's
  `static final ACTION_TYPE` constant can collide with an `action_type`
  property inherited from a parent. Access through an instance expression
  (`this.x`, `var.x`, a chained access) bound to whichever the class chain
  produced first, so `this.action_type = ACTION_TYPE` wrote the static and the
  parent's methods read the untouched property as null. Instance access now
  prefers a non-static member anywhere in the inheritance chain, and reaches
  the inherited property's setter body; access through a class name stays a
  static context.
- **A `return` in a `finally` block wins after the `try` block throws.** The VM
  applied a `finally` block's return only when the `try` block completed
  normally; once it threw, the return was discarded and control fell through to
  the statement after the `try`, or the exception was re-thrown. A method that
  catches its own exceptions and returns its result from a `finally` block
  therefore returned whatever followed the `try` statement, often null. The
  `finally` block's return value now wins and discards an exception no `catch`
  clause handled.
- **Null `Set` and `Map` copy constructors throw a `NullPointerException`.**
  `new Set<T>(nullList)` built a one-element set holding the null and
  `new Map<K,V>(nullMap)` and `new Map<Id,SObject>(nullList)` built empty maps,
  so code relying on the exception to enter a `catch` block ran on through the
  `try`. `new List<T>(null)` remains the exception, yielding an empty list.
- **Field access on a null SObject throws even in argument position.** Reading
  a field off a null SObject held in a local or a parameter throws a
  `NullPointerException`, but the VM converted the error to a null value when
  the access was written as a method argument, a list-literal element, an
  SObject constructor value, or the argument to `String.valueOf`, so the
  failure surfaced later inside the callee or not at all.
- **A for-each over a null collection throws.** The statement skipped the loop
  whenever the collection came from a method call returning null; sfapex
  throws a `NullPointerException` for a null list from a user method, an
  interface method, `Map.get`, a method argument, or a ternary.
- **An out-of-range list subscript reports sfapex's message.** A subscript
  read threw a `ListException` whose message carried the source path, line
  number, and list size ("Class.cls:30: list index out of bounds: 0 (list size:
  0)"); it now reports "List index out of bounds: 0", as `get()`, `set()`,
  `remove()`, and `add(index, value)` already did. Code that inspects a caught
  `ListException`'s message now matches.
- **A chained static field token resolves to the root object's field.**
  `Account.Owner.Name` is `Account.Name` on sfapex: every intermediate
  segment is ignored, whether it names a relationship, a plain field, the
  `fields` accessor, or nothing at all. The VM instead built a relationship
  name from the chain and failed with "getDescribe() called on non-SObjectField
  instance". Only the last segment must exist on the root object, so
  `Account.Owner.Alias` and the bare `Account.Owner` fail to compile with
  "Variable does not exist". A Schema token or describe value also never
  converts to or from a primitive: `String s = Account.Name` is "Illegal
  assignment from Schema.SObjectField to String", the reverse assignment, a
  return, and a token passed for a `String` parameter all fail as they do on
  sfapex.
- **`System.Label` references resolve case-insensitively in unnamespaced
  code.** A label reference whose casing differed from the label definition
  missed the lookup in subscriber code and leaked an unresolved reference into
  runtime values, so `Boolean.valueOf` on it threw "Invalid boolean or String:
  &{System.Label.X }". Label references are now canonicalized whatever the
  executing namespace.
- **JSON deserialization checks the first token's type.** `JSON.deserialize`,
  `JSON.deserializeStrict`, and `JSON.deserializeUntyped` read the first
  complete JSON value and ignore trailing content, so an unquoted
  `2024-01-07T00:00:00.000Z` deserialized to a `Datetime` from its leading
  `2024` instead of raising "Malformed JSON". A bare number in a temporal
  position now reads as its text, a `String` target returns the token's text
  whatever the token is, `List` and `Set` targets raise "Expected '[' at the
  beginning of List/Set" for any non-array token, `Map` and user-class targets
  raise the matching "Expected '{'" errors, numeric and Boolean targets coerce
  string tokens through their trimmed text and truncate float tokens toward
  zero, and bare words fail with Jackson's "Unexpected character" and
  "Unrecognized token" messages and locations. `JSON.serialize` no longer emits
  internal `__`-prefixed markers such as `__isClone`, so a cloned, inserted
  record round-trips with its Id serialized last.
- **`JSON.deserialize` runs a property's setter body.** It wrote the property's
  hidden backing value directly, so a property whose setter stores the value in
  a separately declared field never ran that setter and a getter reading the
  declared field returned null. The setter now runs for each JSON member
  present, including an explicit null; absent members are skipped and a member
  whose property has no setter is silently ignored, in both lenient and strict
  modes.
- **JSON rejects a space between the date and time.** Joda's
  `dateOptionalTimeParser` separates them with a literal `T`, so
  `"2026-04-01 00:00:00"` now fails as malformed after the date instead of
  parsing. `Datetime.valueOf` still accepts the space form. An SObject temporal
  field's "Cannot deserialize instance of ..." error carries the failing
  member's document location for a `Datetime` field and none for a `Date` or
  `Time` field, whichever way the value failed.
- **`SUM` totals exactly.** A sum over a numeric field accumulated in floating
  point, so a run of scale-2 values landed a fraction of a cent off
  (`517.45 + 334.98 + 246.00` gave `1098.4300000000001`). Numeric sums now
  total in decimal arithmetic on both SQLite and PostgreSQL.
- **A formula following `Owner:Queue` can read `QueueName`.** sfapex
  presents the owning `Group` through a Queue pseudo-object whose `Name` is
  exposed as `QueueName`; the SQL generator resolved the qualifier to `Group`
  and then failed with "No such column 'QueueName' on entity 'Group'", so any
  query selecting such a formula field threw a `QueryException`.
  `Owner:Queue.DeveloperName` and every other Queue field keep their `Group`
  names.
- **A null formula field reads as a typed blank from another formula.** In
  record-context evaluation (trigger records, validation rules), a formula
  field whose own formula traverses a null lookup resolved to null, so a
  consuming formula's `Check__c = false` or `Text__c <> 'x'` evaluated to
  unknown instead of true. A checkbox formula field now materializes as
  `false` and a text formula field as the empty string; a null-lookup traversal
  written directly in the consuming formula still evaluates as null.
- **Email field values are trimmed and lowercased before triggers run.**
  sfapex stores an Email-type field's value trimmed and fully lowercased,
  rewriting it before before-triggers run on insert, update, upsert, and
  `Database.insert`, for standard and custom Email fields alike, while the
  caller's in-memory record keeps what it was assigned. aer kept the assigned
  casing, so a queried email compared against a lowercase literal failed.
- **Trigger record numeric values carry the field's declared scale.** DML
  coerces `Trigger.new` values to the field's scale before triggers run, so a
  currency field assigned `Integer` 84 reads as `84.00` in every trigger
  context while the caller's SObject keeps the scale it was assigned. aer left
  the caller's scale, so Apex building string keys from both `Trigger.new` and
  queried records never matched them.
- **Assigning a wrong-prefix Id to a record's own `Id` field is rejected.**
  sfapex raises "TypeException: Invalid id value for this SObject type"
  both for the constructor form (`new Account(Id = contactId)`) and for direct
  assignment (`acc.Id = contactId`, including string literals and
  `Id.valueOf` values); aer checked only the constructor form.
- **An upsert batch rejects repeated external Id values.** There was no
  duplicate-key check, so two records sharing an external Id value each went
  through the normal save path. sfapex rejects every record whose external
  Id value repeats within the batch, before field validation, with
  `DUPLICATE_VALUE` and "Duplicate external id specified: <value>". Records
  with a distinct value in the same batch still save, a plain external Id field
  compares case-insensitively and reports the lowercased value while a
  case-sensitive field keeps the spellings distinct, and an Id-keyed upsert
  naming the same record twice throws `System.ListException` "Duplicate id in
  list".
- **A derived `Group` `DeveloperName` gets a numeric suffix when it collides.**
  A `Group` inserted without a `DeveloperName` got one derived from its `Name`
  with no regard for existing groups, so inserting a queue named after an
  already-deployed queue produced two rows with the same `DeveloperName` and
  queries by that name returned both. sfapex appends the first free integer
  suffix (`Name`, `Name1`, `Name2`, …) among groups of the same `Type`,
  assigned per row so a batch of same-named groups is uniquified within the
  batch; a queue and a regular group may still share a name.
- **A duplicate rule runs on update only when a matched field changes.**
  sfapex recomputes match keys as it saves, so editing an unrelated field
  never surfaces a duplicate the record already had. aer ran every applicable
  rule on every update, so updating an unrelated field of a record whose name
  already duplicated another failed the save with `DUPLICATES_DETECTED`.
  Renaming a record onto another is still detected, including when only the
  letter case of the matched value changes.
- **Approval step entry criteria decide which step a record enters.** They were
  not modeled, so a record that should skip a step still had that step's
  approvers resolved and a submission could fail with `MANAGER_NOT_DEFINED` on
  a step it never enters. Criteria are now parsed from each `approvalStep` and
  evaluated with the workflow criteria evaluator: a record that fails them
  skips the step, running out of steps completes the approval, and a submission
  that enters no step completes without a workitem while the request itself
  still succeeds.  `Approval.ProcessSubmitRequest.setSkipEntryCriteria` was
  stored and never read; it now submits the record to the named process whether
  or not the record meets that process's entry criteria.
- **Workflow and approval criteria support the relational operations.**
  `lessThan`, `greaterThan`, `lessOrEqual`, and `greaterOrEqual` fell through
  to a default that always evaluated false, silently disabling every workflow
  rule and approval criterion resting on them. Numbers now compare numerically
  and everything else as text, which orders ISO-8601 dates correctly, and an
  unmodeled operation reports itself instead of quietly failing. A blank
  numeric field reads as zero in these comparisons, as it does on the org, so a
  record with a null number meets "lessThan 50000"; blanks of other types still
  have no ordering.
- **Submitting a record that is already in an approval process fails.**
  `Approval.process` accepted a `ProcessSubmitRequest` for a record with a
  pending `ProcessInstance` and created a second one. A record can be in only
  one approval process at a time, so the submission now fails with
  `ALREADY_IN_PROCESS`.
- **A `BackToPrevious` rejection returns the process to the previous step.**
  Rejecting a step whose `rejectBehavior` is `BackToPrevious` ended the
  process. It now records the Rejected step row, runs only that step's
  `rejectionActions`, creates a new workitem for the previous step's approver,
  and leaves the instance `Pending`.
- **An approval process's field updates save the record.** They were written
  straight to storage, so the object's triggers, workflow rules, and
  record-triggered flows never ran — an org that keys a record-triggered flow
  on a flag field an approval action sets saw nothing happen. They now save
  through the pipeline like a workflow field update, bypassing validation
  rules.
- **`Approval.ProcessWorkitemRequest` rejects unknown and null actions.** The
  action was upper-cased and any unrecognized value was treated as a successful
  "Submitted" transition. It is now matched exactly and case-sensitively
  against `Approve`, `Reject`, and `Removed`; anything else, including
  `approve` and `APPROVE`, fails with `INVALID_OPERATION` "Illegal transition
  type", and a null action fails with `REQUIRED_FIELD_MISSING` naming the
  action field. A classified approval failure thrown under `allOrNone=true` now
  carries its status code, message, and fields as the `DmlException`'s DML
  error row, so `getDmlType`, `getDmlMessage`, and `getDmlFieldNames` report
  them instead of `UNKNOWN_EXCEPTION`.
- **A workflow field update is judged against the stored row.** It compared
  against the save's in-memory snapshot, so when a nested DML from the save's
  own after triggers had already saved the value the field update computes, the
  update was treated as a change and re-fired the update triggers on every
  save, looping trigger and workflow cycles into the SOQL query limit. The
  stored row is now re-read and fields that already match it are dropped before
  deciding whether anything changed.
- **A rollup change that re-saves the parent runs its record-triggered flows.**
  The rollup recalculation path ran validation rules and Apex triggers on the
  parent but dispatched no flows, so a before-save flow gated on the rollup
  field changing never fired and after-save flows on the parent were skipped.
- **Record-triggered flows run again for each top-level DML statement.** The
  per-statement flow dedupe was cleared only by insert and update statements,
  so a flow that ran for a record during an earlier statement's cascade was
  silently skipped when a later delete, undelete, upsert, or merge statement,
  or any `Database.` method, saved the record again. Every top-level DML entry
  point now clears it; DML issued by a flow stays inside the flow's cycle.
- **`Database.insert` and `Database.delete` dispatch record-triggered flows.**
  `Database.insert` (and the insert half of `Database.upsert`) ran before-save
  flows and workflow rules but never dispatched after-save flows, so a flow's
  immediate path never ran for records inserted that way, and `Database.delete`
  skipped before-delete flows that the `delete` statement runs.
- **A before-save flow's Custom Error survives a partial save.** The
  partial-save paths behind `Database.insert` and `Database.update` with
  `allOrNone=false` ran the before-save flows and then cleared every record's
  errors before the Apex triggers, so a record the flow rejected lost its error
  and saved. Records carrying errors after the before-save flows now leave the
  trigger batch and keep their errors for their `SaveResult`.
- **A flow record element with a fault connector takes the fault path.** A
  create, update, or delete element carrying a fault connector was converted as
  though it had none, so a row-level failure threw out of the generated flow
  code and failed the triggering save. Such an element now saves with
  `allOrNone` false and hands each interview the message Salesforce reports as
  `$Flow.FaultMessage`: rows that succeed stay saved, only the interviews whose
  rows failed take the fault path, and an Update Records element whose filter
  matches no records is not a fault. An element with no fault connector keeps
  its unhandled-fault behavior.
- **Deleting an already-deleted record fails with `ENTITY_IS_DELETED`.** A
  record an enclosing statement is still deleting stays a no-op, which is what
  a cascade needs, but a delete that has already completed no longer makes a
  later one succeed silently.
- **Flow Transform elements run in interviews.** An interview that reached one
  failed with "Unknown flow element", and a subflow called from a
  record-triggered flow raised that as `CANNOT_EXECUTE_FLOW_TRIGGER` and rolled
  back the save. A Map binds each member of the source collection to the
  element's item variable and evaluates the element's actions against it,
  producing scalars or records, and a Count or Sum reduces the named
  collection. A Get Records element that found nothing stores null, and mapping
  null stores null rather than an empty collection, so an Is Null decision on a
  mapped output takes the right branch.
- **`BLANKVALUE` converts in flow formulas.** A flow formula calling it failed
  conversion as an unsupported function, and an unconvertible formula drops the
  whole flow, so none of that flow's automation ran. It now converts to a
  conditional: over text the blank test is `String.isBlank`, matching the
  formula engine's rule that null, empty, and whitespace-only text is blank,
  and over every other type it is a null comparison.
- **A flow's string values render their `{!reference}` merge fields.** The
  interview engine assigned such a value verbatim, so an invocable action or a
  text field received the template text, and the converter concatenated the raw
  typed values. Both engines now render each merge field the way the Flow
  runtime renders a value landing in text: a number in the locale's grouped
  form, a date in its long form, a global variable's Id as fifteen characters,
  a record Id as eighteen, and null as empty text. A literal's merge fields
  resolve against the variable values at element entry, so a text variable an
  earlier item of the same Assignment element sets renders empty in a later
  item's literal.
- **A record-triggered flow's entry filters compare an empty string as null.**
  Start filters use SOQL semantics, where an empty string is null, so a
  `NotEqualTo ''` filter excludes records whose field is null and `EqualTo ''`
  matches them. aer compiled these to Apex comparisons against `''`, so a flow
  gated on `Field NotEqualTo ''` ran for records with a null field and its
  record updates overwrote fields read from a null parent. Decision conditions
  keep Apex semantics.
- **A cross-object reference in an interview hydrates the parent record.** A
  path like `var_Rec.Parent__r.Field__c` on a trigger record passed into a
  subflow silently resolved to null, because trigger records strip relationship
  data, so a `NotEqualTo` decision on it wrongly matched and fired flow paths
  Salesforce skips. Missing parents are now fetched through the lookup, in
  decision conditions, flow formulas, and record-update input values.
- **A subflow's Apex actions batch across a trigger batch.** The Flow runtime
  stops every interview at an action element, makes one invocable call carrying
  all their requests, and resumes each with its own row of the outputs; the
  interview engine called the invocable once per interview, so an action
  reached through a subflow charged the transaction one call and one set of
  SOQL queries per triggering record. A faultable call's failure routes every
  parked interview through the element's fault connector, and Apex that
  observes a parked interview through `getVariableValue`, `isPaused`, or
  `wasExecuted` forces it to complete on its own. An Apex action's
  automatically-stored output is now available as `<element>` and, for an
  Apex-class output, `<element>.<field>`.
- **A filter-criteria Update Records element queries once per trigger batch.**
  In a lockstep handler flow, including a Process Builder action group updating
  the record that started the process, the element issued its filter SOQL once
  per interview, so an N-record trigger batch spent N queries where the Flow
  runtime spends one.
- **`ChatterFeeds.postFeedItem` is implemented.** The entry point removed after
  API 31.0 threw `NotFoundException` unconditionally. It now inserts the same
  `FeedItem` as `postFeedElement` for both the `FeedItemInput` and plain-text
  forms, running the DML pipeline so subscriber triggers see the post, and
  answers with a `ConnectApi.FeedItem` whose type and visibility are the
  ConnectApi enums. Message bodies also flatten mention segments now, so
  `postFeedElement`, `postComment`, and `postAnnouncement` accept a mention
  rather than being text-only.
- **A source-loaded report is owned by its folder.** sfapex models report
  ownership through the `Folder` object, so a report deployed into a public
  folder carries the folder's Id in `OwnerId`. aer defaulted it to the running
  user, so `SeeAllData` code filtering `OwnerId != UserInfo.getUserId()` never
  saw such reports.
- **A permission set group naming a missing permission set is reported at load
  time.** It previously failed deep inside VM pool initialization, long after
  metadata loading. The fully merged schema is now validated up front, and the
  error lists every broken group and all of its missing permission sets at once
  instead of aborting on the first.
- **A mock package survives `unpack` and `create` unchanged.** Rebuilding a
  package built by `aer package mock` altered its schema: Location fields were
  exported as Text with their halves as separate standard fields, person
  account (`__pc`) fields lost their custom flag, custom metadata types gained
  a `Name` field and had their standard fields defined three different ways,
  picklists imported with no length instead of 255, an ampersand in a field
  label or picklist value label came back as `&amp;`, a metadata
  `<defaultValue>` was stored two different ways, custom settings got an
  `OwnerId` and the wrong `Name` length, and global value sets and auto-number
  name fields were dropped. Each is fixed, so the rebuilt package carries the
  same fields as the original.
- **DataWeave handles quoted dot-selector keys, ragged CSV, and format
  directives.** The DataWeave engine now parses quoted keys in dot
  selectors, accepts CSV rows whose field count differs from the header, and
  parses temporal coercion format directives as Java `DateTimeFormatter`
  patterns, including optional sections and the zone-less `LocalDateTime` and
  `LocalTime` types.

## v1.2.40 — 2026-08-27

- **`MIXED_DML_OPERATION` is enforced.** sfapex refuses to mix DML on
  restricted setup objects (`UserRole`, `GroupMember`, `QueueSobject`,
  `PermissionSet`, `PermissionSetAssignment`, `PermissionSetGroup` and its
  components, `ObjectPermissions`, `FieldPermissions`, `SetupEntityAccess`, and
  the rest) with DML on ordinary objects in one transaction, and aer now raises
  the same error.
- **`User` DML is gated on the Manage Users permission.** A `User` insert by a
  running user without Manage Users fails with `REQUIRED_FIELD_MISSING
  [ProfileId]`, because the org strips `ProfileId` for non-administrators, and
  an update of admin-only `User` fields on another user's record fails with
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`.
- **`DmlException.getDmlFieldNames` reports field names for
  `Database.insert`.** The failing rows' field names are now carried into the
  exception that `Database.insert` with `allOrNone` raises, as they already
  were for the `insert` statement.

## v1.2.39 — 2026-08-26

- **Flow interviews select the relationship fields a flow reads through a
  record lookup.** An autolaunched flow run through `Flow.Interview` that reads
  a relationship field off a Get Records result (for example
  `{!Loop_Items.Parent__r.Flag__c}` in a decision or formula) silently
  resolved the reference to null, because the query only selected the lookup's
  own fields; a decision branch depending on it never ran and its output
  collection stayed null. The lookup's query now includes every field path the
  flow reads through its stored variable, including through loops and
  collection processors that iterate its collection, from decision conditions,
  assignments, record element values and filters, action and subflow inputs,
  and formula and text-template merge fields. Object, relationship, and field
  names in those references resolve with the executing namespace first and
  the authored name second.
- **Flow interview Get Records honors `sortField` and `sortOrder`.** The
  lookup's rows are now ordered as configured instead of coming back in
  storage order.
- **Flow interview formulas resolve dotted record references.** A
  `{!Element.Field}` merge field inside a formula previously evaluated to an
  empty string; it now reads the field from the stored record.
- **Adding a record to a flow collection stores a copy.** Reusing one record
  variable across loop iterations now builds distinct collection entries,
  matching flow value semantics, instead of every entry reflecting the
  variable's final state.

## v1.2.38 — 2026-08-26

- **`WEEKDAY` is converted in record-triggered flow formulas.** A flow formula
  such as `WEEKDAY(DATEVALUE({!$Record.CreatedDate}))` previously had no
  conversion: the formula reference was emitted as a bare
  identifier that evaluated to text at runtime, so the flow's record create
  failed with "SObjectException: Illegal assignment from String to Date".
  `WEEKDAY` now returns the day of the week, 1 (Sunday) through 7 (Saturday),
  and is null-guarded like the other date functions.
- **Date arithmetic on `Datetime.date()` type-checks in generated flow
  handlers.** Expressions like `someDatetime.date() + days` failed the
  handler's typecheck with "Illegal assignment from Integer to Date" because
  the `date()` result was left untyped; it now resolves to `Date`. A user class
  with the same name as a stdlib type shadows the stdlib type for such calls.
- **Auto-stored subflow outputs are cast to their target type.** A subflow
  output read back through `Flow.Interview.getVariableValue` is `Object`-typed,
  so assigning it to a typed field or variable now emits an explicit cast
  instead of generating code that fails to type-check.

## v1.2.37 — 2026-08-26

- **Non-reparentable master-detail fields are read-only once a record has an
  Id.** Assigning such a field on an SObject that already carries an Id, even
  a fake Id stamped on an in-memory record, now throws `System.SObjectException`
  "Field is not writeable" at assignment time, matching sfapex. Previously
  the write was silently allowed. Named field arguments in the SObject
  constructor remain permitted.
- **`JSON.deserialize` into SObjects resolves columns by exact API name and
  raises sfapex's unknown-column errors.** Scalar fields, child relationships,
  and parent `__r` keys now match only their fully qualified API names; a bare
  key in a namespaced org no longer binds to the namespaced field. Unknown
  columns on the top-level record are tolerated and dropped (their nested
  known columns still apply to the record, and a non-empty array anywhere
  inside throws "No field name specified on column for sobject of type
  <T>"); a child-relationship row rejects any unknown column with "No such
  column '<key>' on sobject of type <RowType>"; a parent-relationship value
  rejects one with "Cannot deserialize instance of ... or request may be
  missing a required field". A child-relationship value must be a
  `QueryResult` object ("QueryResult must start with '{'"), a nested
  `attributes` key that duplicates the record's own throws "Duplicate column
  specified for sobject at location: [Line: L, Column: C]", and a parent
  value deserializes as its `attributes.type` so polymorphic lookups keep
  their `Type` and `Name` fields.
- **`JSON.serialize` no longer emits dropped or internal columns.** Unknown
  columns dropped during deserialization stay invisible when the record is
  serialized again, and deep parent-path selects (`Account.Owner.Name`) no
  longer leave dotted storage columns in the output; only the nested
  relationship records are serialized.
- **`SObject.putSObject` validates the target relationship.** Passing a field
  that is not a reference field throws `System.SObjectException` — "<Type>.<Field>
  is not a relationship" for the token form, "Invalid relationship <name> for
  <Type>" for the string form, and `put` of an SObject value into a String
  field throws "Illegal assignment from <Type> to String".
- **Custom metadata records serialize with only qualified field names.** A
  packaged `__mdt` record no longer serializes each namespaced field twice
  (`ns__Active__c` and `Active__c`), so `JSON.serialize` followed by
  `JSON.deserializeStrict` into the same type round-trips from package code.

## v1.2.36 — 2026-08-18

- **A queried row returns only the branch it takes through a `TYPEOF` clause.**
  The relationship was typed by whichever `WHEN` clause a projected column
  belonged to, so a `ContentDocumentLink.LinkedEntityId` pointing at one object
  came back as an empty instance of an unrelated one, and every branch's fields
  were marked queried on every row. A row whose type matches a `WHEN` clause now
  comes back typed as that object with that clause's fields; a row matching no
  clause comes back typed `Name` when the query has an `ELSE` branch, and null
  with the lookup Id field still populated when it does not. The Id always comes
  back whether or not the branch selected it, and reading a field that a
  different branch projected throws `SObjectException`, even when that field
  exists on the row's own object. The `ELSE` branch also no longer builds a
  `COALESCE` over every object the polymorphic field can reference, which
  exceeded SQLite's argument limit and failed queries on a relationship as wide
  as `ContentDocumentLink.LinkedEntity` outright.
- **`Approval.process` accepts its `allOrNone` argument.** With
  `allOrNone=false` a failing request rolls back only its own work and returns a
  failed `ProcessResult` carrying the failure as a `Database.Error`, with null
  `entityId`, `instanceId`, and `instanceStatus` and an empty `newWorkitemIds`,
  while the remaining requests commit. With `allOrNone=true`, and with the
  one-argument form, a failure throws the row-naming `DmlException` and rolls
  back every request in the batch, including ones that had already succeeded; a
  null `allOrNone` throws `NullPointerException`. Per-request failures now carry
  a real status code, `NO_APPLICABLE_PROCESS`, `REQUIRED_FIELD_MISSING`,
  or `MANAGER_NOT_DEFINED`, instead of a formatted string, a request naming a
  nonexistent workitem fails with `INVALID_CROSS_REFERENCE_KEY` rather than
  returning a fabricated success, and a successful `ProcessResult` reports
  `getErrors()` as null rather than an empty list.
- **Approval processes evaluate their entry criteria.** Submitting a record
  without naming a process evaluates each active process's criteria in process
  order and enters the first that accepts the record; an explicitly named
  process must also accept it, and when an object has approval processes but
  none accept, the submission fails with `NO_APPLICABLE_PROCESS`. Criteria
  items, boolean filters, and criteria formulas are read from the approval
  process metadata and evaluated with the workflow criteria machinery, and are
  qualified with the package namespace when they ship in a package.
- **Approval `ActorId` and `TargetObjectId` fields are name-pointing polymorphic
  lookups.** `ProcessInstance.TargetObjectId`,
  `ProcessInstanceHistory.TargetObjectId`, and the `ActorId` and
  `OriginalActorId` fields on `ProcessInstanceStep`, `ProcessInstanceWorkitem`,
  and `ProcessInstanceHistory` now resolve their `Type` pseudo-field to the
  object-type discriminator and their `Name` pseudo-field through the `Name`
  object, so `ActorId` on a record whose owner is a queue or a user projects the
  right name. Plain multi-target lookups such as `EmailTemplate.Folder.Type`
  keep resolving real referent fields. `Name` rows carry AutoNumber names, and
  the `Name` object follows sfapex's test data isolation: rows that existed
  before a test project null names, rows inserted during the test read back, and
  the transaction rollback restores the baseline.
- **A queue and a public group can share a `DeveloperName`.**
  `Group.DeveloperName` is unique per `Type`, not globally, but the metadata
  loader upserted `Group` records by developer name alone, so a public group
  loaded after a same-named queue overwrote the queue's row.  `aer test` also
  accepts `.queue`/`.queue-meta.xml` files passed explicitly, which it
  previously ignored.
- **Dangling lookup Ids report `INVALID_CROSS_REFERENCE_KEY` on the fields
  sfapex reports it for.** Writing a well-formed but nonexistent Id into a
  reference field raised `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY` for
  every field except `OwnerId`, so reassigning an approval work item to a
  deleted user (`ProcessInstanceWorkitem.ActorId`) reported the wrong status
  code and message.
- **Flow formula text functions accept non-text operands.** `LEFT`, `RIGHT`,
  `MID`, `LEN`, `UPPER`, `LOWER`, `TRIM`, `LPAD`, `RPAD`, `CONTAINS`,
  `SUBSTITUTE`, and `FIND` applied to an Id-typed reference generated a `String`
  method call on the Id, which failed to compile with "Method does not exist:
  left on builtin type Id". The operand is now rendered as text when its type
  is not `String`.
- **Three constructs Salesforce rejects at compile time are now rejected.** A
  bare expression that computes a value and does nothing with it fails with
  "Expression cannot be a statement".  Previously only unary operators were
  checked, so an identifier, literal, field access, comparison, ternary, cast,
  index, or `instanceof` passed. The operand of `++` or `--` must be assignable
  wherever the operator appears, so `switch on ---p` fails with "Expression
  cannot be assigned". A bare identifier on the left of an assignment that names
  nothing in scope fails with "Variable does not exist". Switch statements are
  covered too: the subject, every `when` value, and every `when` body are now
  checked like any other expression or statement, with a `when Type var` name
  bound over its case body.
- **Loading a source directory is faster.** Each source tree was traversed
  multiple times.  Each tree is now captured once and every traversal answered
  from that capture.
- **Test runs spend less time on permissions, formulas, and name lookups.**

## v1.2.35 — 2026-08-17

- **`ADDMONTHS` works in formulas evaluated by Apex.** Only the SOQL translation
  implemented it, so `recalculateFormulas` and dynamic `Formula.builder`
  evaluation always yielded null. It now returns the shifted date with month-end
  clamping, matching the SOQL behavior, including leap-day clamping, year
  rollover, negative month counts, and null dates.
- **Triggers at API version 67.0 or later default to user context.** The default
  was taken from the current class's API version so a 67.0 trigger kept the
  system-mode default for SOQL, DML, and `Database` methods. The executing
  trigger's own API version now decides; `WITH SYSTEM_MODE` and `as system` opt
  out, and a class called from the trigger keeps its own default.
- **`USER_MODE` queries enforce field-level security on `WHERE`-clause fields,
  while `WITH SECURITY_ENFORCED` does not.** A user-mode query filtering on a
  field the running user cannot read now fails with the inaccessible-field
  `QueryException`, whose message gains the "If you are attempting to use a
  custom field" hint and echoes the field as authored, bare or
  namespace-qualified. `WITH SECURITY_ENFORCED` applies only to the `SELECT` and
  `FROM` clauses, so a query selecting accessible fields while filtering on an
  inaccessible one succeeds with the filter applied.
- **Workflow field updates bypass custom validation rules.** A field update may
  write a value a direct DML update would be rejected for, and the save of the
  re-fired update triggers' changes does not re-run the rules either. Field
  updates ran through the full update pipeline, so a rule matching `ISCHANGED` on
  the updated field failed the triggering DML.
- **Workflow rules with `triggerType` `onCreateOnly` fire.** They previously
  never executed. Such a rule now runs its actions on insert only; updates never
  evaluate it, not even an edit that moves the record into the criteria.
- **`Datetime.format` renders full month and day names for pattern runs of four
  or more letters.** Month (`M`, `L`) and day-of-week (`E`) are
  `SimpleDateFormat` text fields, where any run of four or more letters gives the
  full name; the converter topped out at four letters, so `MMMMM` produced
  "November11" and `EEEEE` produced "SaturdaySat".
- **`Datetime.format` supports the general time-zone pattern `z`.** It renders
  the short zone name (`PDT`), `GMT` for UTC, and a GMT offset for a zone with no
  name.
- **A subscriber permission set or profile can grant a custom permission shipped
  in a managed package.** Schema import failed with "no CustomPermission named
  `pkg__Advanced_Access` found" before any package schema was merged, so the
  reference could never be satisfied by `--package`, `--package-dir`, or a
  `path@ns` source dir. Such references are now resolved after the last package
  merge, and the same error with its package hint is raised only for whatever
  remains unresolved. A namespace-qualified name resolves against the owning
  namespace's record, and a bare name still never binds to a packaged permission.
- **`aer exec` handles subscriber source alongside `path@ns` sources.** It built
  one schema from every directory and then applied the single namespace to all of
  it, so subscriber objects like `Entry__c` became `pkg__Entry__c` and failed
  type checking; with two or more namespaces no namespace was applied at all and
  package objects were unresolvable. `exec` now mirrors `test`: the base schema
  comes from unnamespaced dirs only, and each namespaced path group is built with
  its own namespace and merged as a package.
- **`aer license show --key` displays a public-only license without
  `GITHUB_TOKEN`.** The command ran full validation, including GitHub org
  membership verification. It now decodes the key and checks its format,
  expiration, and signature only; `license show` for an installed license still
  runs full validation.

## v1.2.34 — 2026-08-16

- **Duplicate rule matching implements the `CompanyName`, `Street`, and `City`
  methods.** Rule items using them fell through to exact comparison, so the
  standard Account matching rule never detected the fuzzy duplicates Salesforce
  detects.
- **A rollup over similarly named parent records no longer fails with
  `DUPLICATES_DETECTED`.** The rollup engine recalculates parents in batch but
  saved them outside a duplicate-rule save scope, so the parents were compared
  against each other. Records saved in the same call are never compared against
  each other, so a bulk rollup over many similarly named parents now saves
  cleanly.
- **A successful partial-save retry keeps its triggers' side effects.** When a
  partial save (`allOrNone` false) has after triggers fail some rows, the
  successful subset is retried with triggers re-fired. The batch-update path
  then ran its failed-row restore anyway, rolling back to a savepoint taken
  just before the retry and re-saving only the row fields, so an after trigger
  that wrote to another record on behalf of a surviving row silently lost that
  write whenever any other row in the call failed. The restore now runs only
  when the final attempt still had failures.
- **`Schema.getGlobalDescribe()` resolves keys of any casing.** The returned map
  stored lowercase keys plus an original-case alias, so `get` and `containsKey`
  with a mixed-case key matching neither spelling returned null. `keySet()`
  still returns lowercase names, and a `putAll` copy into a regular map remains
  case-sensitive with lowercase keys.

## v1.2.33 — 2026-08-15

- **Updating a `List<SObject>` enforces the same sharing write check as
  updating one record.** The single-record `update` path denies the write when
  class sharing is enforced and the running user has no edit access to the
  stored record, but the list path validated CRUD/FLS, duplicate Ids, and
  deleted entities and then wrote every row, so a `with sharing` class silently
  modified records the same update would have refused one at a time. The check
  now runs per row, and the failing row index is carried in the `DmlException`
  message.
- **A unique field constraint is evaluated against the final state of the whole
  DML statement.** One record can now take over a value another record in the
  same statement releases, and two records can swap values outright, matching
  sfapex.  A keyword DML exception's `getDmlIndex()` now reports the row that
  actually failed instead of echoing its argument.
- **A custom object share's `AccessLevel` is validated as a restricted
  picklist.** An invalid value now fails with
  `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST` on `[AccessLevel]` on the
  keyword list-insert path as well, reporting the failing row index.
- **A failed all-or-none list insert leaves `Id` unset.** When a later step,
  an after-insert trigger, workflow, or after-save flow, failed and rolled
  back, the Ids were still copied onto the caller's records, so re-inserting
  the same list threw "cannot specify Id in an insert call". `Id` and
  `PersonContactId` are now cleared on rollback and the retry succeeds.
- **Duplicate rule name matching applies its fuzzy algorithms.** The
  `FirstName` matching method matches nickname variants (Will/William,
  Liz/Elizabeth), initials against full names (J/John), and misspellings within
  its 85% threshold; `LastName` matches misspellings within its 90% threshold.
  A shared phonetic encoding alone is not a match. `Datacloud.MatchRecord` now
  reports one `FieldDiff` per matching rule item with the values `Same`,
  `Different`, and `Null`, using the relationship name for a parent item like
  `Account.Name`, and `getMatchConfidence()` returns 100.0 for every match.
- **Rollup summary fields aggregate to their real values.** `SUM`, `AVG`,
  `MIN`, and `MAX` over a rollup summary field silently returned zero, because
  the aggregate path treated the field as a query-time formula and read its
  stored column raw.
- **`Decimal.toString()` renders the value's scale.** A `Decimal` with a scale
  of two printed as `34` where sfapex prints `34.00`; it now agrees with
  `String.valueOf()` and with string concatenation. `Decimal.precision()`
  likewise counts the digits of the unscaled value, so `34.00` has a precision
  of four and `0.05` a precision of one.
- **`Decimal.format()` respects the running user's locale.** It hardcoded a
  comma group separator and a period decimal point; it now uses each of the
  locales' group and decimal separators, negative prefix, digit
  script, and grouping style (thousands or the Indian lakh/crore pattern).
  `Long.format()` and the `Double` overload share the same behavior.
- **Flows read auto-stored subflow outputs.** A subflow element with
  `storeOutputAutomatically` exposes the child flow's output variables as
  `ElementName.variable`, but only explicit output assignments were handled, so
  any converted flow reading one failed at runtime with "identifier not found
  in binding". A reference on a path where the subflow never ran resolves to
  null, matching Flow semantics.
- **Flow datetime literals evaluate correctly.** A `dateTimeValue` literal was
  emitted verbatim into `Datetime.valueOf`, which does not accept the ISO 8601
  form flow metadata stores, so an entry criterion like `CreatedDate >=
  <datetime>` threw "Invalid date/time" on every record save on the object.
- **Flow constants resolve on every reference path.** A flow's `<constants>`
  were parsed but never seeded into the interview, so any reference raised
  "Unknown flow variable reference". They are now seeded before variables, so a
  variable's default value can reference one, and cloned interviews carry them.
- **Record-triggered flows no longer expose relationship data on `$Record`.**
  Flows received the caller's record image verbatim, where Apex triggers get
  theirs stripped, so when the record came from a query with a partial parent
  projection a spanning reference threw `SObjectException`, "SObject row was
  retrieved via SOQL without querying the requested field", on the second hop.

## v1.2.32 — 2026-08-14

- **Flow global variable lookups no longer consume SOQL queries.** A flow
  reference to a global variable field with no `UserInfo` accessor
  (`$User.Custom_Field__c`, `$Profile.Description`, `$UserRole.DeveloperName`,
  `$Organization.City`) issued a query that counted against the governor limits
  at every evaluation so a trigger batch could exceed 100 queries on globals
  alone. The Flow runtime resolves these from the running user's context, so
  these lookups now run without counting queries or query rows.
- **Get Records is bulkified in handler-class flows.** A flow generated through
  the handler path (converging branches) ran its Get Records element once per
  record, consuming one query per record where the Flow runtime bulkifies the
  lookup across a trigger batch. A before-save handler Get whose filters AND
  together with exactly one per-record condition now runs a single combined
  query for the whole batch.
- **Process Builder record updates apply on converging-branch processes.** The
  generated handler discarded the updates without issuing DML, so every record
  update in such a process silently did nothing. Updates from filter-criteria
  action groups now run in place, in group order, so two action groups updating
  the same record no longer collide on a duplicate Id.
- **Process Builder update filters comparing old record values work on
  insert.** A filter referencing the prior value threw a
  `NullPointerException` on insert, where the old map is null; the comparison
  is now made against a null value, matching the Flow runtime.
- **Flow record updates match Salesforce write-set semantics.** A record passed
  into `Flow.Interview` from Apex writes back its populated fields while
  a `Trigger.new` record passed as `$Record` into a subflow writes only the
  fields the flow assigns. SObject values entering an interview are copied, so
  assignments inside the interview no longer mutate the caller's instance.
  A record update whose input names a single-record variable now updates that
  record instead of silently doing nothing.
- **Before-save flows whose record lookup filters on a formula no longer fail
  with "undefined bind variable."** The generated query referenced the formula
  by name with nothing defining it.
- **Flow apex action inputs convert Number resources to `Integer`.** Passing a
  flow Number resource into an `@InvocableVariable` declared `Integer` failed
  the generated class's typecheck with "Illegal assignment from Decimal to
  Integer" and aborted the run before the flow executed. The conversion the
  Flow runtime performs implicitly is now applied to action inputs as well as
  to field assignments, truncating a fractional value toward zero.
- **Flow formulas that subtract two dates generate valid Apex.** A formula
  subtracting two `Date` or two `Datetime` values produced Apex that sfapex
  rejects at compile time.
- **A flow formula's spanning field references are queried by after-commit
  elements.** An async-after-commit path selected only the fields other
  elements referenced, so a formula reading any other field threw "SObject row
  was retrieved via SOQL without querying the requested field" at runtime.
- **`SELECT COUNT()` always yields an `Integer`.** Assigning the result of an
  argument-less `COUNT()` query to a static field of an enclosing class from an
  inner class stored the raw `AggregateResult` instead of the count, because
  the unwrapping depended on being able to determine the target's declared
  type. `COUNT()` is typed `Integer` in Apex regardless of the assignment
  target, so it is now always unwrapped.
- **Rollup summaries with more than one record-type filter evaluate against
  every filter.** When an object carried multiple `RecordTypeId`-filtered
  rollups, all but one kept the authored record type label rather than its Id,
  and which one survived varied between runs.
- **`--json` test output is no longer lost after a workspace-expansion retry.**
  Every test result written after startup failed with "write |1: file already
  closed" and the JSON output disappeared.

## v1.2.31 — 2026-08-14

- **Duplicate rules are enforced during insert and update DML.** Each record's
  active duplicate rules run in the save order, after validation rules and
  before the write. A rule whose action is Block or whose operations include
  Alert fails the record with `DUPLICATES_DETECTED`, using the rule's alert
  text as the error message; report-only rules never fail the save. Partial
  saves surface the failure as a `Database.DuplicateError` whose
  `getDuplicateResult()` carries the matched records.
- **A new `Division` feature models Salesforce divisions.** `--feature
  Division` adds the `Division` object and the restricted `Division` picklist
  (label "Division ID") to the standard objects that carry it in a
  divisions-enabled org, plus `DefaultDivision` on `User` and `Group`.
  Changing a record's division or reparenting it transfers its related
  records. Custom objects opt in through the CustomObject `enableDivisions`
  flag, and master-detail details of a division-carrying object get a
  read-only field automatically.
- **Every active validation rule evaluates on every update.** A rule was
  skipped during update DML unless one of the changed field names appeared in
  its formula text, and all rules were skipped when no field values changed.
  sfapex evaluates every active rule on every update, including no-op
  updates, so a rule referencing only the parent lookup and a cross-object
  formula field now fires when an unreferenced child field is edited.
- **Formula fields that reference other formula fields evaluate in dependency
  order.** Evaluation order was previously undefined, so a dependent formula
  could be computed before its dependencies and store a null that was never
  repaired, surfacing as an intermittent `NullPointerException` when Apex
  divided by a formula field after `Formula.recalculateFormulas`.
- **`Formula.recalculateFormulas` matches sfapex semantics.** Formulas
  recompute from in-memory values, with missing dependencies fetched from the
  database by Id; loaded and mutated values win over stored ones, and blank
  handling is honored. In a multi-currency org, a currency-referencing formula
  whose currency-typed dependencies hold a non-null value fails with "isoCode
  of currency data should never be null" when the record supplies no currency
  context, nulling the field and reporting a `FormulaRecalcFieldError`; a
  non-null in-memory `CurrencyIsoCode` or a database fetch supplies the
  context. Single-currency orgs always recalculate currency formulas.
- **Percent formula fields convert between display and fraction forms
  consistently.** A formula returning a bare field reference, such as
  `IF(ISNULL(Pct__c), 0, Pct__c)`, skipped the display-form conversion, so
  the same field carried the fraction or the display form depending on the
  formula's shape, and a validation rule comparing a Percent formula total to
  `1.00` fired while the total displayed 100%. Recomputed values now get the
  same conversions as ordinary reads: Apex sees the display form and formulas
  read the fraction form.
- **Blank date fields stay null in "treat blanks as zeroes" formulas.** The
  zero substitution covers only number, currency, and percent fields, so a
  Number formula like `End_Date__c - Start_Date__c` with a blank operand now
  yields null instead of a date value, which had failed with an invalid
  numeric value error when saved into a Number field from a trigger.
- **A checkbox reached through a null lookup reads false in queried
  formulas.** sfapex applies blank substitution at the leaf field
  references of a queried spanning formula, so a checkbox behind a null
  relationship is false, never blank, and `NOT(Parent__r.Checkbox__c)` is
  true when the lookup is empty; aer evaluated the whole reference to false.
  Trigger records and validation rules keep the different, also
  reference-verified, behavior: there the whole cross-object reference is
  null, so the `NOT(...)` stays false.
- **SOQL `LIKE` honors backslash escapes.** A backslash escapes only the `_`
  and `%` wildcards; before any other character it pairs with that character
  as two literals. `'Alpha\_%'` matches a literal underscore and `'Alpha\\_%'`
  matches two literal backslashes followed by the `_` wildcard. Previously the
  escapes were ignored entirely, so a pattern like `'Alpha\_%'` matched
  nothing.
- **Updating a clone of a queried row writes back every populated field.** aer
  limited a clone's update payload to explicitly assigned fields. sfapex
  derives the write set from the record's populated fields, and `clone()`
  copies all of them, so the update writes every populated field back,
  overwriting whatever another update committed in the meantime, and
  `Trigger.new` exposes those stale values to trigger guards. Clones keep
  their query provenance: accessing an unqueried field still throws.
- **User-mode DML enforces edit field permissions across the whole update
  payload.** An update only checked that the user could read each field it
  wrote, so it succeeded without edit access; it now checks every field the
  record carries, not only the fields assigned since the query. Standard
  profiles' implicit grants on standard-object fields now extend to writes
  when the user has object create or edit access, so describe no longer
  reports an object as updateable while its own standard fields are not.
- **User-mode DML accepts system-generated and upserted immutable fields.**
  An AutoNumber field carried in a queried payload no longer fails the edit
  check, and AutoNumber fields now describe as neither createable nor
  updateable. A non-reparentable master-detail field is rejected only by the
  update operation: an upsert accepts it on its update leg as well as its
  insert leg, matching sfapex.
- **Restricted picklist DML errors include the field label.** `getMessage()`
  reads "INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST, Status: bad value for
  restricted picklist field: Bogus Value: [Status__c]" and `getDmlMessage()` /
  `Database.Error.getMessage()` read "Status: bad value for restricted
  picklist field: Bogus Value", matching sfapex; the label prefix was
  previously missing from both.
- **`Task.CompletedDateTime` is maintained at save time.** The field was
  previously never populated.
- **Manual shares granting a user no more access than the org-wide default are
  rejected.** Salesforce refuses such rows with `FIELD_INTEGRITY_EXCEPTION`
  ("trivial share level") on `AccessLevel`: with a ReadWrite sharing model
  both Edit and Read user shares are trivial, with Read only Read is, and
  Private accepts both.
- **Before-save flow record lookups are bulkified per trigger batch.** A Get
  Records element whose filters bind per-record values ran its query once per
  record, so a 200-record batch exceeded the 100-query governor limit.
  Repeated bind values within a batch now reuse the first lookup's result;
  before-save flows cannot perform DML, so the reuse cannot observe stale
  data. After-save flows keep per-record queries.

## v1.2.30 — 2026-08-12

- **Workflow rules run at correct stage of save order, on every DML path.**
  Previously only the `insert` and `update` keyword statements evaluated
  workflow rules at all, and they ran before the database write, so after
  triggers saw field-update values early and `Database.insert`/`update`,
  `upsert`, and lead conversion skipped workflow entirely. Rules now evaluate
  after the after triggers in all of those paths, and when a field update
  actually changes the record the before-update and after-update triggers fire
  one more time, during inserts as well, as on sfapex. Field-update and
  criteria formulas hydrate spanning parents from the lookup id rather than
  reusing a query-projected relationship image, which had resolved unselected
  parent fields to blank, and `ISNULL` over a text field is always false,
  matching the formula documentation.
- **A comma-separated workflow criteria value is a list of alternatives for
  every operation.** The list was split for `equals` and `notEqual` but
  compared as one joined string for `contains`, `notContain`, and
  `startsWith`, so a rule like `startsWith "Alpha, Beta"` never matched a
  record starting with "Alpha - ". Every operation now applies its semantics
  per alternative.
- **Rollup summary filters match each comma-separated value on its own.** The
  joined list was matched as a single pattern, with prefix or substring
  semantics applied only to the last element, so a `startsWith` filter like
  "Alpha, Beta, Gamma" gave prefix semantics to `Gamma` alone and required
  exact matches for the rest.  A child whose type began with "Alpha - " never
  entered the rollup. `contains` had the same defect with its leading
  wildcard.
- **Multi-step approval processes run from `approvalProcesses` metadata.**
  Submitting a record whose object has an active approval process assigns the
  first step's approver: a related user field is read from the target record, a
  user approver resolves by username, and a queue approver by the queue's
  developer name. An empty related-user approver field fails the submission
  with `MANAGER_NOT_DEFINED` naming the field's label, and `nextApproverIds`
  does not substitute for it; it only satisfies manually-chosen approvers.
  Approving a non-final step records a `ProcessInstanceStep`, replaces the
  acted-on workitem with the next step's, and keeps the instance `Pending`;
  only the final step's approval completes it. Validation errors carry
  sfapex's "Process failed. First exception on row N" wording. Objects
  without a definition keep the previous adhoc single-step behavior.
  `ProcessInstance.TargetObjectId` and `ProcessInstanceHistory.TargetObjectId`
  now reference every custom object, each custom object gains the
  `ProcessInstances` and `ProcessSteps` child relationships, and `ActorId` /
  `OriginalActorId` reference `Group` as well as `User`, since queues can be
  approval actors.
- **Approval process field update actions run.** Submitting, approving,
  rejecting, or recalling a record left it untouched, so a process whose
  actions set a status field never set it. A step's `approvalActions` and
  `rejectionActions` and the process's `initialSubmissionActions`,
  `finalApprovalActions`, `finalRejectionActions`, and `recallActions` are now
  resolved against the object's workflow field update definitions, including
  definitions no workflow rule references, which are now retained.
- **Record-triggered flows run in trigger order.** Registration order was
  previously undefined, so a flow whose entry criteria test a field an earlier
  ordered flow assigns could run first and silently skip itself.
- **Flow formula functions match the formula engine's blank-in, blank-out
  rule.** `DATEVALUE`, `TIMEVALUE`, `YEAR`, `MONTH`, `DAY`, `HOUR`, `MINUTE`,
  `SECOND`, `MILLISECOND`, `ADDMONTHS`, and `DATE` null-guard their operands,
  as do `LEFT`, `RIGHT`, `MID`, `UPPER`, `LOWER`, and `SUBSTITUTE`; `LEN` of
  blank text is 0. A Process Builder formula assigning `LEFT` of a null long
  text area, or an entry filter subtracting `DATEVALUE` of a null relationship
  field, threw a `NullPointerException`. `MID`'s start position is now 1-based
  and clamped to the first character, like `FIND`. `ROUND(num, digits)` now
  converts.  A flow formula using it previously aborted the run with a
  symbol-resolution error.
- **A flow's entry criteria formula is checked against prior values.** The
  "record changed to meet criteria" gate applied only to filter condition
  lists, not filter formulas, so a record that already met the criteria
  re-entered the flow and a flow's own update of its triggering record could
  re-trigger it. Cross-object paths on the old record hydrate through its
  lookup values, so they see the prior parent when the lookup itself changed.
- **Fields read only through a Loop element are queried.** A Get Records
  element's generated SOQL collected only fields referenced through the
  element's own name, so a flow that loops over the lookup's collection threw
  "SObject row was retrieved via SOQL without querying the requested field".
- **An Apex action's automatically-stored output is readable downstream.** With
  `storeOutputAutomatically`, references of the form `ElementName.field`
  resolved as static field reads and failed with "undefined static field",
  because the invocable's return value was discarded. The returned row is now
  captured per record and exposed to downstream elements.
- **The Add assignment operator on a scalar variable null-guards.** A bare
  compound assignment threw a `NullPointerException` when the value was null,
  e.g. a blank-as-blank formula field read off a queried record; a null value
  now leaves the target unchanged and a null target takes the value.
- **A flow that assigns a decimal value to an Integer field converts.**
  Assigning a Number formula, Number variable, or Decimal field reference to a
  field like `Account.NumberOfEmployees` produced Apex that failed to type
  check with "Illegal assignment from Decimal to Integer". The value is now
  coerced, truncating fractional values toward zero as sfapex does.
- **Deleting your own record no longer fails with
  `INSUFFICIENT_ACCESS_OR_READONLY`.** The `delete` keyword enforced
  object-level CRUD on every statement, but bare DML below API 67 runs in
  system mode, where object permissions are not enforced and deletes are
  governed by record-level sharing. The check now only rejects objects that
  never support delete.
- **`aer test` shows what it is doing during a long startup.** Startups that
  took a long time on large workspaces printed nothing. A heartbeat now reports
  the current phase on stderr, with done/total counts for parsed source files,
  type-checked classes, resolved classes, and loaded classes. It prints only
  when nothing else has, so verbose runs and warnings are never interleaved
  with it, and is skipped under `--quiet` and `--debug`.
- **Startup and permission checks are substantially faster.** A warm start over
  a large org schema spends less time preparing the schema.
  Field and object permission checks no longer issue a `FieldPermissions` or
  `ObjectPermissions` query on every `isAccessible`/`isUpdateable` call,
  cutting a trigger-heavy test class run times.
- **ConnectApi topics read and write storage.** `createTopic`, `getTopics`,
  `deleteTopic`, `assignTopic`, `assignTopicByName`, `unassignTopic`,
  `mergeTopics`, and `reassignTopicsByName` returned values but touched no
  storage, and the mutations reported a missing resource. They now work against
  `Topic` and `TopicAssignment` rows: assigning stores an assignment naming the
  record, its type and its key prefix; assigning the same topic twice stores
  one; the by-name form creates the topic when none of that name exists,
  comparing without regard to case; and `getTopics` lists the stored topics or
  a record's topics. Merging assigns the target wherever a merged topic is
  assigned, and reassigning by name replaces the topics a record carries.
- **Following and subscriptions are backed by `EntitySubscription`.**
  `ConnectApi.ChatterUsers.follow`, `getFollowings`, and `getFollowers`,
  `ConnectApi.Chatter.getSubscription`, `deleteSubscription`, and
  `getFollowers`, and `ConnectApi.ChatterGroups.follow` and `getFollowings` now
  read and write real rows. Following the same record twice reports the
  subscription already there rather than storing a second, a subscription is
  read and deleted by id, and paging overloads slice the result while the total
  keeps counting them all. A user who asks to follow themselves is refused with
  "users cannot subscribe to self". `Chatter.getFollowers` had returned an empty
  page for every record. `EntitySubscription.SubscriberId` now also refers to
  `CollaborationGroup`, which had been refused with
  `FIELD_INTEGRITY_EXCEPTION`.
- **`ConnectApi.UserProfiles.getUserProfile` reads the stored user** rather
  than reporting a missing resource.
- **Profile photos and banner photos are stored for users and groups.**
  `getPhoto`, `setPhoto`, `deletePhoto`, and the banner equivalents on
  `ConnectApi.UserProfiles` and `ConnectApi.ChatterGroups` read and write the
  record's photo columns, so a photo survives a restart against a persistent
  database. The `…WithAttributes` overloads now perform the write from the file
  the input names, and the upload overloads set the photo from content the call
  carries; `ConnectApi.BinaryInput` was registered with no properties, so
  constructing one did not compile at all. A crop region on the input is
  honored, and a refusal names the offending attribute. The file's content is
  decoded rather than sniffed, so a PNG truncated to its signature is refused;
  content carrying no image signature is reported as not a valid image, and
  content that announces a format and then fails to decode is told which
  formats are accepted.
- **Chatter group invitations are stored.**
  `ConnectApi.ChatterGroups.inviteUsers` stores a `CollaborationInvitation` for
  each invited address, against the group, with the running user as the inviter
  and a `Sent` status.
- **Creating an order summary builds the whole graph.** Only the root row was
  created, so the order product and delivery group summaries that hang off it
  did not exist and any query for them came back empty. Each delivery group now
  becomes a delivery group summary and each order product an order product
  summary under it, with inherited fields read from the schema rather than
  listed by hand. An order whose products have no total line amount is refused
  before anything is written, naming each offending product. Behind that, an
  order that has left `Draft` no longer accepts or releases order products and
  refuses to be deleted, and an order product takes its product from its price
  book entry when the insert does not name one.
- **`CartExtension.CartTestUtil.getCart` hydrates delivery groups and cart
  items from their records.** The wrappers were built from an Id and a handful
  of columns, leaving every other getter null, so a calculator validating the
  delivery address or an existing delivery method took its error branch and
  added a `CartValidationOutput` that sfapex does not produce. A delivery
  group now carries its address, recipient, shipping instructions, gift
  details, delivery method, totals, audit fields, `CartDeliveryGroupMethod`
  records, and selected method; a cart item carries its prices, line totals,
  adjustment amounts, weight, lookups, audit fields, `CartTax` records, and
  `CartItemPriceAdjustment` records. A child item nests under its parent rather
  than appearing as a top-level item. `CartItem.TotalWeight`,
  `TotalLineNetAmount`, and `TotalLineGrossAmount` are maintained by the
  platform and are now non-createable and non-updateable.
- **A static product bundle's components traverse back from the parent
  `Product2`.** The parent-to-components subquery failed with SQL "no such
  column" because `Product2`'s child relationship pointed at a `ProductId`
  field that does not exist on `ProductRelatedComponent`, and the names were
  cross-wired: `ParentProductId` is reached through
  `ChildProductRelatedComponents` and `ChildProductId` through
  `ParentProductRelatedComponents`.
- **Metadata file names are percent-decoded.** The Metadata API percent-encodes
  special characters when it writes a full name as a file name, so a profile
  named "My (Custom) Profile" ships as
  `My %28Custom%29 Profile.profile-meta.xml`. The encoded string was stored as
  the record name, so a SOQL query for the real name returned nothing.
- **Public groups load from source metadata.** `groups/*.group-meta.xml` was
  never parsed, so queries against `Group` returned no `Regular`-type rows.
  `Name`, `DeveloperName`, and `DoesIncludeBosses` are read, with
  `DoesIncludeBosses` defaulting to true when omitted, and explicit `.group`
  file arguments work with `aer test`.
- **A product attribute set's items load.**
- **A user-supplied `TaskStatus` standard value set drives `Task.IsClosed`.**
  It updated only the `Task.Status` picklist, so a task with a custom closed
  status like `Canceled` kept `IsClosed` false and appeared in `WHERE IsClosed
  = false` queries.
- **A field named after a SQL keyword can be read and written.** Fields such as
  `Payment.Date` and `PartyConsent.Action` could not be written at all, and
  reading one failed with a raw SQL error, including from a subquery.
  Separately, `AssessmentQuestionResponse`,
  `AssessmentQuestion`, `AssessmentQuestionVersion`, `AssessmentQstnVerChoice2`,
  and `DisclosureDefinitionVersion` join the Health Cloud feature.
- **`Task` has a `RecordTypeId` field, and `RecordTypeId` is hidden on objects
  with no record types.** `Task` carried no `RecordTypeId` while `Account`,
  `Contact`, `Lead`, `Event`, and `Campaign` all did, so a package shipping a
  formula field on `Task` that dereferences `RecordType.Name` failed to load
  with 'relationship "RecordType" not found on Task'. sfapex hides
  `RecordTypeId` entirely on an object with no record types, but a query for it
  died with a raw SQL error instead of a `QueryException`, and `get` returned
  null while `put` silently succeeded.
- **An invalid validation rule is rejected at load.** A rule whose formula or
  error display field references something that does not exist is now rejected
  the way an unresolvable lookup filter reference is, or dropped with a report
  under `--skip-errors`. An unresolvable reference no longer reads as null,
  which had let `ISBLANK` of a missing field evaluate true and fire the rule
  against records it was never meant to match, and a non-boolean rule result is
  an error rather than a firing rule. References inside function arguments are
  namespaced and checked like any other, having previously been skipped.
- **`$RecordType` resolves in validation rule formulas.** The global never
  resolved, so a rule comparing `$RecordType.DeveloperName` silently skipped
  its record-type branch. It now reads the record's `RecordTypeId` and resolves
  the remaining path against the `RecordType` row; a record with no record type
  resolves to the synthetic Master record type. A validation rule
  `DmlException` also records the failing row index, so `getDmlIndex` reports
  the failing record's position in a bulk statement instead of echoing its
  argument.
- **A trigger `addError` `DmlException` reports the failing record's row.** The
  message read "First exception on row 1" for a failure on row 0 of a
  two-record insert, and `getDmlIndex` reported 0 even when the second record
  was the one that failed. Both now carry the failing record's position, for
  single-record and list `insert` and `update`.
- **An untranslatable formula construct fails conversion instead of emitting
  invalid SQL.** A `CASE` formula whose value or result expression had no SQL
  translation silently skipped that `WHEN` pair, emitting
  `CASE <operand> ELSE NULL END`, which SQLite rejects with a syntax error — so
  every query selecting the object failed. The same silent drop existed for
  concatenation operands, `{!field}` merge-field syntax, and the
  `fieldReference.VALUE` grammar. Such a formula now reports the field that
  could not be translated.
- **`Math.min` and `Math.max` return `Integer` and `Long`.** Non-`Decimal`
  arguments were coerced to a float, so the `(Integer, Integer)` and
  `(Long, Long)` overloads returned `Double`, breaking callers that check the
  runtime type, such as `Database.Cursor.fetch`. Two `Integer`s return
  `Integer`, `Integer`/`Long` pairs widen to `Long`, `Decimal` pairs return the
  picked operand preserving its scale.
- **`System.assertEquals` and `System.assertNotEquals` reject a null message.**
- **A builtin instance method's return type is known at compile time.**
  Comparing a `String` to an enum-typed `CartExtension` getter result fails to
  compile on sfapex but only failed at runtime in aer. Builtin instance
  methods beyond a hard-coded set had no known return type until they ran.
- **`ClassName.Member` resolves a nested type over a same-named instance
  field.** When a public instance field or property shared its name with an
  inner enum or class, differing only by case, the member access bound to the
  instance field and expressions like `Outer.InnerEnum.CONSTANT` threw a
  `NullPointerException`. Static fields keep precedence over nested types.
- **A `COUNT()` result assigned to another class's static field unwraps.**
  `Other.total = [SELECT COUNT() …]` stored the raw `AggregateResult` instead
  of the numeric count, unlike the same assignment to a local variable or an
  instance field.
- **A large `Blob` body inserts as `ContentVersion`.** `Blob.valueOf` stores a
  large concatenation result unflattened, which the content-size calculation
  did not recognize, so the insert failed with a spurious
  `REQUIRED_FIELD_MISSING` on `VersionData` whenever the body was 16KB or
  larger. An empty body still fails with `REQUIRED_FIELD_MISSING`, matching
  sfapex.
- **`System.enqueueJob` from trigger code starts a fresh queueable chain.** An
  enqueue from a trigger fired by DML inside an executing queueable is not
  chained onto that queueable: sfapex starts a fresh chain at depth 1, so
  the enqueue is exempt from the test-context chaining `AsyncException` and may
  configure its own explicit depth. It still counts against the
  one-queueable-job-per-queueable-transaction `LimitException`. `AsyncInfo`'s
  queueable-only methods throw "not allowed outside a Queueable of Finalizer
  execution" in trigger code even when the trigger was fired from a running
  queueable.
- **A managed package's `@TestSetup` queries are charged to the package.** The
  CLI class runner ran `@TestSetup` without a limits context, and the fallback
  counters have no namespace segregation, so queries a package ran during setup
  merged into the subscriber baseline every test method inherits.  A package
  seeding twenty queries in setup could fail a subscriber test with "Too many
  SOQL queries: 101".
- **`DataSource.Table.get(name, nameColumn, columns)` defaults its labels.**
  The three-argument overload left `labelSingular`, `labelPlural`, and
  `description` unset; the documented behavior is that all three take the table
  name.
- **`aer package mock` captures protected custom settings.** A protected custom
  setting is hidden from every subscriber-facing metadata surface, but a
  package's global class stubs can still reference it in method signatures, so
  `aer package create` failed on such a mock with unknown-type errors. Missing
  signature types are now retrieved through the Tooling API and confirmed
  protected, and the setting's protected visibility is preserved when the
  package is built, loaded, and unpacked.
- **`aer package mock` fails instead of producing a package that cannot be
  loaded.** It now names the fields the package references but does not contain,
  the sign that the org user running it cannot read them. It also keeps only
  the child relationships reached through the package's own fields, since a
  subscriber lookup added to a packaged object surfaced under an unprefixed
  name that clobbered the package's own relationship. Separately, a saved
  package no longer carries namespaced lookup filter references that belong to
  the merged schema rather than the package.

## v1.2.29 — 2026-08-02

- **ConnectApi Chatter feeds are backed by storage.**
  `ConnectApi.ChatterFeeds.postFeedElement` threw "Resource not found." for
  every call and `getFeedElementsFromFeed` always returned an empty page.
  Posts, comments, and likes now read and write `FeedItem`, `FeedComment`, and
  `FeedLike` rows, so a post is visible through SOQL and through the subject's
  entity feed, and `CommentCount` and `LikeCount` are maintained as sfapex
  maintains them. Posting runs the DML pipeline, so before-save flows and
  before/after triggers see it. `updateFeedElement`, `updateComment`,
  `deleteFeedElement`, and `deleteComment` complete the edit and delete path,
  and deleting a feed element takes its comments and likes with it.
  `FeedItem`'s `FeedComments` and `FeedLikes` child relationships were not
  marked cascade-delete, so a plain DML delete of a post left its comments
  behind. Inside a test, `getFeedElementsFromFeed` and `searchGroups` are still
  answered only from a response registered with the matching `setTest…` method.
- **The feed element representation matches sfapex.** A plain text post
  carries twelve capabilities; ten were missing (`associatedActions`,
  `bookmarks`, `close`, `edit`, `interactions`, `mute`, `readBy`, `status`,
  `topics`, `upDownVote`). A post now defaults to `Visibility=InternalUsers`
  with a header reading "<user> to <org> Only", `postFeedElement`
  honors the input's visibility, `relativeCreatedDate` reads "Just now" on a
  fresh post, and `FeedItem.Status` is `Published`. `createdDate` and
  `modifiedDate` had been null on every feed element. `getBuildVersion` returns
  the API version rather than 1.0, and a ConnectApi object's `toString` renders
  nested values through the Apex formatter instead of producing
  `ConnectApi.X:[…]` with a stray colon.
- **ConnectApi Chatter groups are backed by storage.** `createGroup`,
  `getGroup`, `updateGroup`, `deleteGroup`, `getGroups`, and the batch readers
  work against `CollaborationGroup`, and the membership methods against
  `CollaborationGroupMember`, with `MemberCount` maintained in storage. Group
  records, announcements, membership requests, and group photos are stored too,
  and `getMyChatterSettings` / `updateMyChatterSettings` read and write the
  membership's `NotificationFrequency`. Group names are unique across the org,
  so a plain insert or rename of a `CollaborationGroup` with a duplicate name
  is refused with `DUPLICATE_VALUE` on `Name`. Deleting a group takes its
  memberships and membership requests with it. Throughout, an id belonging to
  another table is rejected as an illegal parameter value while a well-formed
  id with no stored row is reported as not found.
- **Deleting a parent record no longer fails with "FOREIGN KEY constraint
  failed".** Cascade children were deleted after the parent row, so a child
  whose foreign key is not declared `ON DELETE CASCADE` failed the constraint
  before the cascade could run. Children are deleted first now.
- **Catching a ConnectApi exception as `Exception` and calling `getTypeName()`
  no longer panics the VM** with "marked as IsNative but no implementation
  registered". Native implementations resolve through the declaring type's
  extends chain, which covers every exception subclass in every namespace.
- **Flow formulas match the formula engine's null semantics.** Flow formulas
  never throw on null values, and the generated Apex now agrees: arithmetic
  evaluates to null when an operand is null, field references through a
  single-record lookup output get safe navigation, `TEXT(null)` converts to `''`
  so downstream string methods no longer throw, and a blank text value assigned
  to a lookup field stores null rather than raising `StringException`.
- **More flow elements and formula functions convert.** An element or formula
  function the converter did not know left a call to a never-generated method or
  a reference to a never-declared variable, and the run aborted with a type
  error. Custom Error, Collection Filter, Collection Sort, subflow elements, the
  Submit for Approval core action, and Process Builder Wait elements are now
  converted, along with the `TRIM`, `CONTAINS`, and `FIND` functions and `+` on
  text operands. Update Records and Delete Records accept record collection
  variables and query results, not only a single SObject. Action fault
  connectors are honored: a failed action routes to its fault connector with
  `$Flow.FaultMessage` populated.
- **`$Profile`, `$Organization`, and `$Flow.InterviewGuid` resolve in flows.** A
  reference to any of them fell through to a bare identifier or a null literal,
  and the generated handler failed to compile. `$Profile` and `$Organization`
  now resolve like `$UserRole`, and `$Flow.InterviewGuid` is seeded once per
  interview. A global variable's Id renders in its 15-character form where the
  value becomes text, matching Flow, while the reference itself keeps all 18 so
  it stays assignable to a lookup field.
- **A flow reference naming a polymorphic branch reads only that branch.**
  `Owner:Group.Name` reads the owner's name when the owner is a Group and null
  when it is a User; the converter dropped the type specifier, so both branches
  read the same value. The specifier is now a guard on the related record's
  actual type.
- **A Create Records element's output is the new record's Id.** The converter
  named the created SObject after the element, so a flow assigning
  `{!Create_X}` to a lookup field generated an illegal assignment and the
  generated class failed to compile. Behind that, the trigger optimizer batched
  in-loop DML after the loop, leaving the inserted record's Id null for the rest
  of the iteration; an insert now stays inline when a later statement in the
  loop reads its target.
- **Two Get Records elements over the same object no longer collide.** Both
  produced the same local, list temporary, and per-batch cache, which the
  generated class rejects as duplicate declarations; the local takes the
  element's name now. An element two scheduled paths converge on was also
  emitted once per path, duplicating its declarations.
- **Methods can be declared in a trigger body.** sfapex compiles a trigger
  body like an anonymous block — methods declared alongside statements are
  static whether or not the keyword is written, and the body's top-level
  variables are shared with them. aer rejected such triggers with "unsupported
  trigger member declaration", and because the parse produced errors the files
  were re-parsed on every run.
- **The `Id` field is accepted as an upsert external ID.** `Id` is a standard
  indexed field on every object, but the type checker rejected it, and the
  `upsert` statement form failed at runtime with `MISSING_ARGUMENT` because the
  reference reached the VM as authored (`Account.Id`). The `Object.Fields.Field`
  spelling and the two-argument overload are validated now as well, and the
  `MISSING_ARGUMENT` message for an empty external ID value reads
  "<Field> not specified" with no field names, matching sfapex.
- **`System.Location.latitude` and `.longitude` can be read as fields.** Only
  `getLatitude()` and `getLongitude()` worked; reading `loc.latitude` raised
  "invalid field access target".
- **A double implicitly converted to `Decimal` keeps its rendering.** A JSON
  numeric deserialized into a Number or Currency field is a runtime Double, and
  Salesforce keeps the double's rendering when it becomes a `Decimal`, so a
  whole number keeps its trailing `.0`. aer dropped it everywhere except the
  explicit `(Decimal)` cast.
- **A `List` custom setting's `Name` is required.** `isNillable()` reported it
  as nillable while DML threw `REQUIRED_FIELD_MISSING`, so describe-driven test
  factories never populated `Name` and their inserts failed. A Hierarchy
  setting's `Name` stays nillable, since its records are keyed by
  `SetupOwnerId`.
- **Person Account behavior is derived from the loaded schema.** Inserting a
  person account through `aer exec` failed with `REQUIRED_FIELD_MISSING` on
  `Name`: only the `test` command enabled the runtime flag, so under `exec` and
  the server no person account record type was assigned and `Account.Name` was
  never derived from the name fields. The schema is now the signal, covering
  `test`, `exec`, `server`, and the pooled VM restore.
- **Ordering by a standard picklist follows the value set rather than the
  alphabet**, as `MIN` and `MAX` already did, with values outside the value set
  breaking the tie on the value itself.
- **Health Cloud, Survey, Omni-Channel, and Workplace Command Center objects are
  modeled.** `--feature HealthCloud` gains the care plan family (`CarePlan`,
  `CarePlanActivity`, `CarePlanDetail`, `CarePlanTemplate` and friends) and the
  assessment objects (`Assessment`, `GoalAssignmentDetail`,
  `ExternalAssessmentDefinition`, `OmniProcess`); `SurveySettings.enableSurvey`
  gains the full Survey family from `Survey` and `SurveyVersion` through
  `SurveyQuestionResponse` and `SurveyEngagementContext`; Omni-Channel gains
  `UserServicePresence`; and a new `WorkplaceCommandCenter` feature models
  `LocationTrustMeasure`.
- **Settings-gated objects auto-enable from a static Apex reference.** Code
  referencing `Territory2`, `AccountTeamMember`, `OpportunityTeamMember`, a
  Survey object, or a Health Cloud object failed type checking with an
  unresolved reference unless the matching settings file was found. A static
  reference now turns the setting on, including through a field token such as
  `CarePlan.CaseId.getDescribe()` where the object never appears in a type
  position.
- **An unrecognized `--feature` value is an error.** `--feature InvalidFeature`
  was silently ignored, and the only symptom was a confusing "Invalid type" from
  the type checker. The value is now rejected at flag parse time with the list
  of valid features, across `exec`, `test`, `server`, and the schema inspect
  commands, and an accepted value is canonicalized so `--feature healthcloud`
  works.
- **Packages carry Visualforce pages and custom tabs.** Subscriber source
  referencing a managed package's page (`Page.ns__Foo`) or a tab in a profile or
  permission set looked like a missing org dependency, because `package mock`
  captured neither. `package mock` now queries `ApexPage` and lists `CustomTab`,
  `package list` gains Visualforce Pages and Custom Tabs sections, and
  `package unpack` writes `pages/<Name>.page` and
  `tabs/<Name>.tab-meta.xml`. A tab whose name is not an SObject API name (a
  Visualforce, Lightning component, or web tab) now takes the package
  namespace.

## v1.2.28 — 2026-07-31

- **User-mode DML no longer rejects records queried with a parent
  relationship.** Updating a record in user mode failed with
  `NoAccessException: No Access to field: Child__c.Parent__r` whenever the
  record had been queried with a relationship field, even when the lookup field
  and both objects were explicitly permitted. A relationship key holds the
  related record the query populated rather than a value the DML writes, and no
  `FieldPermissions` row can grant access to a `__r` pseudo field, so the check
  now skips it; field-level security still applies to the lookup field itself.
- **`SObject.put()` marks only related records as relationship fields.** Every
  field written through `put()` was recorded as a relationship container,
  whatever the value, so a record whose fields were all set that way presented
  an empty write set: `Security.stripInaccessible` removed nothing and
  `Database.update(record, AccessLevel.USER_MODE)` raised nothing, and fields
  the running user has no field-level access to were written. Only an `SObject`
  value is marked now.
- **Permission sets from source and packages report `IsCustom = true`.**
  `PermissionSet.IsCustom` was always false, so a selector using the common
  `WHERE IsCustom = true` filter skipped every permission set deployed from
  source or shipped in a package, and code assigning permission sets through
  such a selector failed. `IsCustom` is now derived at insert: a permission set
  is custom unless the builtin schema seeds it or it belongs to a profile that
  is not custom. A permission set the platform ships also reports
  `Type = Standard` rather than `Regular`.
- **`PermissionSet` subqueries resolve.** `PermissionSet` carried no child
  relationships, so a subquery such as `SELECT (SELECT SobjectType FROM
  ObjectPerms) FROM PermissionSet` failed to resolve the relationship name.
  Seven relationships are now declared: `ObjectPerms`, `FieldPerms`,
  `SetupEntityAccessItems`, `Assignments`, `PermissionSetGroupComponents`,
  `SessionActivations`, and `PermissionSetTabSetting`.
- **`UserInfo.isCurrentUserLicensed` reports loaded packages as licensed.** It
  returned false for every namespace, so a package loaded with `--package`
  looked unlicensed to both the subscriber and the package's own code. It now
  returns true for the namespace of any loaded package and for the VM's default
  namespace, which models a packaging org licensing its own namespace to the
  developer. A namespace with no package and no schema behind it still raises
  `System.TypeException`.
- **The default System Administrator profile grants `PermissionsInstallPackaging`
  and `PermissionsModifyMetadata`.** Both were false on the profile-owned
  permission set, so `UserPermissionAccess` reported them as false too. This
  also resolves an inconsistency in the permission dependency closure:
  `PermissionsAuthorApex` requires `PermissionsModifyMetadata`, which the admin
  profile granted without it.
- **Entity feeds are modeled as projections of `FeedItem`.** An entity feed such
  as `AccountFeed` or `MyObject__Feed` was synthesized as a standalone object
  backed by a table nothing ever wrote to, so a feed query always came back
  empty and a subquery over `FeedComments` failed to compile. Each feed is now
  built from the `FeedItem` field definitions with `ParentId` narrowed to its
  parent type, gaining the `IsRichText`, `RelatedRecordId`, `InsertedById`, and
  `BestCommentId` fields and the `FeedAttachments`, `FeedComments`, `FeedLikes`,
  `FeedSignals`, and `FeedTrackedChanges` child relationships, and posted
  `FeedItem` records are visible through it. Every custom object is listed in
  `FeedItem.ParentId`, so posting to a custom record no longer fails with
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`. `FeedPostId` is now hidden
  after API 21.0 for describe as well as inline and dynamic SOQL, and a bare
  `__Feed` name in a `FROM` clause resolves against the executing namespace.
- **`--skip-errors` drops metadata with missing dependencies.** The flag covered
  parse and type check errors only, so a workspace whose metadata referenced
  something that was not loaded aborted the run outright. Four schema-assembly
  errors now drop the offending metadata instead: a custom field whose
  `referenceTo` names an absent sObject, two lookups on one parent deriving the
  same child relationship name, a field bound to an absent global or standard
  value set, and a permission set group naming an absent permission set.
  Removals cascade: formula fields (including those reaching through a removed
  lookup), rollup summaries, compound components, validation rules, field set
  members, lookup filters, dependent picklist controllers, and field permissions
  go with what they depended on, and everything removed is reported in one
  warning. All four errors still fail the run without the flag.
- **Apex custom adapters for external data sources are supported.** An
  `ExternalDataSource` whose `Type` names an Apex class extending
  `DataSource.Provider` was rejected for having no URL or endpoint; a custom
  adapter supplies its own connection and needs an endpoint only when the
  provider declares `DataSource.Capability.REQUIRE_ENDPOINT`. The overridable
  `DataSource.Provider` and `DataSource.Connection` methods
  (`getCapabilities`, `getConnection`, `query`, `search`, `sync`, `upsertRows`,
  `deleteRows`) are also marked virtual, so overriding them no longer fails with
  "cannot override non-virtual parent method". When a namespace is applied, the
  adapter class reference is qualified with it (`ns.ProviderClass`), which is
  how the platform stores it.
- **Datetimes are stored at whole-second precision, and `SystemModstamp`
  advances on update.** sfapex keeps datetimes only to the whole second,
  including `CreatedDate`, `LastModifiedDate`, and `SystemModstamp`, so rows
  stamped within one second tie under `ORDER BY` and the tie stays in insert
  order. Storage wrote sub-second precision, which broke ordering two ways: a
  row carrying a fraction sorted after its same-second siblings, and querying a
  record and updating it rewrote the field with the shorter value, moving that
  record under a later `ORDER BY`. `SystemModstamp` is also included in the
  `UPDATE` statement now.  Nothing can assign it, so it kept the value it
  received at insert and `ORDER BY SystemModstamp` could not find the most
  recently modified record.
- **Formula fields reject every function sfapex forbids.** Field validation
  rejected `REGEX` alone. `HTMLENCODE`, `PRIORVALUE`, `ISCHANGED`, `ISNEW`, and
  `IMAGEPROXYURL` are equally unusable in a formula field, and are now rejected.
- **`CURRENCYRATE`, `GETSESSIONID`, and `IMAGE` are implemented.** The first two
  failed with an unsupported-function error, and `IMAGE` returned the bare URL
  rather than markup.
- **More formula functions can be filtered and sorted on.** A formula field
  using a function with no SQL translation could not be used in a `WHERE` or
  `ORDER BY` clause.  Translations were added for `TRUNC`, `MOD`, `PI`, `SQRT`,
  `EXP`, `LN`, `LOG`, `SIN`, `COS`, `TAN`, `ASIN`, `ACOS`, `ATAN`, `ATAN2`,
  `INITCAP`, `LPAD`, `RPAD`, `ASCII`, `CHR`, `DAYOFYEAR`, `ISOWEEK`, `ISOYEAR`,
  `DATETIMEVALUE`, `UNIXTIMESTAMP`, `FROMUNIXTIME`, `PICKLISTCOUNT`,
  `FORMATDURATION`, `TIMEVALUE`, `TIMENOW`, `SECOND`, `MILLISECOND`, and
  `DISTANCE` over a Location field.
- **`DATE()` returns null for an out-of-range or null component.**
  `DATE(2024, 13, 1)`, `DATE(2024, 0, 1)`, `DATE(2024, 2, 30)`, and
  `DATE(2024, 1, 0)` are all null rather than rolling over into January 2025,
  December 2023, March 1, and December 31. In generated SQL, a null year, month,
  or day also produced the string `0000-00-00` instead of a null date, so a
  query for a date formula over blank inputs both returned a non-null value and
  failed to match a null filter.
- **`BlankAsZero` zeroes only blank field references.** The setting coerced
  every null it encountered to zero, including nulls returned by functions.
  `YEAR()`, `MONTH()`, and `DAY()` of a blank date correctly return null, so
  `DATE(YEAR(d) + 3, MONTH(d), DAY(d))` over blank inputs built year 3 with
  month 0 and day 0, which rolls back to a date outside the storable range and
  failed the insert with `FIELD_INTEGRITY_EXCEPTION`. A blank numeric field
  still reads as zero; a null returned by a function now propagates.
- **`MOD` by zero returns the dividend.** `MOD(7, 0)` is 7, not null.
- **`INITCAP` capitalizes after any non-alphanumeric character.** It split on
  whitespace and rejoined with a single space, so runs of spaces collapsed and
  `a  b` capitalized to `A b`. Separators are copied through unchanged now, so
  `o'neill-smith` becomes `O'Neill-Smith` while a letter after a digit is left
  alone and `3rd` stays `3rd`. `LPAD` and `RPAD` with a width of zero or less
  yield an empty string instead of failing.
- **Numeric formula fields are rounded to the field's scale in queries.** A
  formula field's value is stored at its scale, so a translated expression
  carrying full precision disagreed with the runtime as soon as a result had
  more digits than the field holds — `LN(100)` read as 4.605170186 against a
  stored 4.6052. Rounding previously applied to Currency only.
- **`TIMENOW()` and time components are available in formulas and flows.**
  `TIMENOW()` returns the current GMT time of day, honoring the mock clock like
  `NOW()`. `HOUR`, `MINUTE`, `SECOND`, and `MILLISECOND` gained runtime
  implementations extracting UTC components, and all of them, along with
  `TIMEVALUE`, are converted by the flow converter.
- **`??` promotes its operands to the wider numeric type.** The result type was
  taken from the left operand alone, so `(nullDecimal ?? 0).longValue()` failed
  at runtime with "method not found: Integer.longValue" and
  `(someInteger ?? 0.0).longValue()` was rejected at compile time. Both sides
  now widen along Apex's implicit numeric chain (Integer to Long to
  Double/Decimal), including through chained coalescing.
- **A blank picklist field argument is typed as `String` in overload
  resolution.** A null value carries no runtime type, so an SObject field
  argument reading as null takes its type from the schema.  Picklist and
  multi-select picklist had no Apex equivalent, so the argument was typed
  `picklist`, matched no parameter, and the call failed with no matching
  constructor found. Both map to `String` now.
- **`SObject.Id` is typed, and unconvertible primitive arguments are rejected.**
  Field access on a value typed as the generic `SObject` base type produced no
  type, so an overload set taking `List<Id>` and `Id` bound the wrong overload
  and its `List<SObject>` return value then failed to assign. Separately, a call
  to a user-defined method was judged only on arity, so an argument whose type
  can never convert to the parameter type was accepted; a `String`, `Boolean`,
  or `Id` argument for a `Decimal` parameter, a `Decimal` for an `Integer`, and
  a `Datetime` for a `Date` now report sfapex's "Method does not exist or
  incorrect signature" error. Numeric widening, `String`/`Id` interchange,
  `Date` to `Datetime`, an `Object` parameter, and null still bind.
- **Enum constants the enum does not declare are rejected at compile time.**
  Constants were validated for builtin enums only; a reference to an undeclared
  constant of an enum declared in source or shipped in a package passed the type
  check and failed at runtime. It now reports "Variable does not exist", the
  message builtin enums already produce.
- **A custom object component file whose path cannot name its object is
  rejected.** A field file placed directly under `objects/`, for instance,
  resolved to a meaningless object name and was silently dropped from a
  reference deployment. The required layout and the intended file are now
  reported.
- **Faster runs with heavy `@TestSetup` data and query volume.** Batch
  `UserRecordAccess` rebuilds share their batch-invariant state instead of
  re-querying per (record, user) pair.
- **A source path that expands to itself no longer re-runs the load.**
  Expanding a source path to its surrounding workspace resolves a package
  directory such as `force-app` back to that same directory, but expansion still
  reported that it had broadened the load set, so a type-check failure triggered
  a retry that re-parsed, re-analyzed, and re-checked the same classes to
  produce the same errors.

## v1.2.27 — 2026-07-29

- **Visible custom tabs are queryable through `TabDefinition`.** Permission set
  `tabSettings` and profile `tabVisibilities` were parsed and discarded, so a
  custom-object tab never appeared in a `TabDefinition` query even when the
  running user was assigned a permission set granting it. Tab visibility now
  becomes `PermissionSetTabSetting` rows — `Visible` maps to `DefaultOn`,
  `Available` to `DefaultOff`, and `None`/`Hidden` grant nothing — and
  `TabDefinition` reports a tab when any of the running user's permission sets
  (profile-owned, directly assigned, or group-expanded) exposes it, so both
  `--assign-perms` and `runAs`-based assignment work. Custom-object tabs report
  the object API name as `SobjectName` and the object's plural label as `Label`.
  Tabs shipped in a managed package are namespaced like object and field
  permissions, and a `.tab` file passed to `aer test` as an explicit argument is
  now parsed the same way the directory walker parses it, so its
  `CustomObject` relationship survives.
- **Inactive picklist values are rejected on restricted picklists.** aer
  accepted any entry in the value set regardless of its `isActive` flag;
  assigning an inactive value to a restricted picklist now fails with
  `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST`, matching Salesforce. Inactive
  values still drive save-time casing normalization, so a case variant of an
  inactive value is rewritten to the value set's casing first — the rejection
  message reports the normalized casing, and on an unrestricted picklist the
  value is stored with the inactive entry's casing. Describe results continue to
  exclude inactive entries.
- **`Database.insertImmediate` publishes standard platform events.**
  `Database.insertImmediate(new OrderSummaryCreatedEvent())` failed with
  "Argument must be of virtual sObject type." even though Salesforce accepts it.
  Standard platform events (those without an `__e` suffix) are now accepted by
  both insert variants: `insertImmediate` publishes them through the event bus,
  while `insertAsync` compiles and then throws `System.TypeException`
  ("Asynchronous DML not allowed on <EventName>") at runtime. Custom `__e`
  events are still rejected at compile time with the virtual-type error, and the
  update and delete variants keep the strict virtual-type requirement.
- **`ProductAttributeSet` metadata is queryable.** `productAttributeSets` files
  in a source tree were walked but never converted to records, so a SOQL query
  against `ProductAttributeSet` returned zero rows. The files are now loaded as
  `ProductAttributeSet` records, and their presence enables the B2B Commerce
  schema on its own — previously the object's table existed only when some class
  in the run referenced the type.

## v1.2.26 — 2026-07-29

- **Insert audit fields are assigned after validation rules evaluate.**
  `CreatedDate`, `CreatedById`, `LastModifiedDate`, `LastModifiedById`, and
  `SystemModstamp` were stamped before custom validation rules ran, so a rule
  such as `NOT(ISBLANK(CreatedDate))` blocked every create. Before-insert
  triggers and insert-time validation rules now see blank audit fields, while
  after-insert triggers, queries, and an update's validation rules see the
  assigned values. Values derived before the save — field defaults,
  auto-populated lookups, the default record type, and the `*State`/`*Country`
  labels derived from `*StateCode`/`*CountryCode` — are still populated before
  the rules evaluate, so a rule checking `ISBLANK(BillingState)` sees the label
  derived from `BillingStateCode`.
- **An Id assigned by a before-insert trigger is discarded instead of failing
  the insert.** An insert failed with "cannot specify Id in an insert call" when
  a before-insert trigger assigned a temporary Id to a `Trigger.new` record.
  sfapex runs the caller-Id check before triggers fire and ignores any Id a
  before-insert trigger sets, generating the persisted Id itself, so the insert
  now succeeds. An Id supplied by the caller is still rejected.
- **Picklist casing is applied when the record is saved, not when the field is
  assigned.** An in-memory SObject assigned `oPeN` now keeps `oPeN`, while the
  record handed to triggers and to storage reads `Open`, matching sfapex.
  Normalization also covers standard and unrestricted picklists. Multi-select
  picklists are stored in picklist-entry order rather than the order the
  selections were given, with selections outside the value set appended in the
  order supplied — inserting `'Phone;Email'` into a field whose entries are
  Email then Phone stores `'Email;Phone'`.
- **Assertions compare with `equals()` semantics rather than Apex `==`.**
  Strings differing only in case are no longer equal, including Strings nested
  in Lists, Sets, and Maps, and `System.assertEquals` no longer splits
  multi-select picklist field arguments on `;` to compare them as sets. Every
  assertion failure message now uses the sfapex wording, starting with
  "Assertion Failed", and `System.assertNotEquals` honors its message argument,
  which it had ignored. Two divergences the case-insensitive comparison had been
  hiding are also fixed: `Schema.FieldSet.getName()` returned a lowercased name,
  and builtin enums whose constants are normalized to upper case reported those
  constants from `name()`. `Metadata.DeployStatus` gets display names and
  sfapex's `values()` order.
- **Typed JSON deserialization of temporal values throws sfapex's
  messages.** `JSON.deserialize` into `Date`, `Datetime`, and `Time` targets
  throws `JSONException` with the Joda-style parse errors sfapex produces,
  including the document location of the failing member, and SObject fields
  throw the Jackson-style "Cannot deserialize instance of ..." errors. A JSON
  number in a `Date` position reads as a year, truncated ISO values default
  their missing components, and out-of-range SObject `Datetime` components roll
  over instead of throwing.
- **Querying `UserPermissionAccess` returns the running user's effective
  permissions.** One row describing the running user is rebuilt before each
  query against the object, so `WHERE` clauses, `COUNT()`, and field selection
  work normally. Every boolean `Permissions*` field aggregates across the user's
  permission sets and Profile.
- **Every `PermissionSetGroup` gets its companion `PermissionSet`.** sfapex
  exposes a generated permission set for each group, carrying the group's
  developer name and label, `Type = 'Group'`, and `PermissionSetGroupId`
  pointing back at the group. It is created with the group, deployed from
  source or inserted from Apex, and deleted with it, so code that queries
  `PermissionSet` by a group's developer name now finds a row.
  `PermissionSet.Type`, which aer left null on every permission set, is now
  derived: `Group` for a group's companion, `Profile` for a profile's permission
  set, `Session` for one that requires session activation, and `Regular`
  otherwise.
- **Permission set groups load with their components and their source status.**
  A group's `<permissionSets>` members are parsed at load and
  `PermissionSetGroupComponent` rows synthesized, so assigning a group grants
  the object and field permissions its component permission sets contribute and
  `Test.calculatePermissionSetGroup` has something to aggregate. Members that
  reference package permission sets by their `Namespace__Name` form now resolve
  instead of failing startup with "references unknown permission set". A group's
  `Status` comes from its source `<status>` element, defaulting to `Outdated`
  when none is declared; a group with no components loads `Updated`, since there
  is nothing to aggregate.
- **Overload resolution uses the declared type of a null argument.** A null read
  through a field or property carried no type, so every overload tied and the
  first declared constructor won. `new Target(wrapper.recordId)` with a null
  `Id` property now picks the `(Id)` overload rather than an `(Account)` one,
  matching how Salesforce selects from the argument's static type.
- **A list custom setting's `getInstance(String)` returns null for a null or
  blank name.** It previously selected an arbitrary record, so code looking up
  a setting by a nullable name silently received an unrelated configuration
  record, or a non-null empty instance when the table held no records.
- **Delivered platform events carry `CreatedById` and `CreatedDate`.** A
  subscriber trigger reading either field on an event published with
  `EventBus.publish` saw null, losing the identity of the publishing user. Both
  are now stamped on the delivered event and agree with the stored row:
  `CreatedById` is the running user and `CreatedDate` is the publish time at
  second precision. As with `ReplayId`, the publisher's own reference keeps them
  unset.
- **A SOSL `RETURNING` clause naming the same type twice produces one result
  group.** `RETURNING Account(Id), Account(Id)` returned one group per clause
  (`[[], []]`); Salesforce returns one group per distinct SObject type, for both
  `Search.query()` and inline `[FIND ...]` literals.
- **`BatchApexWorker` jobs report `LastProcessedOffset`.** A completed worker
  `AsyncApexJob` now reports the number of records its scope processed. The
  record is created with `-1`, which stays queryable when `execute()` throws,
  and is updated to the processed-record count when the scope completes. Worker
  records exist only for `QueryLocator`-based batches; an iterable-based batch
  runs `execute()` with no worker record and a null
  `BatchableContext.getChildJobId()`. The parent `BatchApex` job keeps a null
  `LastProcessedOffset`.
- **A legacy named credential's `<endpoint>` is loaded from its metadata.** A
  credential declaring `<endpoint>` directly, rather than a `Url` entry in
  `namedCredentialParameters`, was stored with an empty endpoint and queried
  back as null, and its principal type, protocol, and callout status were
  dropped. A `SecuredEndpoint` credential keeps its URL in a `Url` parameter and
  Salesforce leaves `Endpoint` null for that shape, so a `Url` parameter no
  longer populates `Endpoint`; `callout:` references still resolve. External
  credential metadata that a deploy would refuse is now rejected at load: a
  `Basic`, `Custom`, or `Jwt` credential may not carry `AuthParameter` entries.
- **`SObjectType.newSObject(recordTypeId, true)` populates the right fields for
  `User`.** The blanket heuristic defaulted every checkbox to false and applied
  all configured picklist and locale defaults, which is correct for objects like
  `Contact`, `Account`, and `Task` but wrong for `User`: sfapex populates
  only a small subset, with `IsActive` defaulting to true, and applies
  none of the configured picklist or locale defaults. In a multi-currency org,
  the currency fields are populated with the org default currency.
- **`DescribeSObjectResult.getLabelPlural()` is correct for a standard object
  extended from source.** An SFDX source directory that adds only a custom field
  to a standard object carries no `object-meta.xml`, and the schema merge
  overwrote the builtin object's label and plural label with the empty imported
  defaults, so the plural label came back as the singular. The merge now keeps
  the existing values when the imported ones are empty or merely the object
  name. Every builtin and optional-feature object declares its plural label on
  its own definition.
- **`ProductRelatedComponent` inserts are validated and `Name` is
  auto-numbered.** The parent `Product2` must be a bundle, set, or base product;
  a parent with no `Type` is rejected with `INVALID_INPUT` before any
  required-field check. When the parent is a static bundle, `IsDefaultComponent`
  must be true or the insert fails with `INVALID_INPUT` on that field. `Name` is
  a `PRC-000000000` auto-number so inserts succeed without one, and
  `ParentProductRole` and `ChildProductRole` are non-creatable and
  non-updateable, so assigning them is a compile-time "Field is not writeable"
  error.
- **`CartExtension.CartTestUtil.createCart()` exposes the `CartItem` it
  inserts.** `cart.getCartItems()` came back empty, so calculators that iterate
  cart items saw nothing; the returned cart now carries a `CartItem` (name 'My
  Cart Item', type Product) for the row it inserts. Two related defects in the
  parent/child model are fixed: child items were eagerly flattened into the
  cart's top-level item list so `getCartItems()` counted them, and
  `setParentCartItem` appended the child to the parent's `childCartItems` so
  `getCartItems(true)` included a child that was only parented. Child membership
  now comes from `getChildCartItems().add(...)`, and both `getCartItems()`
  overloads return top-level items only for an item that is parented but not
  added to any collection.
- **License management moved to `portal.aertest.com`.** The license management
  URL in the CLI, the license action hints, and the extension's
  subscription-management prompts changed from `kingdom.octoberswimmer.com`.

## v1.2.25 — 2026-07-24

- **Records on objects with row-level sharing get their implicit owner share
  row.** Inserting a record on an object whose org-wide default calculates
  sharing (Private or Public Read Only) now creates the share row sfapex
  maintains for the record owner: `RowCause` `Owner` with `UserOrGroupId` set to
  the record's `OwnerId`. The row moves to the new owner when ownership is
  transferred and is removed with the record. Objects whose default is Public
  Read/Write or Controlled by Parent do not get an owner row. Merging two
  records that each carry an owner share no longer fails with a share
  unique-constraint violation; the surviving record keeps its own owner row.
- **Changing `OwnerId` to a user without read access fails with
  `TRANSFER_REQUIRES_READ`.** An update that transfers a record to a user who
  cannot read the object now fails with that status code and the message "The new
  owner must have read permission". A nonexistent new owner still surfaces
  `INVALID_CROSS_REFERENCE_KEY`.
- **`System.hashCode(x)` returns the same value as `x.hashCode()`.**
  `System.hashCode` used a generic algorithm that diverged from the per-type
  `hashCode()` methods: `System.hashCode('aaaaaaa')` returned `88957452289`
  instead of `-1236860927` because the accumulator was not wrapped to 32 bits,
  and `Long`, `Double`, `Date`, and `Datetime` used entirely different
  algorithms than their own `hashCode()` builtins. Both paths now share one
  implementation per type, so `System.hashCode(x) == x.hashCode()` holds and the
  result is an `Integer`. `Integer`, `Decimal`, `Boolean`, and `Id` already
  agreed and are unchanged.
- **`System.Url` accessors match `java.net.URL`/`URI` for opaque URIs and absent
  components.** `getQuery()` and `getRef()` now return null, rather than an empty
  string, when the spec has no query or fragment. Opaque URIs whose
  scheme-specific part does not begin with a slash (`mailto:`, `tel:`, `data:,x`,
  `urn:`, `file:relative`) report a null path and return the whole
  scheme-specific part from `getFile()`, with empty host and authority;
  hierarchical URLs keep the escaped path and append the query to the file.
  A bare `scheme:` with no scheme-specific part is rejected with
  `System.StringException` "Expected scheme-specific part at index N: <spec>".
  `getProtocol()` and `toExternalForm()`/`toString()` preserve the authored case
  and percent-encoding instead of lowercasing the scheme and normalizing the
  spec.
- **Omni-Channel standard objects are modeled.** A relationship query whose
  lookup targeted `ServiceChannel` failed at runtime with "no such table:
  ServiceChannel". `ServiceChannel`, `QueueRoutingConfig`, `AgentWork`,
  `PendingServiceRouting`, `ServiceChannelStatus`, and `ServicePresenceStatus`
  are now available, enabled by `OmniChannelSettings.enableOmniChannel` and
  auto-enabled when Apex references one of them, the same way Person Accounts is
  detected. `AgentWork` and `PendingServiceRouting` carry `CurrencyIsoCode` in
  multi-currency orgs.
- **A custom lookup pointing at a missing object is reported at load time.** A
  custom field whose `referenceTo` names an object that is not part of the
  schema is now reported when metadata loads in `test`, `exec`, and `server`,
  instead of surfacing later as a SQL error during a relationship query.
- **Dynamic SOQL reports an unknown relationship with the sfapex message.**
  Querying a relationship that does not exist now fails with "Didn't understand
  relationship 'X' in field path...", and the relationship name keeps its
  original casing in the message.

## v1.2.24 — 2026-07-24

- **Content SObject describe metadata matches sfapex.** The
  `ContentDocumentLink`, `ContentDocument`, and `ContentVersion` describe
  surfaces were corrected. `ContentDocumentLink.ContentDocumentId` and
  `LinkedEntityId` are now non-nillable, non-updateable, and required,
  `LinkedEntityId.getRelationshipOrder()` returns null (it is a polymorphic
  lookup, not master-detail), `ShareType` and `Visibility` are restricted
  picklists with their full labels, and the `CreatedById`, `CreatedDate`,
  `LastModifiedById`, and `LastModifiedDate` fields the object does not have
  are dropped. Related Content objects get the matching restricted-picklist,
  updateable, and required corrections.
- **`ContentVersion.Title` is derived from `PathOnClient` when omitted on
  insert.** Inserting a `ContentVersion` with only `PathOnClient` and
  `VersionData` failed with `REQUIRED_FIELD_MISSING: [Title]`. sfapex
  populates `Title` from the file name, so the title is now derived from the
  last `PathOnClient` segment with its extension removed (`reports/MyReport.csv`
  yields `MyReport`); an explicit `Title` is left untouched.
- **`DescribeFieldResult.getRelationshipOrder()` reports order for standard
  master-detail fields.** It returned null for every standard master-detail
  field; it now returns `0` for a primary master-detail field and `1` for the
  secondary field on a junction object, and null for plain and polymorphic
  lookups (`OwnerId`, `CreatedById`, `LinkedEntityId`).
- **`OrderSummary.OrderedDate` and other feature-gated standard fields describe
  with their real type.** A retrieved standard-field stub with no `<type>` on a
  feature-gated object such as `OrderSummary` was left unknown-typed, so
  `OrderSummary.OrderedDate` described as `STRING` and `DAY_ONLY(OrderedDate)`
  was rejected with "only datetime fields support: DAY_ONLY". Such stubs are now
  replaced with the builtin field definition when the feature schema merges.
- **Flow formula `DATETIMEVALUE` and merge-field string conversion are fixed.**
  A record-triggered flow failed with "Illegal assignment from String to
  Datetime" because `DATETIMEVALUE` of a text expression converted to a bare
  `String`; it now yields a `Datetime`. Embedded `{!merge fields}` in
  record-create and record-update string assignments were emitted verbatim and
  never evaluated; they are now expanded and resolved. `LPAD` and `RPAD` are now
  supported in flow formulas.
- **Fields declared inline in a source-format `object-meta.xml` are imported.**
  Only decomposed `fields/*.field-meta.xml` files were read, so a `<fields>`
  element authored inline in an `object-meta.xml` was dropped, which in turn
  left the object without `CurrencyIsoCode` under MultiCurrency and failed
  dynamic SOQL with "No such column 'CurrencyIsoCode'". Inline fields are now
  imported, with decomposed entries taking precedence.
- **Custom labels with undeclared HTML entities load.** A `.labels` file
  containing an entity such as `&nbsp;` was rejected in full by the strict XML
  decoder, dropping every label in it and surfacing far away as unresolved
  `System.Label` references. Labels now parse through a tolerant parser that
  keeps bare ampersands and undeclared entities as literal text, and a labels
  parse failure is now a hard error instead of a silently swallowed warning.
- **An instance call resolves to an inherited instance method over a static
  method of the same signature.** A child class declaring a static method with
  the same signature as an inherited instance method dispatched to the static
  method, producing infinite recursion for a static convenience wrapper that
  called the inherited method on a fresh instance. A static method never shadows
  an inherited instance method, so the instance method is now invoked.
- **Feature auto-detection only fires on real SObject fields.** The
  MultiCurrency, PersonAccounts, and StateAndCountryPicklist auto-detectors
  matched their standard field names (`CurrencyIsoCode`, `IsPersonAccount`, the
  `*StateCode`/`*CountryCode` pattern) against any member with that name, so an
  ordinary Apex class with a `String CurrencyIsoCode` member wrongly enabled
  MultiCurrency and made `UserInfo.isMultiCurrencyOrganization()` return true.
  Detection now counts a match only when the target resolves to an SObject.
- **ConnectApi output representations inherit `success` and `errors`.** Order
  Management output representations such as `OrderSummaryOutputRepresentation`
  inherit `success` and `errors` from the abstract
  `ConnectApi.BaseOutputRepresentation`, but the flat stubs omitted them, so
  field access, value equality, and `createOrderSummary` did not expose them.
  Inherited fields now resolve at runtime and participate in `equals`,
  `hashCode`, and `toString`. `ConnectApi.UserProfiles.getPhoto` now returns the
  running user's photo for an existing user, throwing `NotFoundException` only
  when no matching `User` exists.
- **Auto-generated `User.CommunityNickname` is truncated to the field length.**
  Inserting a `User` without a `CommunityNickname` could auto-generate a
  nickname longer than 40 characters and fail with `STRING_TOO_LONG`. The
  auto-generated value is now truncated to the field length; an explicitly
  supplied value still fails validation when too long.
- **Two-argument `Type.forName` accepts an already-qualified class name.** In a
  namespaced org, `Class.class.getName()` returns `ns.Outer`, and Salesforce
  resolves `Type.forName(ns, 'ns.Outer')`; aer prepended the namespace
  unconditionally, producing an unresolvable `ns.ns.Outer` lookup and returning
  null. The class name is now used as-is when it already begins with the given
  namespace.
- **`Id.valueOf(String, Boolean)` restore-casing overload is supported.** The
  two-argument overload restores the canonical casing of an 18-character id
  from its checksum suffix when `restoreCasing` is true (a 15-character id
  throws `StringException`), and both the one-argument and
  `restoreCasing=false` forms now validate that an 18-character id carries the
  correct checksum suffix, throwing `StringException "Invalid id: ..."` on
  a mismatch.
- **`WebCart` and `CartItem` summary totals are maintained as platform
  roll-ups.** A freshly inserted `WebCart` returned null for `GrandTotalAmount`,
  `TotalAmount`, `TotalProductAmount`, and the other summary fields, so code like
  `Math.roundToLong(cart.GrandTotalAmount * 100)` threw a null pointer
  exception. A fresh cart now reads 0 for every total and count, and the
  summaries roll up from `CartItem`, `CartTax`, `CartItemPriceAdjustment`,
  `WebCartAdjustmentGroup`, and `CartValidationOutput` children sfapex does;
  none of the fields is writeable.
- **A class that extends its own inner class no longer hangs on method
  resolution.** `public class Outer extends Outer.AbstractType` sent method
  resolution for any method not declared in user code (such as the implicit
  `clone()`) into an infinite loop until the recursion guard tripped. Resolution
  now falls through to the default handlers instead.
- **`CartExtension.CartTestUtil.createCart` persists its records.** `createCart`
  built only an in-memory cart with a synthetic id, so it was invisible to SOQL
  and unusable as a lookup target; a `ProcessException` insert referencing
  `cart.getId()` failed the foreign-key check. It now inserts the record set
  sfapex creates (Account, Contact, WebStore, WebCart, CartDeliveryGroup, and
  CartItem), so the records are queryable and referenceable.
  `ProcessException.AttachedToId` now accepts every custom object (including
  custom settings) as a reference target.
- **Generic and array class-literal type names match sfapex.**
  `Map<Id, Id>.class` stringified as `"Map<Id, Id>"` from `toString()`/`getName()`
  while `Type.forName` and `StubProvider` paramTypes produced `"Map<Id,Id>"`, so
  the two spellings were unequal within a run and broke name-based stub matching
  in mocking frameworks. Class-literal names are now canonicalized everywhere:
  `Account[].class` yields `"List<Account>"` and generic parameter lists drop the
  space after commas. Chaining a plain `.` off a generic or array class literal
  (`Map<Id,Id>.class.toString()`) is now rejected as the compile error it is on
  sfapex.
- **`String.replace` with an empty target and `Map.keySet()` mutation match
  sfapex.** `String.replace('', repl)` now inserts the replacement between
  every character and at both ends instead of returning the string unchanged. A
  `Set` returned by `Map.keySet()` is now a read-only view: `add()` and a
  non-empty `addAll()` throw `System.FinalException: Collection is read-only`,
  an empty `addAll()` is a no-op, and removals still mutate the backing map.

## v1.2.23 — 2026-07-22

- **Record-triggered flow Get Records lookups bulkify for non-Id keys, custom
  lookups, and formulas.** A Get Records filtered by a record-dependent value
  ran one SOQL query per record unless the filter bound a field that looked
  like an Id: custom lookup (`__c`) fields, text and other non-Id fields, and
  flow-formula binds each disqualified the query, so a bulk insert of 200
  records threw `LimitException` ("Too many SOQL queries: 101"). All of these
  shapes now run one query per batch. A Get Records filtered by a per-record
  formula also no longer fails at runtime with "undefined bind variable", and
  fields referenced only from assignments, record creates, formula expressions,
  or text templates are now included in the generated query instead of throwing
  `SObjectException` when read.
- **Flow email alerts send through the alert's actual template.** An email
  alert action resolved its template at conversion time, guessing a template
  name when the lookup missed, and sent anyway when resolution failed, a
  bodyless send that failed the triggering DML with `REQUIRED_FIELD_MISSING`.
  The alert and its template now resolve at send time, a missing alert or
  template throws an `EmailException` naming it, and alert sends no longer
  count against `Limits.getEmailInvocations()`.
- **Flow deletes of null collections fault the way Salesforce does.** A Delete
  Records element whose input resolved to a null collection (an empty Get
  Records result) failed with the internal error "addAll() argument must be a
  List or Set, got null" in bulk runs. The save now fails with a
  `CANNOT_EXECUTE_FLOW_TRIGGER` `DmlException` that names the flow label and
  carries the fault detail "No records in Salesforce match your delete
  criteria.".
- **`SUBSTITUTE`, `DATEVALUE`, and old-variable `PRIORVALUE` convert in flow
  formulas.** A flow formula calling `SUBSTITUTE` or `DATEVALUE` failed to
  convert, so the raw formula text leaked into the generated Apex, assigning
  the literal formula string instead of the evaluated value. A Process Builder
  rule formula written against the old-record variable, such as
  `PRIORVALUE({!myVariable_old.Field__c})`, failed to convert and the process
  was silently skipped. All three now convert, and `PRIORVALUE` returns the
  current value while a record is being created.
- **Process Builder old-record references no longer fail on insert.** A
  process referencing its old-record variable threw a `NullPointerException`
  on every insert, even when the decision guarded with an `IsNull` check.
  The old-record variable now binds to null on insert, so the guard
  short-circuits and inserts proceed (reference-verified).
- **Process Builder flow invocations convert.** An action call with
  `actionType="flow"`, how Process Builder invokes a flow, aborted the whole
  flow's conversion with a "requires manual implementation" warning. It now
  converts to a subflow launch through `Flow.Interview`, passing the action's
  input parameters and assigning its output parameters.
- **Datetime values assigned to Date targets in flows convert implicitly.**
  Assigning a datetime value such as `$Flow.CurrentDateTime` to a Date
  variable or Date field aborted the run with "Illegal assignment from
  Datetime to Date". The Flow runtime's implicit conversion is now applied,
  so the assignment truncates to the date.
- **Tag objects are supported.** `TagDefinition`, the standard tag objects
  (`AccountTag`, `ContactTag`, …), and a `__Tag` companion for each custom
  object are registered when `SearchSettings` enables personal or public
  tagging, or automatically when Apex references a tag entity. Each taggable
  object gains a `Tags` child relationship.
- **Duplicate-matching engine queries no longer consume the SOQL query
  limit.** `Datacloud.FindDuplicates` runs the duplicate-matching engine, not
  SOQL, so it does not count toward `Limits.getQueries()` in Salesforce. aer
  counted each internal candidate scan, so per-record duplicate checks in a
  loop threw "Too many SOQL queries: 101" on bulk operations that succeed in a
  real org. The engine's internal queries are now excluded.
- **Namespace qualifiers written with trailing double underscores are
  accepted.** sfapex treats `pkg__.PkgApi` and `pkg__.Log.Logger` as
  equivalent to `pkg.PkgApi` and `pkg.Log.Logger`; aer rejected the `ns__.`
  spelling. It is now accepted in every type and expression position, and in
  single-argument `Type.forName`. The two-argument form `Type.forName('ns__',
  name)` returns null, matching sfapex.
- **Field describe metadata matches sfapex for length, nillability, and
  reference targets.** `DescribeFieldResult` reported a 255-character length
  for every field type; now only text-like fields report a length, id and
  reference fields report 18, and boolean, numeric, date, datetime, time, and
  base64 fields report zero. `isNillable()` applies the same rule as
  `FieldDefinition` (boolean and standard system fields are never nillable),
  `getDefaultValue()` returns false for booleans without an explicit default,
  base64 fields report the `BASE64BINARY` SOAP type and are no longer
  groupable or sortable, and integer fields report zero precision.
  `getReferenceTo()` and `isNamePointing()` now report lookup targets aer does
  not store against (for example `Attachment.OwnerId` reports `Calendar` and
  `User`). Attachment field metadata is updated to the org-verified shape.
- **Compound `Name` fields describe as not calculated and not nillable.**
  aer derives `Contact.Name`, `Lead.Name`, and `User.Name` internally, and
  that leaked into describe results: `isCalculated()` returned true,
  `getCalculatedFormula()` returned an internal formula, and `isNillable()`
  returned true. All three now match sfapex.
- **Share objects appear in their parent's child relationships.** The
  describe of a sharing-enabled custom object omitted the `Shares` child
  relationship, so `getChildRelationships()` had no entry for `Foo__Share`
  even though the share object existed. The relationship is now registered
  wherever a share object is synthesized.
- **`Case.CaseMilestones` subqueries resolve.** A child-relationship subquery
  like `(SELECT Id FROM CaseMilestones)` failed type-check with
  "'CaseMilestones' is not a valid child relationship of 'Case'" even though
  direct `CaseMilestone` queries worked. The standard relationship is now
  registered.
- **`ProductCategoryProduct` inserts derive `ProductToCategory` and
  `CatalogId`.** Inserting with only `ProductCategoryId` and `ProductId`
  failed with `REQUIRED_FIELD_MISSING` for `ProductToCategory`, but the
  platform derives that field. Both platform-managed fields are now populated
  on insert and rejected as caller-supplied values.
- **Subscriber parent relationships resolve in child subqueries from package
  code.** Package code running a subquery that traverses a subscriber-authored
  parent relationship, such as `(SELECT Entry__r.Note__c FROM Receipts__r)`,
  failed with "field not found" because the executing namespace was applied
  unconditionally to the derived foreign-key field. Subscriber relationships
  reached from package code now resolve.
- **Activity formulas referencing sibling-only fields evaluate as blank.**
  Activity custom formula fields exist on both Task and Event, but may
  reference standard fields present on only one, such as Task's
  `CallDurationInSeconds`. Salesforce evaluates such a reference as blank on
  the other object; aer failed with "field 'CallDurationInSeconds' not found"
  when computing the formula on Event. The reference now evaluates as the
  typed blank.

## v1.2.22 — 2026-07-21

- **`Datacloud.FindDuplicates` finds matching records through matching rules.**
  `findDuplicates()` and `findDuplicatesByIds()` returned the per-rule result
  skeleton but never ran any matching, so every `MatchResult` reported zero
  match records. Each duplicate rule's matching rules are now evaluated against
  the stored records: custom matching rules load from `MatchingRule` metadata
  alongside the existing `DuplicateRule` loading, and the standard Account,
  Contact, and Lead matching rules are built in. Values compare normalized,
  blank values match only when the rule item sets `MatchBlanks`, item
  results combine through the rule's boolean filter, and single-hop parent
  paths such as the Contact rule's `Account.Name` resolve. Fuzzy matching is
  not yet implemented.
- **`Account.OrderSummaries` and `ConnectApi.OrderSummaryCreation` are
  supported.** Querying the `Account.OrderSummaries` child relationship failed
  with "Didn't understand relationship 'OrderSummaries'"; it now resolves in
  inline subqueries, dynamic SOQL, and `getChildRelationships()`.
  `ConnectApi.OrderSummaryCreation.createOrderSummary` threw "method not
  found"; it now validates the order Id and creates the `OrderSummary` from the
  original Order, and throws the standard `UnsupportedOperationException` in
  data-siloed tests, matching sfapex. `OrderSummary.OriginalOrderId` is
  non-writeable, so assigning it is rejected at compile time.
- **`Database.convertLead` returns error results when `allOrNone` is false.**
  The `allOrNone` argument was ignored, so every row-level validation failure
  (invalid `convertedStatus`, missing `leadId`, missing `convertedStatus`,
  `contactId` without `accountId`) threw a `DmlException`. With `allOrNone`
  false, a failing row now yields a `Database.LeadConvertResult` with
  `isSuccess()` false and a populated `Database.Error`, and the remaining rows
  still convert. With `allOrNone` true, the exception message now reports the
  failing row's actual index instead of row 0.
- **Person Account inserts fall back to the org default record type.**
  Inserting an Account with person fields set and no explicit `RecordTypeId`
  failed with `REQUIRED_FIELD_MISSING` on `Name` unless the running user's
  profile named a default person account record type. The org default person
  account record type is now used as a fallback, matching sfapex's
  auto-assignment, so the insert succeeds and `Name` derives from
  `FirstName`/`LastName`. Non-string person fields (for example
  `PersonBirthdate` alone) now mark an insert as a person account, and
  `IsPersonAccount` reads correctly on a queried Account whose query selected
  neither `PersonContactId` nor `RecordTypeId`.
- **Flow conversions handle null values the way the Flow runtime does.**
  Decision conditions using Starts With, Ends With, or Contains evaluated
  against a null left operand threw a `NullPointerException`; they now
  evaluate to false. An Assignment element that sets a field on a
  still-null record or Apex-type variable implicitly creates the value
  instead of null-pointering. Flows whose only Update Records element targets
  a variable or filter criteria no longer fail on the handler-class path.
- **`$UserRole` and `$Label` flow references are supported.** `$UserRole.Id`
  converts to `UserInfo.getUserRoleId()`, and other `$UserRole` fields resolve
  through the running user's role, yielding null for users without a role.
  `$Label.<name>` references convert to `System.Label.<name>`; previously
  generated flow classes failed type checking with "Variable does not exist:
  $Label".
- **Constant-filter flow lookups are bulkified.** A Get Records element with
  only constant filters ran its query once per record in a trigger batch,
  exceeding the query limit on large batches. Such lookups now run once per
  batch.
- **`Flow.Interview` version selection follows the Manage Flow permission.** A
  user with the permission, including test-context administrators, runs the
  latest version of a flow started from Apex even when it is Draft or Obsolete.
  A user without it gets a `System.FlowException` whose message is the
  lowercased flow name. Record-triggered automation still runs only Active
  versions.
- **Dangling lookup values raise the sfapex error.** Setting a lookup to a
  nonexistent Id surfaced an internal foreign-key constraint error listing the
  statement's id values. `OwnerId` now raises `INVALID_CROSS_REFERENCE_KEY`
  with "invalid cross reference id", and any other lookup raises
  `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY` with the 15-character form of
  the dangling id, matching sfapex.
- **Deleted rows are excluded from custom setting `getValues`.** A List custom
  setting row deleted in the same transaction was still returned by
  `getValues(name)` with its stale field values. It now returns null once the
  row is deleted, matching sfapex, for both hierarchy and list settings.
- **`Crypto.sign` accepts RSA keys smaller than 1024 bits.** Signing with a
  512-bit key threw "crypto/rsa: 512-bit keys are insecure". sfapex imposes
  no minimum RSA key size, so the same key now signs successfully.
- **`ProcessException` inserts no longer require `StatusCategory`.** The field
  was marked required even though the platform derives it and rejects writes,
  so inserts failed with `REQUIRED_FIELD_MISSING`. It is now read-only and
  derived from `Status` on insert:  New and Triaged map to ACTIVE, Paused and
  Ignored to INACTIVE, Resolved and Voided to RESOLVED, and `Status` defaults
  to New. Describe results for `Status`, `Category`, `Priority`, `Severity`,
  and `OwnerId` now report defaulted-on-create the way sfapex does, and
  the `Category` picklist gains the missing Commerce Delivery Service value.
- **External Apps Experience Cloud licenses are portal-capable.** Inserting a
  User linked to a Contact under a profile with the "External Apps" or
  "External Apps Login" license failed with `FIELD_INTEGRITY_EXCEPTION` "only
  portal users can be associated to a contact". These licenses now resolve to
  the `CspLitePortal` user type and receive the implicit standard-object read
  access community users get. The full set of standard `UserLicense` records is
  now seeded, so a profile referencing any standard license resolves its
  `UserLicenseId`.
- **Namespaced stdlib method results match constructor overloads.** Passing a
  namespaced stdlib method's result directly to a constructor, such as
  `cart.getCartItems().iterator()` into a constructor taking
  `Iterator<CartExtension.CartItem>`, threw `IllegalArgumentException: no
  matching constructor found`, because stdlib return types referenced sibling
  types without their namespace. Those return types are now fully qualified, so
  the overload resolves.
- **Storage builds succeed for polymorphic lookups with very many targets.** A
  polymorphic lookup referencing every object in a large org — for example
  `ContentDocumentLink.LinkedEntityId` with over a thousand targets — failed
  storage creation with "Expression tree is too large". The validation now
  nests within the expression-depth limit regardless of target count.
- **Blank fields in bootstrap databases load as null.** A Salesforce export
  writes blank fields as empty strings. An empty string in a numeric column
  aborted storage-template creation outright, and an empty string in a lookup
  column became a dangling reference that failed foreign-key validation. Both
  now store null, so exported data with blank numeric and lookup fields loads.

## v1.2.21 — 2026-07-20

- **Parenthesized `when` labels in `switch` statements now match.** A `switch`
  `when` clause whose literal was wrapped in parentheses — `when ('Alpha')` —
  never equaled the switch argument, so control always fell through to
  `when else`. Parenthesized labels are now unwrapped and interpreted the same
  as bareword ones, including enum-constant handling, so they match as written.
- **`Database.convertLead` applies picklist defaults before validation rules.**
  The Account, Contact, Opportunity, and OpportunityContactRole records created
  during lead conversion did not have field defaults materialized until the
  storage write, after validation rules had already run. A validation rule
  guarding a field with a picklist default therefore failed on the blank value
  even though the default would have satisfied it. Defaults (and formula fields)
  are now applied before before-save flows, triggers, and validation rules,
  matching the ordering of a plain `insert`.

## v1.2.20 — 2026-07-20

- **`System.debug` and collection rendering honor a `toString` override.**
  `System.debug` formatted object arguments with the default `Type:[fields]`
  representation, ignoring a user-defined `toString()`. It now renders through
  the override, matching `String.valueOf`, and objects nested in collections,
  assertion messages, and string concatenation do too. Map rendering is shared
  across `String.valueOf`, `System.debug`, and `toString`:  numeric key
  ordering, `toString` dispatch on keys and values, and truncation at ten
  entries like `List` and `Set`. A `toString` override that returns null renders
  as an empty string from `String.valueOf`, an empty line from `System.debug`,
  and `null` when embedded in a collection or concatenation.
- **A static property getter sees writes made by a setter it triggers.** When a
  static property getter called a method that assigned the property, the getter
  returned a stale snapshot and, on exit, wrote that stale value back over the
  setter's write, so a lazy-init getter that delegated population to a helper
  returned and persisted the pre-helper value. The getter now observes the
  setter's write and returns the populated value.
- **Bare child relationships resolve in package dynamic queries.** Package code
  running a subscriber-supplied dynamic query failed to resolve an unnamespaced
  child relationship in a subquery, throwing `child relationship 'Bars__r' not
  found on object 'Foo__c'`. Bare child relationship names now resolve the same
  way as bare object and field references for both direct and nested subqueries.
- **`Lead.LastTransferDate` is supported.** The standard `Lead.LastTransferDate`
  field is now available. Salesforce describes it as a `DATE` while storing the
  full transfer datetime; it is stamped on insert and restamped when `OwnerId`
  changes.
- **Enums print as their constant name.** `System.debug` and other formatted
  output now print an enum value as its declared constant name in its declared
  casing, instead of an internal representation.
- **`isNillable()` reports the correct value for standard name fields.** When an
  org's source included a partial standard-field stub (for example an
  `Account/fields/Name.field-meta.xml` carrying only `trackFeedHistory`), the
  importer forced `Nillable` to true for every name field, so
  `Account.Name.getDescribe().isNillable()` returned true without Person
  Accounts. The builtin field's explicit value is now preserved, in both SFDX and
  MDAPI object formats.
- **Watch-mode errors explain inotify watch exhaustion.** When the per-user
  inotify watch budget (`fs.inotify.max_user_watches`) is exhausted, watch setup
  in test and server watch modes failed with a misleading "no space left on
  device". The error now names the limit, and a setup that ends with zero watches
  reports the underlying cause instead of a bare "no watchable paths found".

## v1.2.19 — 2026-07-18

- **`TEXT()` of a null value is an empty string in formulas.** A formula
  comparison like `TEXT(Picklist__c) <> 'literal'` no longer evaluates to null
  when the picklist is blank, so an `IF` guarded on it takes the expected branch.
  `TEXT(NULL)` is treated as an empty string, matching Salesforce.
- **Method calls work on the enum result of a binary expression.** Calling a
  method on the result of the null-coalescing operator with enum operands — for
  example `(q ?? System.Quiddity.UNDEFINED).name()` — now works, for both system
  and user-defined enums.
- **`MFLOOR` and `MCEILING` formula functions are supported.** Importing a
  package whose formula field uses `MFLOOR` or `MCEILING` no longer fails. `FLOOR`
  and `CEILING` are also corrected for negative inputs — `FLOOR` rounds toward
  zero and `CEILING` away from zero, while `MFLOOR` and `MCEILING` round toward
  negative and positive infinity — and `CEILING(3.0)` no longer returns 4.
- **Inserting a share for an inactive user is rejected.** A manual share whose
  `UserOrGroupId` is a deactivated user now fails with `INACTIVE_OWNER_OR_USER`
  and creates no row, matching sfapex. Group grantees are unaffected.
- **Picklist defaults are scoped to the record's record type.** A picklist
  default configured on one record type no longer leaks onto records inserted
  with a different record type; each record now receives only the default defined
  for its own record type.
- **`Database.convertLead` copies the standard field mappings.** Lead conversion
  now carries `LeadSource`, `Salutation`, `MobilePhone`, `Fax`, `DoNotCall`, and
  `HasOptedOutOfEmail` onto the new Contact, `Fax` and `Rating` onto the new
  Account, and `LeadSource` onto the new Opportunity, instead of copying only a
  subset.
- **`Contract.EndDate` is auto-calculated from `StartDate` and `ContractTerm`.**
  `EndDate` is now computed on insert and update as the day before `StartDate`
  advanced by `ContractTerm` months, capping at the end of shorter months, across
  all DML paths and before triggers. It is read-only, so describe results and
  dynamic `put()` reject writes, and a zero or negative `ContractTerm` is rejected
  with `FIELD_INTEGRITY_EXCEPTION`.
- **`Datacloud.FindDuplicates` returns a result per active rule.**
  `findDuplicates()` and `findDuplicatesByIds()` returned an empty
  `getDuplicateResults()` list, so the standard `[0]` access threw. They now emit
  one `DuplicateResult` per active duplicate rule that applies to the object, even
  when nothing matches, using `DuplicateRule` metadata loaded from source.
- **Inactive record types appear in `getRecordTypeInfos` describe results.** All
  four `getRecordTypeInfos*()` collections now include inactive record types, with
  `RecordTypeInfo.isActive()` reflecting the real state and `isAvailable()`
  returning false for them, instead of filtering them out and always reporting
  active. An object whose only custom record type is inactive still reports Master
  as the default.
- **`SObject.put` throws on a type-mismatched value into a text field.**
  `put(field, value)` silently stringified a numeric, Boolean, Date/Datetime/Time,
  or Blob value put into a text or picklist field. It now raises
  `System.SObjectException` ("Illegal assignment …") at assignment time, matching
  Salesforce; String, Id, and null remain accepted.

## v1.2.18 — 2026-07-17

- **Bare custom names resolve only through the executing namespace.** A bare
  custom object or field reference resolves the way the sfapex compiler does:
  first through the executing code's namespace, then by its exact authored name.
  Subscriber code never binds a bare name to a namespaced object or field, a
  managed object's namespace never substitutes for the caller's, and a namespaced
  reference is never matched by stripping its prefix. A subscriber field added to
  a managed object now stays distinct from the package's same-base-name field
  instead of colliding unpredictably. A `<packageVersions>` dependency pin in a
  class or trigger meta.xml no longer places the trigger in the pinned namespace,
  and namespace qualifiers written in a different case than the declared namespace
  still resolve.
- **Packaged objects, workflow rules, and flows resolve correctly from a
  `.pkg`.** Custom SObject types, workflow rules, and flows shipped in a package
  are now namespaced at load like the rest of the package. Previously a
  subscriber call passing a packaged list type could pick the wrong method
  overload, packaged workflow rules silently never fired, and flows were not
  saved in packages at all. Overload resolution, workflow rules, and
  record-triggered flows from packages now all behave as they do from source.
- **Packaged flows run under `aer server` and `Flow.Interview`.** Flows shipped
  in a `.pkg` previously ran under `aer test` and `aer exec` but not under `aer
  server`, and packaged flows could not be started with `Flow.Interview` from
  `aer exec` or `aer server`. Packaged record-triggered and autolaunched flows
  now run in all three commands.
- **Record-triggered flows run under `aer exec`.** `aer exec` did not collect
  flow files from `--path` directories, so DML in anonymous Apex skipped active
  record-triggered flows that `aer test` and `aer server` apply. Exec now runs
  them, and `aer exec --debug` loads the same triggers, flows, and packages as
  `aer exec`.
- **Deleting a share record now removes it.** Deleting a share previously left
  a soft-deleted row behind, so it still showed up in `ALL ROWS` queries and
  blocked re-sharing the same record with the same user. Shares are now
  hard-deleted, matching sfapex, so re-sharing works.
- **Protected custom metadata records are visible to the right namespaces.** A
  protected record authored in the subscriber org (not shipped in a package) is
  now visible to code in every namespace, and package code can read
  subscriber-authored protected records of its own type. A caching issue that
  could restore custom metadata records with protection stripped is also fixed.
- **Uppercase escape letters are accepted in string literals.** Salesforce
  accepts escape letters case-insensitively — `\F` is a form feed like `\f`, and
  `\U0041` decodes like `A`. aer previously rejected the uppercase forms with a
  token error; both cases now work.

## v1.2.17 — 2026-07-16

- **Method calls select the most specific matching overload.** Overload
  resolution bound a call to the first candidate whose parameters were merely
  compatible with the arguments, so a generic `List<SObject>` overload declared
  before a concrete-list one won purely by declaration order, and a generic
  overload that re-dispatched a concrete list value could select itself and
  recurse forever. Every matching candidate is now collected and the most
  specific applicable one is chosen.
- **Overriding a non-virtual, non-abstract method is rejected.** sfapex
  reports "Non-virtual, non-abstract methods cannot be overridden"; the type
  checker now does too. A method declared with `override` alone is non-virtual,
  so a further subclass cannot override it; only a `virtual override` method
  stays overridable.
- **Cross-namespace calls work through builtin global interfaces.** A class
  implementing a builtin system interface such as `System.Callable` or
  `System.Comparable` with a `public` (not `global`) method was rejected when
  code in another namespace invoked the method through the interface
  reference. Dispatch through an interface the caller can see now forwards to
  the concrete implementation regardless of the implementation method's own
  access modifier, matching the existing behavior for user-defined interfaces.
- **Protected custom metadata records are visible only to their owning
  namespace.** The `<protected>` flag on a custom metadata record was dropped
  at load time, so a managed package's protected records leaked to subscriber
  code and other namespaces. The flag is now carried through loading, package
  creation, and distribution, and SOQL (including subqueries), `getAll()`, and
  `getInstance()` all hide protected records from code executing outside the
  namespace that owns them. Unprotected records, and protected records owned
  by the executing namespace, remain visible.
- **Custom metadata records are no longer returned twice.** Because packaged
  custom metadata records carry no Id, reopening a persistent
  `--db` database inserted every record again, and merging the same package or
  source more than once accumulated duplicates, including when `aer exec`
  loads a package alongside a source directory that contributes schema
  metadata. Records are now upserted on their natural key and deduplicated
  during package schema merge. `aer package list` also gains a Custom Metadata
  Records section grouped by type, so the records a package carries are
  visible.
- **A custom metadata record's `NamespacePrefix` reflects the package that
  owns the record, not the type.** A record of `pkg__Config__mdt` authored in
  unpackaged subscriber code keeps a blank `NamespacePrefix` and an unprefixed
  `QualifiedApiName`; only records shipped inside a package take that
  package's namespace. Source directories loaded with `@ns[:pkg]` also behave
  like packages for custom metadata: a package directory shipping only
  metadata and no Apex forms a synthetic package so its types are visible to
  other namespaces, sibling directories sharing a namespace merge their
  schemas, and a subscriber loaded alongside a namespaced package stays in the
  default namespace.
- **Packaged permission records take their package's namespace, and same-name
  rows stay distinct.** A `CustomPermission`, `PermissionSet`, or
  `PermissionSetGroup` shipped in a package received a blank
  `NamespacePrefix`, so consumers filtering by namespace could not find it,
  and a subscriber and a package shipping a permission of the same base name
  collapsed into a single row. Both now match sfapex: packaged records are
  namespaced, same-name rows remain distinct, and reopening a persistent
  database does not duplicate them.
- **Lookup filter field references resolve to namespaced columns.** A lookup
  filter referencing a target field by its unprefixed API name generated SQL
  against a column that does not exist when the installed column carries a
  namespace prefix. Filter field references are now resolved to the
  canonical schema name at schema finalization, walking relationship segments
  to the object the final field lives on.
- **Person Accounts auto-enable when lookup filters reference person contact
  fields.** A lookup filter referencing a person contact field such as
  `Status__pc` only exists in orgs with Person Accounts enabled, but schema
  preparation ran before Person Accounts auto-detection and failed with an
  unresolvable lookup filter reference. A `__pc` or `__pr` segment in any
  lookup filter now enables Person Accounts before filter references are
  resolved, including the runtime behavior such as deriving `Account.Name` on
  person account inserts.
- **`Account.Name` describes as nillable when Person Accounts is enabled.**
  With Person Accounts, an Account's Name is derived from the person's
  FirstName and LastName, so its describe reports `isNillable` as true.
  Business account inserts still require Name.
- **Tracked field history values are stored as text.** Field history wrote a
  tracked field's raw stored value into the History object's `OldValue` and
  `NewValue` columns, so a tracked checkbox read back as "0"/"1" instead of
  "false"/"true" and a strict backend rejected the value outright. Tracked
  values are now rendered to their Apex string form, matching sfapex; null
  stays null.
- **Stale `FieldPermissions` rows no longer abort permission loading.** A
  persistent database can hold `FieldPermissions` rows for objects or fields
  no longer in the schema, such as a history object after field history
  tracking is turned off. Loading the current user's permissions failed
  outright on such a row; the stale rows are now skipped and valid permissions
  continue to load.
- **Locals stay in scope across multi-line `if` conditions ending in `break`
  or `continue`.** A loop-local referenced on the continuation line of a
  multi-line parenthesized condition (spanning `||` or `&&`) whose body was a
  `break` or `continue` was falsely reported as "Variable does not exist" when
  the `if` was the last statement in its block.
- **Debugger step-over no longer stops inside implicitly invoked method
  bodies.** A user-defined `hashCode` or `equals` invoked by a Map or Set
  operation, a static property accessor, and a class's static initializer all
  ran at the caller's call-stack depth, so step-over stopped inside them
  instead of stepping past the triggering statement. Each now runs one frame
  deeper, and exceptions thrown from these bodies carry the caller frame in
  their stack trace.

## v1.2.16 — 2026-07-15

- **String operands compare case-insensitively in relational operators.** `<`,
  `>`, `<=`, and `>=` now compare Strings with sfapex's case-insensitive
  ICU (English) collation, the same ordering applied to SOQL string columns,
  instead of raw code-point order, so `'a' < 'A'` is false rather than true and
  non-letter characters order by collation weight.
- **`String.escapeSingleQuotes` escapes backslashes.** The method added a
  backslash only before single quotes, leaving existing backslashes untouched;
  it now adds a backslash before each backslash as well.
- **`String.replaceAll` and `String.replaceFirst` support the full Java regex
  syntax.**
- **Custom-object share record DML matches sfapex.** Because all custom-object
  shares carry the `02c` key prefix, their DML forms behave specially.
  `Database.delete` on a share SObject accepts any share type as long as its id
  is filled in and deletes the row that id identifies, instead of failing with
  `INVALID_CROSS_REFERENCE_KEY`. Updating a share through a different share
  type that carries the row's id is rejected as `INVALID_ID_FIELD`, "invalid
  record id". Undelete fails on the entity type before any recycle-bin lookup:
  the keyword and `Database.undelete` SObject forms throw
  `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY`, "Entity type is not undeletable", and
  `Database.undelete` on a raw id throws the same "Invalid id" `TypeException`
  as `Database.delete`.
- **Deleting a parent purges its soft-deleted restrict-lookup children.** A
  delete blocked by `deleteConstraint=Restrict` children succeeds once the only
  remaining children are soft-deleted, and sfapex permanently removes those
  children from the recycle bin so they can no longer be undeleted, even after
  the parent is restored. aer left them restorable. The purge recurses into the
  children's own restrict children and applies to optional as well as required
  lookups, and to standard as well as custom parents.
- **`System.FlexQueue` move methods return a Boolean.**
  `moveJobToFront`, `moveJobToEnd`, `moveBeforeJob`, and `moveAfterJob`
  reordered the queue but evaluated to null, so `Assert.isTrue` failed after a
  successful move and `Assert.isFalse` passed by unboxing null. Each now
  returns whether the queue order actually changed.
- **A variable shadows a same-named type in a field-access chain.** When a
  variable's name case-insensitively matched a class name, the type checker
  resolved the chain as a type reference: a parameter `b` of type `A` shadowing
  a class `B` made `b.category` resolve to the nested type `B.Category` rather
  than the instance field, reporting "Comparison arguments must be compatible
  types". A local variable or parameter in scope now wins.
- **Multi-variable declarations work in property accessor bodies.** A
  declaration such as `Integer a = 0, b = 0;` in a getter or setter was scoped
  only to its own line, so a later reference in the same accessor failed with
  "Variable does not exist".
- **System-qualified builtin static methods resolve their return type.**
  `System.Date.today()` produced an empty return type where the unqualified
  `Date.today()` resolved to `Date`, so `Date d = System.Date.today() - 1` was
  rejected with "Illegal assignment from Integer to Date".

## v1.2.15 — 2026-07-14

- **Java regex property classes, whitespace, and class-set constructs.** Apex
  regular expressions use the `java.util.regex.Pattern` engine, and its
  `\p{...}`/`\P{...}` property names are now translated before compilation:
  POSIX names, `java.lang.Character` classes, Unicode general categories,
  scripts, blocks, and binary properties all resolve with Java's meaning
  instead of being rejected as "Illegal character range" or matched with the
  wrong definition. A bare script name such as `\p{Latin}` reproduces
  sfapex's `PatternSyntaxException`. The translation also covers `\h`,
  `\H`, `\v`, `\V`, and `\R`; a dot that excludes every Java line terminator
  and honors `(?s)`; Java-style octal escapes; character-class union,
  intersection, and subtraction (`[a-z&&[^aeiou]]`); the `(?U)` flag; and a
  default `\s` that includes the vertical tab. Two defects surfaced by the
  work are fixed: non-ASCII literals were corrupted by possessive-quantifier
  conversion (`Pattern.matches('café', 'café')` returned false), and full
  matches compared rune length against byte length, so some patterns failed to
  fully match multi-byte input.
- **Method definitions in anonymous Apex.** Anonymous blocks can define
  methods alongside classes, interfaces, and enums. Methods are static whether
  or not the keyword is written and are callable before their textual
  definition; top-level variable declarations hoist into shared static fields
  while declarations in nested blocks stay local; and stack frames format as
  `AnonymousBlock: line N, column 1`. `this` in a static context is rejected
  at compile time, and initializer blocks, field initializers, and property
  accessor bodies now receive the full statement checks.
- **`EntityDefinition` rows for associated entities.** Base objects have
  their boolean flags, sharing models, `PublisherId`, `DeploymentStatus`,
  URLs, `DefaultCompactLayoutId`, and durable id updated to match sfapex, and
  each emits rows for the associated History, Share, ChangeEvent, and Feed
  entities sfapex supports. Share records now use their real key prefix, and
  share tables without a dedicated prefix generate ids beginning with `02c`;
  because that prefix is shared, deleting a share by raw id throws
  a `TypeException`, matching sfapex, while typed DML and `getSObjectType()`
  still resolve. `SObjectType` gains `EnableSearch` and `DeploymentStatus`.
- **Flex queue rules for `Database.executeBatch`, with queryable
  `FlexQueueItem` rows.** Batch jobs report `Queued` until five occupy the
  batch queue and `Holding` after that, the rule now shared by
  `Database.executeBatch`, `System.scheduleBatch`, and
  `Test.enqueueBatchJobs`. `FlexQueueItem` rows are materialized for held jobs
  and reconciled as jobs are held, reordered, aborted, or start running, so
  SOQL observes the flex queue and `JobPosition` matches
  `Test.getFlexQueueOrder()`. Jobs held inside `startTest()`/`stopTest()`
  execute at `stopTest`.
- **Restrict delete constraints on lookup relationships.** Deleting a record
  still referenced through a lookup with `deleteConstraint=Restrict` fails
  with `DELETE_FAILED`, matching sfapex's message. The check runs in all
  delete paths after before-delete triggers and validates rows in
  statement order. `ChildRelationship.isRestrictedDelete()` now reports true
  for Restrict lookups loaded from explicit source paths, self-lookups with
  Restrict or Cascade are rejected at import, and field and object parse
  errors fail the load instead of silently dropping metadata.
- **`String.join` accepts any `Iterable`.** Joining a user-defined `Iterable`
  previously failed with "String.join() called with non-list argument".
- **License key and website links in CLI help and errors.** `aer --help`
  points to the main website, and the `license show` error and
  `license register --help` explain where to retrieve a key or start a trial.
- **Exceptions escaping a trigger carry the cause's full stack.** A
  `DmlException` raised by a trigger now embeds every frame from the throw
  site down to the trigger frame in `getMessage()`, instead of only the
  originating frame, and no longer leaks internal "Stack trace:" blocks or
  `file:line` prefixes. Trigger frames render as `Trigger.<ns>.<name>`,
  namespace-qualified in a namespaced org, and a trace captured while a
  trigger is on the stack stops at the trigger frame rather than descending
  into the code that performed the DML. Caller frames report the line of the
  call statement even inside a `try` block.
- **`Trigger.new` and `Trigger.old` expose no relationship data.** A parent
  relationship reads as null even when the DML'd record was queried with it,
  the null parent is traversable without throwing, and child relationships
  resolve as empty lists; the caller's own record keeps its data. Formula
  fields are still computed on `Trigger.new`, recalculated from pending values
  in before update. Workflow field-update and criteria formulas resolve
  spanning references such as `Parent__r.Field__c` against these records by
  hydrating the parent from the lookup id, evaluating to blank when the lookup
  is null instead of aborting the DML with a `DmlException`.
- **`Trigger.newMap` is null in before insert and `Trigger.oldMap` is null in
  after undelete**, in both Apex and flow trigger dispatch; aer exposed empty
  maps.
- **SObject collection conversion rules match sfapex.** Maps convert
  implicitly only from specific to generic, sets are invariant in both
  directions, and list elements keep the Id/String interchange. Casting a
  generic SObject map to a specific map, or a list to a list of a different
  SObject type, throws a `TypeException`; storing a mismatched SObject into a
  specific-element list or map throws a collection store exception. The `List`
  copy constructor requires an exactly matching element type, and
  `getSObjectType()` compiles only on SObject lists and SObject-valued maps.
- **`Database.QueryLocator` iterator dispatch.** Assigning a `QueryLocator` to
  `Iterable<SObject>` compiles, but dispatching `iterator()` through the
  `Iterable` interface, an enhanced for loop over a `QueryLocator`, or an
  `iterator()` call on an `Iterable<SObject>`-typed receiver, now raises the
  uncatchable "Internal Salesforce Error" sfapex raises, where the for
  loop previously iterated zero rows silently. Only the concrete
  `Database.QueryLocator.iterator()` binding works.
- **`Map<Object,V>` switches to identity lookup after enumeration.** Calling
  `keySet()`, `values()`, or `toString()` permanently switches an
  object-keyed map from `hashCode`/`equals` lookup to reference identity, so
  equivalent keys no longer match `get`, `containsKey`, or `remove` and an
  equivalent key creates a second entry. `size()` and `isEmpty()` do not
  trigger the switch, and maps with a concrete key type are unaffected.
- **List membership is type-strict for numeric values.** `List.contains` and
  `List.indexOf` compared elements with the lenient numeric equality used for
  Set and Map keys, so `new List<Long>{1}.contains(1)` wrongly returned true.
  Set and Map-key membership keep the lenient behavior. Map values are now
  coerced to the map's declared value type on literal construction and `put`,
  so `values()` membership checks compare the right runtime type.
- **Numeric `List` arguments bind to user-defined methods.** Passing
  `List<Integer>` or `List<Double>` to a `List<Decimal>` parameter was wrongly
  reported as "Method does not exist or incorrect signature"; sfapex
  accepts these. Set invariance and map value covariance are unchanged.
- **Built-in describe properties return what their getters return.** Property
  access on `Schema.ChildRelationship` returned null for
  `deprecatedAndHidden`, `junctionIdListNames`, and `junctionReferenceTo`, and
  `Schema.RecordTypeInfo` returned null for `active`, `available`, and
  `master`, because property access fell through to the raw runtime fields map.
  All fifteen built-in Schema describe types now route property access through
  the registered getter.
- **`AggregateResult.getPopulatedFieldsAsMap` includes null fields.** The map
  now holds a key for every selected expression, in alphabetical order,
  including group-by fields that are null for the row. `AggregateResult.get`
  of an expression that was not selected throws `System.SObjectException`
  instead of returning null.
- **A custom object's text Name field defaults to the 15-character Id.** aer
  stored the 18-character Id when the field was unset or null on insert, and
  persisted null when an update explicitly set it to null.
- **Invalid assignments and bare namespaced builtin references are rejected**,
  matching sfapex compile errors: assignments between incompatible final
  primitive types, assigning the result of a void builtin ("Illegal assignment
  from void"), a bare type or namespace name used as an assignment value
  ("Variable does not exist"), and bare stdlib namespace names used as
  variable types ("Invalid type").
- **The simulated CPU time limit applies only when governor limits are
  enforced.** The wall-clock deadline that simulates the CPU governor was
  applied to every execution, so execution overhead, including tracing,
  could abort a legitimately long-running script with "Apex CPU time limit
  exceeded" without `--enforce-governor-limits`. An explicit `--timeout` and
  the longer test-execution timeout are still honored, and per-query timeouts
  are unchanged.
- **Builtin trace spans exclude argument evaluation.** `l.add(slow())` showed
  `List.add` running for as long as `slow()`, because builtins evaluate their
  arguments lazily inside the traced function. Arguments are now evaluated
  before the span opens, exactly once, left to right.

## v1.2.14 — 2026-07-12

- **`Date.format` and `Date.parse` follow the running user's locale for every
  supported `LocaleSidKey`.**
- **`Datetime.valueOfGmt` and `valueOf` parse leniently, and `formatLong`
  renders CLDR zone names.** Out-of-range components roll over
  (`'2018-13-45 25:99:99'` becomes 2019-02-15 02:40:39 GMT) and structurally
  invalid strings throw `TypeException`. `formatLong` converts to the user's
  time zone and renders the short date with seconds and the CLDR short zone
  name: United States metazones keep abbreviations like PST while other zones
  render offsets like GMT+9.
- **Clones keep their query-row provenance.** `SObject.clone()` and
  `List.deepClone()` previously dropped queried-field tracking, so clones of
  SOQL rows stopped throwing `System.SObjectException` for unqueried field
  access, and clones of stub query rows lost their read-only enforcement.
- **The cache sweep can no longer delete the license key.** On Windows the
  default cache root shared its directory with `license.key`, so the
  opportunistic sweep deleted the license once it aged past
  `AER_CACHE_MAX_AGE`, and `aer cache clean` removed it outright. The cache
  root moves to a dedicated `aer/cache` subdirectory, the sweep never removes
  files directly at the cache root (protecting shared `AER_CACHE_DIR`
  directories too), and entries at the legacy root are migrated.

## v1.2.13 — 2026-07-11

- **Keyword DML in system-mode contexts skips user-mode permission checks.**
  Platform event triggers run as the Automated Process user in system mode,
  but bare `insert`/`update` statements in an API 67+ class threw
  `SecurityException` "Access to entity denied" where sfapex permits the
  operation. The `Database.*` builtins, SOQL `USER_MODE`, and
  `EventBus.publish` already skipped checks in system mode; keyword DML now
  does the same.
- **`EntityParticle` and `FieldDefinition` carry the values sfapex returns.**
  `Name` holds the `QualifiedApiName`, `ValueTypeId`/`ServiceDataTypeId` map
  field types to SOAP primitive names, `ByteLength` is computed per type,
  `ExtraTypeInfo` reports plain/rich text areas, `RelationshipName` is
  populated for lookups, and the boolean describe flags are computed from the
  schema with a verified table for standard system-field quirks. Custom
  entities get deterministic durable ids, `FieldDefinition.Id` equals the
  `DurableId`, `MetadataRelationship` joins switch to `QualifiedApiName`, an
  object without record types emits no `RecordTypeId` particle, and
  `USER_MODE` `EntityParticle` queries filter to readable entities.
- **Platform events describe like sfapex.** A platform event now carries
  only `ReplayId`, `EventUuid`, `CreatedDate`, and `CreatedById` plus its
  custom fields instead of the record system-field baseline, with no
  synthetic Master record type. `isCustom()` reports true for all
  custom-suffixed entities, publish-only flags (`isUpdateable()`,
  `isDeletable()`, `isUndeletable()`, `isQueryable()`) report false, and
  describe property access routes through the same logic as the getter
  methods so the two surfaces agree as permissions change.
  `DescribeSObjectResult.getFields()` is a compile error, matching sfapex:
  only the `fields` property exists.
- **Wrong-type lookup ids throw `FIELD_INTEGRITY_EXCEPTION`.** Assigning, for
  example, a User Id to `Contact.AccountId` surfaced as an
  `UNKNOWN_EXCEPTION` with a bare storage message; it now raises the
  sfapex-shaped error ("Account ID: id value of incorrect type: 005…:
  [AccountId]") on insert and update, for keyword DML and `Database` methods
  alike.
- **`Database.emptyRecycleBin`, savepoints, and `convertLead` match sfapex
  errors.** `emptyRecycleBin` supports only the real overloads, rejects a
  `List<String>` and an Id-less SObject with
  `InvalidParameterValueException`, fails per record with `INVALID_ID_FIELD`
  for ids not in the recycle bin, and throws the uncatchable
  `MISSING_ARGUMENT` exception for an empty batch. `Database.rollback(null)`
  throws an NPE, and rolling back to or releasing a released savepoint throws
  `TypeException` "Savepoint does not exist in this context". `convertLead`
  without a leadId or convertedStatus throws the specific `DmlException`s.
  `addError` maps a component field to its compound parent only for the
  `SObjectField` and field-name forms; DML results report compound-mapped
  errors with an empty field list while `getErrors()` keeps the compound
  name.
- **`TIMEVALUE` parses text arguments.** Text is parsed as
  `<hour>:<minute>:<second>.<millisecond>` integer components the way sfapex
  does (the fraction is a millisecond count, so `.1` is 1ms), empty or null
  returns null, invalid text throws `HandledException` "Invalid time format",
  and a formula field whose expression fails at runtime stores null instead
  of failing the operation.
- **JSON deserialization tightens to sfapex behavior.** Lenient
  `JSON.deserialize` rejects a float literal for an `Integer` target with a
  catchable `JSONException` (no lenient coercion exists),
  `@JsonAccess(…='samePackage')` denies access from code deployed as source,
  serializing a `JSONParser`/`JSONGenerator` reports the `common.apex.json.*`
  internal type names, and parent-relationship alias keys built from schema
  tokens carry the org namespace so qualified `__r` keys deserialize in lenient
  and strict modes.
- **`String.format` number patterns throw, and empty padding pads with
  spaces.** Arguments are stringified before formatting, so a `{N,number…}`
  element always throws `StringException` "Cannot format given Object as a
  Number" regardless of argument type, and `leftPad`/`rightPad`/`center` with
  an empty padding string pad with spaces instead of returning the input
  unchanged.
- **Expired monthly CI licenses renew automatically.** License validation
  renews an expired organization key against the renewal endpoint before
  failing, persisting the refreshed key when it is stored in the license file
  (an `AER_LICENSE_KEY` value is renewed for the current run only), and
  proactive background renewal now covers CI licenses as well as developer
  licenses.

## v1.2.12 — 2026-07-10

- **Updates and upserts write back all populated fields of a queried record.**
  sfapex persists every populated field of a record loaded from a query —
  fields queried with a non-null value or assigned in code (even to null) — not
  only the fields assigned since the query, so a queried non-null field
  overwrites a concurrent change made after the query. aer wrote only assigned
  fields. A field queried as null, or never queried nor assigned, is still not
  written, so a concurrent change to it survives.
- **Queried datetimes are whole seconds in subquery and parent paths.** Storage
  keeps sub-second precision for deterministic ordering, and the top-level
  query path truncated to seconds, but subquery children and parent
  relationship traversals returned sub-second values. The populated-field
  write-back then made `Trigger.new` differ from `Trigger.old` on datetime
  fields the code never assigned, creating phantom changes.
- **`SObjectType.newSObject(recordTypeId, true)` loads default values.** The
  `loadDefaults` flag was ignored. It now applies literal and formula
  defaults, sets non-calculated checkboxes to false, applies record-type-aware
  picklist defaults, and assigns the running user as `OwnerId`.
- **`DescribeFieldResult.isDefaultedOnCreate()` matches Apex describes.**
- **`DescribeFieldResult` property access covers every getter.** Properties
  like `unique`, `byteLength`, `calculatedFormula`, `localName`, `autoNumber`,
  and `externalId` returned null because the property-to-getter mapping listed
  only a subset of getters; every registered getter is now mapped.
- **`Messaging.renderEmailTemplate` resolves merge fields.** Body strings were
  returned verbatim; `{!Account.Name}`-style expressions now render against
  `whatId`, and `{!Contact.X}`/`{!recipient.X}` against `whoId`, using the same
  resolver as stored templates.
- **Unique and external ID fields match by case sensitivity and type.**
  Case-sensitive unique text fields were enforced case-insensitively on
  insert; their unique indexes now compare binary.
- **Timezone handling is consistent end to end.** The default timezone maps
  `UTC` to `GMT` so users insert in UTC environments now that `TimeZoneSidKey`
  is restricted, `exec --timezone` is applied before the default user is
  created and reflected by `UserInfo.getTimeZone()`, and a `TimeZone` prints as
  its zone ID instead of a Go handle.
- **After undelete triggers see `IsDeleted` = false.** Trigger records were
  read from the recycle bin with `IsDeleted` still true.
- **`addError()` state does not affect record equality.** The synthetic error
  markers leaked into `==`, `equals()`, `System.assertEquals`, and Set/Map
  hashing, so a record carrying an error compared unequal to an
  otherwise-identical record.
- **A custom object's Text Name field describes as nillable and defaulted on
  create.**
- **`Test.createStubQueryRow` supports child relationships and enforces
  read-only rows.** A key naming a child relationship stores the supplied List
  as a subquery result (readable via `getSObjects()`, static access, and JSON,
  with explicit empty lists preserved), and any non-List value throws
  `TypeException`. Stub rows are read-only — assignment and `put()` throw
  `SObjectException` "Record is read-only" — and `addError` outside a test
  throws the uncatchable `FinalException`, matching sfapex.
- **`Test.enqueueBatchJobs` inserts placeholder jobs.** It was a no-op, so
  `Test.getFlexQueueOrder()` stayed empty and fill-the-queue helpers looped
  until the CPU limit. The first five placeholders fill the batch queue and
  the rest hold in the flex queue; `System.scheduleBatch` also moves over-limit
  jobs to the flex queue instead of ignoring a capacity-check error.
- **Typed `JSON.deserialize` rejects `Object` targets.** A bare `Object` field,
  list element, or top-level target now throws
  `JSONException("Apex Type unsupported in JSON: Object")` for any non-null
  value instead of silently producing an untyped Map; explicit null is
  accepted.
- **A script-thrown `DmlException` reports the throw line.** The
  enclosing-try-line adjustment that applies to DML-raised exceptions was also
  applied to explicit `throw` statements, so `getStackTraceString()`
  disagreed with `getLineNumber()`.
- **Over-limit `String.repeat` throws the uncatchable `LimitException`.**
  sfapex rejects a repeat whose result would exceed the 6,000,000-character
  maximum up front with `LimitException("String is too long.")`, which a catch
  block cannot intercept; incremental concatenation keeps throwing the
  catchable `StringException`.
- **`Database.undelete` errors bind as `List<Database.Error>`.** The `errors`
  property on a failed `UndeleteResult` (and merge failures) held a raw value
  that could not be passed where a `List<Database.Error>` was expected.

## v1.2.11 — 2026-07-09

- **Date and DateTime roll-up summaries read back as the right type.** A
  min/max roll-up summary is assigned a placeholder type before its summarized
  field is known, so a roll-up over a `Date` or `DateTime` field was not
  materialized as an Apex `Date`/`Datetime` when read from storage. Field
  conversion now follows a roll-up summary to its summarized field and wraps the
  stored value with the effective type, so a max-over-`Date` roll-up is
  recognized as a `Date`.
- **Report, dashboard, document, and email-template folders are queryable.**
  Email-template folders shipped as metadata keep the `accessType` declared in
  their `.emailFolder-meta.xml` instead of defaulting to Hidden, so a query for
  a public folder returns it, and a `Folder.Type LIKE 'Email template'` filter
  matches the stored `Email`/`EmailTemplate` types. Report, dashboard, and
  document folder metadata is reconciled into queryable `Folder` rows carrying
  the folder Type.
- **`TimeZoneSidKey` is a restricted picklist.** sfapex rejects timezone
  keys outside its catalog with `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST`, but
  aer silently accepted invalid values like `"UTC"`. `User.TimeZoneSidKey` is
  now restricted, and the `Etc/GMT` offsets sfapex accepts but omits from
  describe (`Etc/GMT+1`..`+12`, `Etc/GMT-1`..`-14`, `Etc/UTC`) are honored.
- **`Flow.Interview.createInterview` for a missing flow reports `Invalid
  type`.** A flow that does not exist now throws a `TypeException` with the
  message `Invalid type: <namespace>.<name>` (dot-separated, and just `<name>`
  when no namespace is supplied), matching sfapex instead of the former
  "the flow is inactive or does not exist" wording.
- **Text-formula concatenation of lookup fields concatenates their Ids.** A
  reference operand was not treated as string-like, so `lookup + lookup`
  compiled to numeric addition and produced a silent zero. Reference operands
  in the `+` and `&` operators now concatenate as their 15-character record Id
  (`CASESAFEID` results stay 18), blank operands are treated as empty text.
- **Possessive quantifiers compile and match.** aer
  rejected `X*+`, `X++`, `X?+`, and `X{n,m}+` at `Pattern.compile`.
- **Builtin calls with the wrong argument count are rejected at compile time,
  and null arguments throw catchable exceptions.** The type checker previously
  validated only that a builtin method name existed, so calls like
  `Datetime.newInstanceGmt(2010, 1, 1, 14)` or `String.lastIndexOf()` failed
  only at runtime; declared overload arities are now enforced with the
  sfapex error format. A null `Integer` reaching a builtin argument
  conversion now throws a catchable `NullPointerException("Argument cannot be
  null.")` across the `Datetime`/`Date`/`Time` constructors, `add*` methods,
  and many other call sites instead of an uncatchable internal error, an NPE
  raised while evaluating a method argument is no longer swallowed except for
  the null-SObject-field-access quirk, and null list-index semantics
  (`get(null)`, null subscript writes/reads, `add(null, e)`) match sfapex.
- **Flow-generated queueables are transparent to the Apex async model.**
- **`Metadata.Operations.retrieve` supports `CustomMetadata`.** Requests for
  `Metadata.MetadataType.CustomMetadata` fell through to a default branch and
  returned an empty list, so code that indexed `[0]` into the result threw a
  List index exception..
- **`Schema.ChildRelationship.field` returns an `SObjectField`.** The lookup
  field was kept as a raw string, so direct property access
  (`relationship.field`) returned the string and `relationship.field.get`
  `Describe()` failed with "getDescribe() called on non-SObjectField instance".
- **Namespace-qualified builtin receivers keep their disambiguation.** The type
  checker resolved a method-call receiver twice, and the second pass discarded
  the `Schema.` qualifier — so inside a class declaring a nested type also named
  `AggregateResult`, a `Schema.AggregateResult` receiver collapsed onto the
  nested type and builtin methods like `getPopulatedFieldsAsMap` were reported
  nonexistent.

## v1.2.10 — 2026-07-07

- **`Matcher.find()` advances past zero-length matches.** A find loop over a
  boundary pattern like `\b` or an empty-capable pattern like `x?` returned the
  same empty match forever instead of yielding successive positions.
  A zero-length match now advances the continuation point by one, and
  continuation matches run against the full region with a start offset instead
  of a byte slice, so boundary and lookbehind constructs see the real left
  context. Group extraction now distinguishes an empty capture (empty string)
  from a group that did not participate in the match (null with -1 indices),
  matching sfapex.
- **Standard-field stubs in retrieved source resolve against builtin
  definitions.** Source retrievals include standard-field stubs (a bare
  `<fullName>` or a detail-less `<type>`), and the importer fabricated a text
  type for any stub it could not resolve. Stubs now fill from the builtin
  template.
- **Lowercase `label.X` custom-label references survive an inner class named
  `Label`.** An inner class named `Label` anywhere in the org hijacked the
  fallback resolution of lowercase `label` identifiers, failing unrelated
  classes with 'identifier "label" not found in binding'. An unbound `label`
  identifier now resolves deterministically to the custom-labels global; a
  `Label` type lexically in scope still shadows it, matching sfapex. This
  also fixes wrong-case label names returning a placeholder object instead of
  the label value.
- **`SingleEmailMessage.isUserMail()` derives from the target object type.** It
  was backed by a field nothing populated and always returned false, so code
  branching on it to read `getToAddresses()` hit a NullPointerException. It now
  returns true when `targetObjectId` is a User; Contact and Lead targets and
  messages addressed only via `setToAddresses` remain external.
- **Identity casts and `instanceof` work for builtin runtime values.** Casting
  a `TimeZone` held in an `Object` back to `TimeZone` threw "Invalid conversion
  from runtime type TimeZone to TimeZone"; the same affected `Url`, `Pattern`,
  `Matcher`, `UUID`, `Version`, `Location`, and `Type`. A cast is now accepted
  when the value's canonical runtime type equals the target type, `instanceof`
  matches builtin values (including `Schema.SObjectType` references) against
  their canonical type name, `Assert.isInstanceOfType` works for these types,
  and assert failure messages report the Apex type name instead of an internal
  Go type name.
- **Indexing a method-call result no longer leaks SOQL count semantics into the
  target.** `evalIndexExpression` set its evaluation context around the whole
  target, so a `COUNT()` query compared inside a method used as an index target
  (e.g. `pick_by_count()[0]`) failed with "invalid operands for >". The context
  now applies only when the target is a directly-nested SOQL literal; the
  direct `[SOQL][index]` behaviors are unchanged.
- **Custom metadata and custom setting accessor arguments bind to the right
  overload.** The resolver could not type the platform accessors
  (`getInstance`, `getOrgDefaults`, `getValues`, `getAll`) on custom metadata
  and custom setting types, so a call like
  `myMethod(Setting__mdt.getInstance(name))` treated the argument as a wildcard
  and bound to the first candidate — such as `myMethod(String)`, making the
  method call itself until the resolution limit reported infinite recursion.
  The accessor return types are now recorded and SObject-typed arguments are
  matched by canonical object name during overload selection.
- **Queueable chaining limits are enforced in tests.** `System.enqueueJob` from
  inside an executing queueable now throws `System.AsyncException` ("Maximum
  stack depth has been reached.") during a test unless the chain was started
  with an explicit `AsyncOptions.MaximumQueueableStackDepth`, and configuring a
  depth while a queueable is executing throws "Cannot reset Maximum Queueable
  Stack Depth in a queueable" — both reference-verified. The extra chained
  executions previously inflated `AsyncApexJob` counts and ran chain logic
  sfapex never executes in tests.
- **Non-formula picklist defaults are treated as literal values.** A package
  picklist defaulting to `"0.00"` parsed as a formula number, so records stored
  the numeric zero instead of the API value `0.00`. A picklist or multipicklist
  default whose formula evaluation yields a non-string is now taken as the
  literal API value.
- **Metadata-loaded permission set groups default to Status `Updated`.**
  Authored metadata normally omits `<status>`, so the record's Status was null
  and inserting a `PermissionSetAssignment` against the group failed with
  INVALID_CROSS_REFERENCE_KEY. Both importers now default Status to `Updated`
  (an explicit `<status>` still wins), matching a reference org at rest.
- **Custom sharing reasons are sorted in Share object `RowCause` picklists.**
  Map-iteration order made the schema differ from run to run, so the schema
  fingerprint keying the on-disk database template cache silently missed on
  warm runs and paid full template repopulation.
- **`ApexPages.Severity` constants declare in platform order.** aer used the
  alphabetized stub order, but the platform declares severity-descending:
  FATAL, ERROR, WARNING, INFO, CONFIRM (reference-verified). `values()`
  indexing and `ordinal()` threshold checks now return the right constants.
- **RunAs self-grants are suppressed at the top level of test methods.** A
  `PermissionSetAssignment` granting the running user a permission set inside a
  `System.runAs` block (commonly in `@TestSetup`) is honored on sfapex only
  inside a `System.runAs` block. aer honored it everywhere, so tests passing
  under aer failed on a real org. Such grants are now excluded at the
  synchronous top level of a test while remaining honored inside `runAs`
  blocks, in async job execution, and after `Test.startTest()`.
- **DataWeave collections written into Map-typed Apex fields are rejected.** An
  `application/apex` script writing an array into a `Map<String, Object>` field
  stored the list unvalidated, surfacing later as "method not found: List.put".
  It now throws `System.DataWeaveScriptException` ("cannot assign a collection
  to a field of type Map<String,ANY>").
- **`DescribeFieldResult.getReferenceTo()` reports targets for built-in
  polymorphic fields.** 31 reference fields, including `Attachment.ParentId`,
  `Note.ParentId`, `ContentDocumentLink.LinkedEntityId`, and
  `TopicAssignment.EntityId`, described an empty target list, so selectors that
  resolve relationship segments with `getReferenceTo()[0]` failed with
  a list-index error sfapex never produces. Polymorphic lists are now derived
  from the schema's child relationships and fixed-target lookups declare their
  verified targets.
- **MiddleName and Suffix auto-enable from Apex references.** References like
  `Lead.MiddleName` or `new Contact(Suffix = ...)` failed type checking with
  "Variable does not exist" unless NameSettings metadata was loaded. A
  compilation-unit scan now enables the matching setting when the field is
  referenced in an object context; an explicit `false` in a loaded NameSettings
  file is never overridden.
- **Short Text Area fields can be sorted in SOQL.** A custom `TextArea` field
  with no explicit length was rejected from ORDER BY (and `isSortable()`
  returned false) even though sfapex only forbids sorting Long and Rich
  Text Areas. Short text areas now sort; long text areas remain rejected.

## v1.2.9 — 2026-07-05

- **Record-triggered flows survive multi-row lookups again.** Several fixes to
  the flow converter and trigger optimizer that together broke record-triggered
  flows once multi-row lookup results were declared:
  - A Get Records element in collection mode that matches no records now sets its
    output to `null` (matching Salesforce, where an `IsNull` decision on the
    result takes the true branch) rather than an empty list. An Assignment that
    adds a `null` collection value appends a single `null` element, so a
    subsequent count yields 1, and Loop collections wrapped so a `null`
    collection iterates zero times.
  - The SOQL-in-loop bulkification kept only the first record per key even for
    collection-typed lookups, so a parent with several children silently lost
    every child after the first. Collection lookups keyed by a non-Id field now
    build a grouped `Map<Id, List<T>>` so every row is retained; Id-keyed parent
    traversals keep the single-record map.
  - A query filtering on a loop-variable equality plus another loop-variable
    comparison (e.g. `WHERE AccountId = :record.AccountId AND Id != :record.Id`)
    was hoisted before the loop with the second bind left referencing the vanished
    loop variable, failing with a bind-resolution error. Such queries now stay
    per-record inside the loop.
- **Flow interviews pause at Wait elements.** An autolaunched flow reaching a
  Wait element previously failed with "Unknown flow element". Elements before the
  Wait are now committed, control returns to the caller without an exception, and
  the wait-event connectors do not run during a test.
- **Rolled-back async jobs are skipped and aborted `AsyncApexJob` rows are
  kept.** A queueable enqueued after `Database.setSavepoint()` and then rolled
  back is now discarded entirely instead of failing the `Test.stopTest` drain
  with "AsyncApexJob not found". `System.abortJob` marks the `AsyncApexJob` row
  `Status=Aborted` and skips execution instead of deleting the row, and
  re-aborting an already-aborted queueable is a no-op.
- **A profile with no default record type falls back to the Master record
  type.** Inserting a record without a RecordTypeId no longer errors when the
  object has multiple active record types and the running user's profile has no
  registered default; the insert succeeds with a null RecordTypeId, matching
  sfapex.
- **Feature parameter names resolve against the executing namespace.**
  `FeatureManagement.checkPackage*Value` matched parameter names by exact string,
  so a namespaced package run threw `NoDataFoundException` for a
  namespace-qualified name seeded under its bare authored name. Names now match
  case-insensitively, a bare name resolves against the calling package's
  namespace, and a name qualified with a foreign namespace still throws.
- **`SetupEntityAccess.SetupEntityId` is polymorphic.** `SELECT
  SetupEntity.Name FROM SetupEntityAccess` failed with "No such column 'Name' on
  entity 'CustomPermission'". The field now declares its nine referents
  (ApexClass, ApexPage, ConnectedApplication, CustomPermission,
  ExternalClientApplication, ExternalDataSource, MessagingChannel,
  NamedCredential, OrgWideEmailAddress), so `SetupEntity.Name` resolves through
  the targets that have a Name field and returns null for CustomPermission rows.
- **User-mode DML field-access failures throw a catchable `DmlException`.**
  User-mode DML (`Database.insert`/`update` with `AccessLevel.USER_MODE`) that
  writes a field the running user lacks FLS on previously returned an
  uncatchable raw error and failed the whole call. It now throws a `DmlException`
  with status code `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY` listing all
  inaccessible fields in set order; with `allOrNone=false` the failing row
  becomes a failed `SaveResult` while the rest save, and object-level denial
  still throws `SecurityException`.

## v1.2.8 — 2026-07-04

- **A method call resolves to a method, not a constructor sharing the class
  name.** Apex lets a method share its class's name as long as it declares
  a return type. The typechecker matched method-call candidates by lowercase
  name alone, so such a call resolved to the constructor, whose empty return
  type was reported as `void` — producing errors like "Illegal assignment from
  void to Map<String, Object>" when the method's result was assigned.
  Constructors are now excluded from method-call lookups, and a same-named
  method is no longer treated as a constructor overload for `new` expressions.
- **Builtin maps and sets preserve insertion order so every entry is
  visible.** Several builtins wrote keyed entries without recording their
  order, so `size()` counted them but `values()`, `keySet()`, for-each, and
  `toString` never visited them. Fixed across six sites:
  `OrgLimits.getMap()`/`getAll()`, the `Auth.AuthToken`, `Auth.JWT`, and
  `Auth.SessionManagement` maps, `Approval.isLocked(List<Id>)`,
  `Slack.ViewReference.setParameter`, and `QueryException` inaccessible-field
  sets.
- **`WITH SECURITY_ENFORCED` failures report an empty inaccessible-field
  map.** A `QueryException` from `WITH SECURITY_ENFORCED` now has a non-null
  but empty `getInaccessibleFields()`; only `USER_MODE` failures carry the
  populated object-to-fields map.
- **`Auth.SessionManagement.getQrCode()` returns documented keys.** The
  result now uses the documented `qrCodeUrl` and `secret` keys.

## v1.2.7 — 2026-07-03

- **Static member access through a class name shadowed by a local variable is
  rejected.** Apex identifiers are case-insensitive, so a local variable or
  parameter named like a class (e.g. a `List<Account> statuses` parameter next
  to a `Statuses` class) shadows the class, and `Statuses.SOME_CONSTANT`
  resolves against the variable's type. aer previously fell back to the
  class's static member and compiled code that sfapex rejects; it now reports
  the same "Variable does not exist: <member>" error (reference-verified).
  Members that do exist on the variable's type, including inherited ones,
  still resolve through the variable.
- **Unknown methods on `List`, `Set`, and `Map` are compile errors.** A method
  call on a collection type that isn't in the collection's built-in method set
  previously passed type checking and failed at runtime with "method not
  found". It is now rejected.  This also covers static method calls through
  a shadowed class name when the method is missing from the shadowing
  variable's type.

## v1.2.6 — 2026-07-03

- **`Schema.SObjectType.<Object>` describe properties are typed as their real
  types.** Property access on the describe result (`name`, `label`,
  `keyPrefix`, `custom`, `childRelationships`, ...) previously left the whole
  chain typed as `Schema.DescribeSObjectResult`, so comparing
  `Schema.SObjectType.Contact.name` to a `String`, concatenating it, or calling
  String methods on it raised spurious "Comparison arguments must be compatible
  types" / "Method does not exist" errors, and
  `List<Schema.ChildRelationship> rels = Schema.SObjectType.My_Object__c.childRelationships;`
  failed with an illegal-assignment error. Properties now carry the
  String/Boolean/collection types from the describe result.
- **Describe record-type-info properties return real data.** The
  `recordTypeInfos`, `recordTypeInfosById`, `recordTypeInfosByName`, and
  `recordTypeInfosByDeveloperName` property forms on a describe result returned
  an empty placeholder while the equivalent `getRecordTypeInfos*()` methods
  returned the real data; both forms now share the same builders. The synthetic
  Master record type is also reported consistently by all four accessors —
  alongside custom record types, as sfapex does, where previously only
  `getRecordTypeInfosByDeveloperName()` included it.
- **Namespaced custom-SObject type arguments match in generic assignability.**
  In a managed-package context, assigning a class implementing
  `Database.Batchable<Custom_Object__c>` to a variable of that same type was
  rejected ("Illegal assignment from ns.MyBatch to
  Database.Batchable<ns__Custom_Object__c>") because the declared type argument
  was namespace-normalized while the implements-clause argument stayed bare.
  Two generic specs now unify when their SObject type arguments resolve to the
  same canonical name; `instanceof` "always true" detection is namespace-aware
  the same way.
- **Public override of a global abstract method is accepted.** A top-level
  global class overriding a global abstract method with a `public` method is
  valid (reference-org verified); aer wrongly rejected it with "Cannot reduce
  the visibility of method". `protected`/`private` overrides are still
  rejected.
- **Null-argument constructor overloads resolve by most-specific non-null
  position.** A constructor call with a null argument, such as
  `new Duration(123.1, null)`, was flagged "Ambiguous method signature"
  whenever two or more constructors were applicable. Matching sfapex, a
  null literal matches any reference type equally and cannot discriminate
  between overloads; the call is ambiguous only when no single constructor is
  strictly more specific than every other applicable one.
- **Array-literal elements are not treated as constructor arguments.** An
  array-literal initializer with a null element, such as
  `new Token[] { null }`, was resolved as the constructor call
  `new Token(null)` and reported "Constructor not defined" for a valid
  literal.
- **NUL bytes lex as whitespace.** Spurious NUL bytes (for example
  editor-introduced trailing padding) previously raised "token recognition
  error". sfapex treats NUL as a token separator, so the lexer now accepts
  it as whitespace.

## v1.2.5 — 2026-07-01

- **DataWeave `reduce` with a default accumulator.** DataWeave scripts using
  `reduce` with a default value on the accumulator parameter — e.g. `reduce
  ((item, acc = {}) -> ...)` — now parse and evaluate instead of failing with
  "no viable alternative at input 'reduce'". Lambda parameters may carry default
  values, and `reduce` seeds from the accumulator default, folding over every
  element and returning the default for an empty array.

## v1.2.4 — 2026-07-01

- **`Map.put` returns the previous value.** `Map.put(key, value)` now returns
  the value previously associated with the key (or `null` when the key was
  absent), matching sfapex. Assigning its result previously reported "Illegal
  assignment from void to ..." at compile time and produced no value at runtime.
- **`Trigger.new` is typed so it coalesces as a list.** The typechecker now
  gives the implicit `Trigger` context variable static types (`new`/`old` as
  `List<SObject>`, `newMap`/`oldMap` as `Map<Id, SObject>`, the context flags as
  `Boolean`, `size` as `Integer`, `operationType` as `System.TriggerOperation`).
  Without a type for `Trigger.new`, the null-coalescing operator collapsed
  `list ?? Trigger.new` to a singular `SObject` and raised a spurious "Illegal
  assignment from SObject to List<SObject>" error.
- **Custom setting fields are exempt from FLS in `USER_MODE` queries.** Once the
  running user can read a custom setting object, all of its own fields are
  readable under `USER_MODE` regardless of field-level security. A `WITH
  USER_MODE` / `Database.query(..., USER_MODE)` read of a custom-setting field
  previously failed with "No such column '<field>'". The object-level read
  check still gates access, and regular objects, relationship traversals, and
  the describe path are unchanged.
- **Trigger exception locations survive DML failures.** When an exception thrown
  inside a trigger surfaces from DML, the failure's `getMessage()` now carries
  the "caused by" chain — the System-qualified cause type and message followed
  by the originating `Trigger.<name>: line N` frame — so callers can tell which
  query failed. This is applied across the full DML matrix
  (insert/update/delete/undelete, DML statements and `Database` methods,
  `allOrNone` true/false); `Database.delete`/`undelete` and
  `Database.update(allOrNone=false)` are also corrected to wrap or report the
  error consistently instead of leaking the raw exception.
- **Inline SOQL in flow-generated triggers is namespaced.** Immediate
  record-triggered flows emit their Get Records / inline SOQL directly into the
  trigger body, so a bare custom object reference (e.g. `Queue__c`) previously
  survived un-namespaced and leaked into the object name reported by a
  `QueryException`. The default namespace is now applied to a trigger body's
  inline SOQL and local classes, mirroring the class path.
- **`aer exec` retains non-namespaced interfaces and enums.** When any source
  file carried a package namespace (a single packaged trigger is enough), exec's
  namespace-grouping dropped every unrelated non-namespaced interface and enum,
  so a class implementing such an interface failed with "unresolved interface".
  Non-namespaced interfaces and enums are now retained alongside classes and
  triggers.

## v1.2.3 — 2026-06-30

- **Flows publish platform events they create.** A Flow "Create Records" element
  targeting a platform event now publishes the event through `EventBus.publish`
  instead of compiling to a keyword `insert event;`, which threw at runtime
  ("Argument must be of internal sObject type") and silently dropped the event.
- **Flow stack traces point at the offending statement.** Flow-generated AST
  statements are stamped with their output line number while each class's source
  is generated, so an exception inside a generated Queueable now reports the real
  line instead of the default "line 1, column 1".
- **Time-based flow scheduled paths skip test execution.** Only time-based
  scheduled paths, which Salesforce defers to a future time and never runs during
  a test, are now skipped in the `@TestSetup` async flush; async-after-commit
  paths still run like ordinary async jobs, matching Salesforce.
- **VS Code extension adds downloaded aer to the terminal PATH.** When the
  extension downloads aer, its directory is appended to the integrated terminal's
  PATH (so a user-installed aer still wins) at both process creation and via shell
  integration, so it survives rc files that rebuild PATH.

## v1.2.2 — 2026-06-29

- **RecordTypes on objects with long qualified API names.**
  `RecordType.SobjectType` no longer rejects RecordTypes belonging to
  managed-package objects whose qualified API name exceeds 40 characters.
  sfapex reports the picklist length as 40 but accepts longer qualified
  names, so the field now keeps a describe-reported length of 40 while
  bypassing strict insert-time length validation, fixing a `STRING_TOO_LONG`
  failure during VM pool template creation.
- **`String.valueOf` truncates large collections.** `String.valueOf` and
  `toString` of a collection now render at most the first ten elements, followed
  by a `, ...` marker when the collection holds more than ten, matching
  sfapex. Object rendering folds the synthetic property backing field into
  the property's declared name so each property appears once.
- **"Regex too complicated" limit enforced with per-operation thresholds.**
  Regex-backed `String`/`Pattern` methods now throw the uncatchable
  `System.LimitException: Regex too complicated` past a character-based
  input-size limits: 500,000 chars for `split` / `split(rx, limit)`
  / `replaceFirst`, 1,000,000 chars for `replaceAll` / `Pattern.matches`
  / `Matcher` methods. `replaceAll` / `replaceFirst` backtracking is also
  bounded by a match timeout so a catastrophic pattern aborts instead of
  hanging.
- **CPU charged for string concatenation by result length.** The `+` operator is
  now billed proportional to the result length. A large string build that
  previously stayed cheap under the CPU limit in aer while exceeding it on
  sfapex now fails in aer.
- **License file written atomically.** Registering a license key now writes to a
  temporary file and renames it into place, so a concurrent aer process can no
  longer read the file in a truncated, zero-length state and report "license key
  not provided".

## v1.2.1 — 2026-06-25

- **Custom report types with joined child relationships.** `.reportType`
  metadata is parsed into report type definitions, and a report that references
  a custom report type by developer name resolves its base SObject. Joined child
  columns are selected as relationship subqueries and flattened into one detail
  row per child record, with an outer join keeping base records that have no
  children. Report permissions are enforced in user mode (`Run Reports`, and
  read access to filter columns).
- **Text block delimiters require a line terminator.** The opening `'''` of a
  triple-quoted text block must be immediately followed by a line feed, matching
  sfapex, which rejects the single-line `'''hello'''` form.
- **Deterministic package-merged child relationships.** Reverse child
  relationships are now built in canonical sorted order, so a name collision
  resolves the same way every run and the schema fingerprint (and the on-disk
  storage-template cache) stays stable instead of rebuilding each run. Report
  type definitions are carried through the schema merge and re-registered when a
  schema loads from the cache, fixing custom report types on a cache hit.
- **Opportunity probability derived from stage.** `Opportunity.Probability` is
  populated from the matched `OpportunityStage.DefaultProbability` on insert, and
  on update only when `StageName` is explicitly changed, leaving a
  user-customized probability untouched otherwise. Stage Won, Probability, and
  ForecastCategory attributes now flow through the standardValueSet import
  pipeline so custom org stages work end to end.
- **Visualforce rendering in `PageReference.getContent()`.**
  `getContent()` / `getContentAsPDF()` now render a page that has a custom
  controller, instantiating the controller and evaluating `{!...}` expressions
  with strict, save-time semantics so aer catches expression errors Salesforce
  rejects at save.
- **Faster server cold start.** The server's named in-memory database is now
  hydrated from the storage-template cache instead of running a full schema
  migration on every startup, substantially reducing cold start time.
- **Bare ampersands in picklist metadata.** Metadata containing bare `&`
  characters in picklist values or labels (for example `R&D`) now deploys
  instead of being silently dropped.

## v1.2.0

Changes in v1.2.0 that are not part of the v1.0.x patch line.

### New SObject and feature support

- **Salesforce Knowledge.** References to `__kav` article-version and `__ka`
  article objects now resolve, and the object family (article, version, share,
  data-category selection, view/vote stats, history, CaseArticle) is synthesized
  on demand. `KbManagement.PublishingService` implements the full lifecycle
  (publish, edit, archive, restore versions, schedule, and the translation
  methods), draft-version DML auto-creates the parent article, UrlName format and
  uniqueness are enforced, and queries hide superseded versions. `WITH DATA
  CATEGORY` SOQL, multi-language articles, the abstract `KnowledgeArticle` /
  `KnowledgeArticleVersion` entities, and gating on the "Manage Salesforce
  Knowledge" permission are all supported. `ConnectApi.Knowledge`
  trending-article methods are implemented.
- **Team Selling and Opportunity Splits.** `AccountTeamMember` (gated on Account
  Teams), `OpportunityTeamMember` (gated on Opportunity Teams), `OpportunitySplit`,
  and `OpportunitySplitType` can be described, queried, and manipulated. With
  Opportunity Splits enabled, the opportunity owner is auto-enrolled as an
  `OpportunityTeamMember` on insert, and the gated `Opportunity.IsSplit` field is
  exposed.
- **Enterprise Territory Management.** The Territory2 model, type, territory,
  assignment, and assignment-rule objects are registered when
  `Territory2Settings.enableTerritoryManagement2` is set, along with
  `Opportunity.Territory2Id` and `IsExcludedFromTerritory2Filter`. DML that
  Salesforce rejects at compile time is rejected, and territory metadata is loaded
  as queryable records.
- **Collaborative Forecasts.** `ForecastingType` and `ForecastingGroup` are
  registered when `ForecastingSettings.enableForecasts` is set, modeled as
  read-only setup objects, with the standard `ForecastingType` records seeded.
- **Case Team objects.** `CaseTeamMember`, `CaseTeamRole`, `CaseTeamTemplate`, and
  `CaseTeamTemplateMember`, with the DML restrictions Salesforce applies.
- **Education Cloud** (`--feature EducationCloud`). 88 Education Cloud objects plus
  fields added to standard objects, auto-enabled when an Education Cloud object or
  field is referenced.
- **High Velocity Sales** (`--feature HighVelocitySales`). The Sales Engagement
  cadence objects (`ActionCadence`, `ActionCadenceStep`, trackers, …),
  auto-enabled when referenced.
- **VideoCall** standard object (Einstein Conversation Insights), with its full
  field set, child relationships, and inserts.
- **Custom Address fields.** Address-type custom fields now generate their `__s`
  component fields (street, city, state/country codes, postal code, lat/long,
  geocode accuracy), so SOQL and Apex referencing the components compile and the
  compound reconstructs on query, including under a namespace.
- **Field history tracking.** Updating a field configured with `trackHistory` on a
  history-enabled object writes an `<Object>History` row when the change commits
  (integration tests, anonymous exec, and the server commit their data; standard
  `@IsTest` tests roll back and so create no history).
- **Seeded standard records.** `PermissionSetLicense`, `MilestoneType`,
  `ForecastingType`, and `SlaProcess` (Entitlement Process) now ship with the
  standard records a real org provides, so queries against them return rows
  instead of empty results.
- **Queue sharing with bosses.** A queue with `DoesIncludeBosses = true` now shares
  queue-owned records with users above queue members in the role hierarchy.

### New capabilities

- **`aer test` workspace auto-detection.** When type checking a file fails to
  resolve references and the file lives inside an `sfdx-project.json` or
  `package.xml` workspace, aer loads the surrounding workspace and retries once,
  while keeping test selection scoped to the files you named. The retry preserves
  explicitly-passed source paths that fall outside the workspace's package
  directories, honors a user-supplied `--filter-path` instead of widening it, and
  works under `--watch` (a lone file argument is watched through its parent
  directory, and the auto-loaded dependency sources are watched too).
- **`--runs N`.** Repeat each selected test method N times to surface flaky tests;
  each PASS/FAIL line is tagged with its run number.
- **`--integration-tests`.** Discover and run `@IntegrationTest` classes and
  methods, which commit their data and run `@TearDown` cleanup between methods.
  Compatible with `--debug` and the VS Code test panel, which now separates Unit
  and Integration tests.
- **Memory-constrained execution.** Large string concatenations become shared
  rope strings, and per-test in-memory SQLite databases automatically spill to
  temporary on-disk files under memory pressure
  (`--spill-to-disk=auto|never|always`). Pooled test VMs now share one immutable
  copy of the schema and copy-on-write only the objects a test mutates, cutting
  resident memory substantially on large suites. The wasm build keeps its SQLite
  template on disk to fit the 4 GiB linear-memory cap.
- **`System.EventBus.publishWithAccessLevel`.** Platform events can be published
  under an explicit `AccessLevel` (single event or list, with an optional publish
  callback). `USER_MODE` enforces only object-level Create access, not
  field-level security, matching sfapex, and a null `AccessLevel` raises a
  `NullPointerException`. `EventBus.publish` now runs in `USER_MODE` for
  callers on API version 67.0 or later and `SYSTEM_MODE` for earlier versions,
  matching the Summer '26 change.
- **Schema build caching.** Assembled schemas are fingerprinted from the metadata
  source directories and cached between runs. An age-based garbage collector
  reaps stale cache entries, configurable through `AER_CACHE_MAX_AGE`,
  `AER_CACHE_MAX_BYTES`, and `AER_CACHE_GC_INTERVAL`, with a new `aer cache`
  command (`info`, `prune`, `clean`).

### Correctness fixes

- **SObject field writeability** fixes false "Field
  is not writeable" errors on system fields that are writeable in memory. A share
  object's manual-sharing fields are writeable unless the shared object's sharing
  model is Controlled by Parent.
- **Platform-defaulted required fields.** Inserts that omit non-nillable fields
  the platform auto-populates now succeed instead of failing
  `REQUIRED_FIELD_MISSING` — `FeedItem` flags and counts, `EmailMessage` flags and
  `Status`, `AiJobRun.Status` (defaults to `New`), Territory2 access levels, and
  similar fields.
- **FeedItem** inserts now populate the audit timestamps and derive `Type`
  (`ContentPost` / `LinkPost` / `TextPost`), fixing `LAST_N_DAYS` filtering.
- **Change Data Capture `*ChangeEvent` objects.** In-memory field assignment is
  decoupled from describe flags (every field is settable when building a test
  event except auto-number, calculated, formula, and rollup fields), the field
  set matches Salesforce, and `EventBus.publish()` of a constructed change event
  raises the uncatchable "External Object Error" only when Change Data Capture is
  disabled. Once a test calls `Test.enableChangeDataCapture()`, publishing a
  constructed change event succeeds (assigning an `EventUuid` and in-memory
  `ReplayId`) without counting against the DML limits, and
  `Test.getEventBus().deliver()` / `Test.stopTest()` fire the change event's
  after-insert trigger.
- **SOQL string literals** of 4000 or more characters now raise a `QueryException`,
  matching Salesforce.
- **Unified schema loading.** The `test`, `exec`, and `server` commands all load
  schema through one walker that reads both source (SFDX) and metadata (MDAPI)
  format, so the server now resolves bare `.md` custom metadata records and
  embedded list views the same way the test command does.
- **Namespaced governor-limit reporting.** Limit exceptions raised in
  managed-package code are prefixed with the controlling namespace (for example
  `myns:Too many SOQL queries: 201`), and governor limits are always enforced
  during test execution on the server.

## v1.0.15 — 2026-06-20

- `DescribeSObjectResult.getKeyPrefix()` returns null for virtual or derived
  objects that are never addressable by a real Id prefix.

## v1.0.14 — 2026-06-19

- `Security.stripInaccessible(AccessType.READABLE, …)` now recurses into related
  records instead of stripping only top-level fields. Fields reached through a
  parent lookup (`record.Rel__r.Secret__c`) or a child subquery were previously
  copied verbatim, exposing data the running user cannot read; they are now
  removed at every depth, reported under their own object type in
  `getRemovedFields()`, and the parent's dotted queried paths are pruned so
  navigating to the relationship later does not re-mark a stripped field as
  queried.
- A `__r` token that names both a parent relationship and a child relationship
  now resolves the way sfapex does. The type checker and runtime
  resolve the child relationship first for such collisions, so an invalid deep
  parent traversal is rejected, while a scalar field read through a parent that
  was populated explicitly (via `putSObject` or a parent-traversal query)
  returns the parent record instead of throwing "List has no rows for
  assignment to SObject".
- Querying a fully-readable parent relationship and stripping the result no
  longer reports a false read-access violation. The internal `__rowid` join
  column SOQL attaches to nested relationship records is treated as a system
  field during the strip, so it is never surfaced in `getRemovedFields()` as a
  removed field with an empty name (previously printed as `{Object__c={}}`).

## v1.0.13 — 2026-06-18

- Subscriber (unmanaged) custom fields authored on a managed-package object keep
  their bare, unprefixed name instead of getting a synthesized namespaced alias.
  This removes phantom duplicate columns and fixes several downstream failures: a
  bare subscriber lookup relationship on a namespaced object resolves instead of
  failing "relationship not found"; a bare subscriber formula field used in a SOQL
  `WHERE`, `IN`, `ORDER BY`, or aggregate clause no longer fails with
  "AER_DEC128_UNPACK: expected BLOB, got float64"; and selecting an unmanaged field
  through a managed relationship resolves against the related object's namespace
  rather than the base object's.
- Field references inside a child subquery (for example
  `SELECT (SELECT … FROM Journal_Entries__r)`) are canonicalized against the
  subquery's related object, so a managed formula field referenced bare in a
  subquery no longer reaches SQL generation un-namespaced and fails with a doubled
  `AER_DEC128_UNPACK`.
- A cross-object Number/Currency formula that reads an integer-typed field on a
  related object (for example `Contract.ContractTerm` through a lookup) now reads
  the column directly instead of failing with "AER_DEC128_UNPACK: expected BLOB,
  got int64".
- A custom permission granted to the running user at runtime is honored inside
  `System.runAs(self)` when its `SetupEntityAccess` link was created in the current
  transaction, matching how Salesforce re-derives a user's effective custom
  permissions at the `runAs` boundary for `FeatureManagement.checkPermission` and
  `$Permission`; a link that pre-existed the transaction (loaded from metadata or
  created in `@TestSetup`) is not.
- `Security.stripInaccessible` field security now matches a real org in both
  directions: a top-level `stripInaccessible(READABLE)` no longer keeps fields based
  on a permission set the running user self-granted at runtime (those permissions
  are frozen at the top level and only re-derived inside `System.runAs`), and
  `UPDATABLE` no longer strips a user's own editable personal fields such as
  `Title` and `CompanyName`.
- SOQL `ORDER BY` over a custom metadata type breaks ties by `DeveloperName`,
  matching the canonical order of `<Type>.getAll().values()`, instead of returning
  tied rows in load order.
- Deleting the `CampaignMemberStatus` whose `IsDefault` is true is rejected (a
  failed `DeleteResult` under `allOrNone = false`, a thrown exception otherwise),
  matching Salesforce; deleting the parent Campaign still cascades through its
  statuses.
- A modified clone compares equal to an otherwise-identical record under `==`,
  `assertEquals`, and in `Set`/`Map`/`List` operations: the synthetic clone-tracking
  markers behind `isClone()`/`getCloneSourceId()` are excluded from SObject equality
  and hashing.

## v1.0.12 — 2026-06-16

- Strict SObject field-name resolution: an unresolved member no longer gets a
  fabricated canonical name, fixing a formula that traverses a namespaced
  managed-package relationship to an unmanaged field failing with "No such
  column". Aliasing a bare (non-aggregate) field in SOQL is now rejected ("only
  aggregate expressions use field aliasing"); a SOQL alias that is not a schema
  field is preserved in query results, JSON, and `SObject.get`.
- `User.UserType` is seeded (`Standard`), so querying it directly or through a
  relationship or formula returns a value, and `UserInfo.getUserId()` no longer
  crashes in anonymous exec or cache-hydrated runs.
- `ConnectApi` output objects compare equal by structure under `==`, in Sets, and
  as Map keys instead of by reference; `toString()` is namespace-qualified.
- `Entitlement.Status` is derived from `StartDate`/`EndDate` at insert
  (Active/Expired/Inactive) and is read-only — assigning it is a compile error.
- `SObject.getSObjects()` throws `System.SObjectException` for an invalid
  child-relationship name instead of returning null.
- `Label.get` and `Label.translationExists` accept a null namespace, the
  idiomatic way to reference an unmanaged custom label.
- A platform-event subscriber trigger that throws no longer fails the publishing
  transaction: the subscriber's DML rolls back and the publisher continues.
- `Lead.Status` defaults are applied at insert, not instantiation, so
  `new Lead()` and clones taken before insert have null `Status`.
- A typed-null array argument such as `(SObject[]) null` reports the declared
  `List<SObject>` parameter type to a stub, and array-form arguments select the
  matching `List<T>` overload.
- `Decimal` division keeps 33 significant digits (HALF_UP), fixing exact-equality
  comparisons over divided Decimals such as `1/31`.
- `new Map<Object, SObject>(list)` keys each record by its Id (previously produced
  an empty map).
- A field literally named `Type` (`Case.Type`, `Account.Type`, `Opportunity.Type`)
  resolves to its `SObjectField` token rather than `System.Type`.
- `Flow.Interview.<FlowName>.class` literals resolve to `System.Type`.
- Classes that use triple-quoted text blocks are stored in the parse cache instead
  of being re-parsed on every run.

## v1.0.11 — 2026-06-10

- Seeded the Customer Community Plus Login user license and profile, so projects
  that query or `runAs` this profile resolve it without explicit metadata.

## v1.0.10 — 2026-06-08

- Custom metadata records from `getAll()` / `getInstance()` resolve their field
  tokens correctly and are read-only; writing through `put()` or assignment throws
  an uncatchable `System.FinalException`. Constructed, cloned, and SOQL-queried
  records remain writable in memory.
- A permission-set assignment that grants a permission set to the running user is
  honored in a test only when inserted inside a `System.runAs` block (or once a
  `Test.startTest()` boundary is crossed), matching Salesforce, so
  custom-permission gates are no longer wrongly bypassed.
- Formula fields using `SUBSTITUTE` and `FIND` now translate to SQL instead of
  failing with "failed to convert formula to SQL" when referenced in a WHERE
  clause or SELECT list.
- Nested formula dependencies across relationships keep the full relationship
  path, fixing "relationship X not found" on deep formula chains.
- `UserRecordAccess` returns a no-access row (`HasReadAccess = false`,
  `HasEditAccess = false`) for record Ids that were never inserted, matching the
  virtual object, instead of returning zero rows.
- `Date.valueOf(String)` tolerates trailing characters after the date (for example
  the CPQ-serialized `2020-01-16 00:00:00:00`), applying Salesforce's lenient and
  strict parsing rules.
- DML `insert` of a concrete platform event throws and directs you to
  `EventBus.publish`; a generic `List<SObject>` of events publishes them through
  the event bus, and `Database.insert` publishes and returns successful results.
- Bare `BusinessHours`, `Site`, `Network`, and `Domain` resolve to the SObject
  ahead of the same-named System class (only `System.`-qualified names get the
  class), fixing `SObject.get`/`put` with field tokens on `new BusinessHours()`.
- `new BusinessHours(field = value)` creates the SObject and keeps its field
  assignments.
- Standard locale, state/country, timezone, language, and email-encoding picklists
  now use the full catalogues, with country-aware state resolution and the
  state-controlled-by-country dependency.

## v1.0.9 — 2026-06-05

- Custom metadata record filenames may include the `__mdt` suffix in the type
  segment (for example `Binding_Config__mdt.Account.md-meta.xml`) without
  producing a doubled `__mdt__mdt` type.

## v1.0.8 — 2026-06-04

- Added the standard `Order.OpportunityId` lookup, `Lead.DoNotCall`, and the Case
  Entitlement-management fields (`EntitlementId`, the SLA date fields, `IsStopped`,
  `MilestoneStatus`), with their reciprocal child relationships.

## v1.0.7 — 2026-06-02

- `Messaging.sendEmail` validates recipient addresses (raising
  `INVALID_EMAIL_ADDRESS` for malformed entries) and accepts `List<Id>` recipients
  such as User Ids.
- Flow `emailSimple` recipients are split on commas and semicolons before sending,
  fixing record-triggered flows that pass a joined recipient string.
- `FinalizerContext.getException()` reports the exception the way Salesforce does:
  user exceptions are detached (line -1, "External entry point"), a terminating
  `LimitException` becomes a `System.AsyncException`, and built-in exceptions keep
  their real source line.
- The email-template Visualforce controller is reset around each render so a stale
  controller cannot leak across emails or across tests sharing a pooled VM.

## v1.0.6 — 2026-05-31

- Email folder metadata in MDAPI (metadata) format is now loaded, so email
  templates resolve their `FolderName`.
- CPU governor timing was recalibrated to within roughly 1.1–1.7x of Salesforce
  (per-method and constructor cost, first-reference class-loading charge, and
  O(1) `Set` add/contains).

## v1.0.5 — 2026-05-30

- Constructor names are validated at compile time: a mismatched or `static`
  "constructor" is rejected instead of being silently coerced into a real
  constructor.
- `SetupOwnerId` is available on List custom settings, defaults to the
  Organization on insert, and rejects a Profile or User owner with
  `FIELD_INTEGRITY_EXCEPTION`.
- A failed all-or-none `upsert` that rolls back no longer nulls the in-memory Id of
  the existing records it updated.
- An async job whose error text exceeds the `ExtendedStatus` limit now records the
  failure (the job moves to Failed) instead of staying stuck in Processing.
- Before-save record-triggered flow fixes: spanning relationship references are
  traversed through each hop, flow-assigned fields are persisted on update, and
  before-save flows now run on bulk insert.

## v1.0.4 — 2026-05-28

- Queued platform events are delivered in a server-managed transaction after
  execute-anonymous and async-job commits, so event-trigger DML no longer leaves
  storage in an active transaction and blocks async workers.

## v1.0.3 — 2026-05-28

- The result type of a null-coalescing (`??`) expression is inferred, fixing
  false "Illegal assignment" errors such as `String s = (someString ?? '') + 5;`.

## v1.0.2 — 2026-05-28

- A relationship populated by an external Id that matches no parent now fails DML
  with `INVALID_FIELD` instead of silently inserting an unresolved foreign key,
  and `Database.upsert` defaults to all-or-none like `insert` and `update`.
- A scheduled job run during `Test.stopTest()` matches its cron expression in the
  user's timezone, fixing day-boundary skips.
- The type checker rejects unknown custom SObject and platform-event types,
  non-`static` `@IsTest`/`testMethod` methods, and class names containing two
  consecutive underscores.
- Namespaced field references that exceed a field's nominal length no longer fail
  `STRING_TOO_LONG`.

## v1.0.1 — 2026-05-27

- Hierarchy fields such as `Account.ParentId` are treated as self-referencing
  lookups, fixing "Illegal assignment from Account to String" on external-Id
  relationship assignment.
- Geolocation component fields (`__Latitude__s` / `__Longitude__s`) inherit their
  field-level security from the compound field, fixing USER_MODE queries that
  failed with "No such column".

## v1.0.0 — 2026-05-26

- Initial 1.0 release.
