# ISSUES

Entries record newly discovered requests or changes.

Issue closure depends on completed implementation and required code validation.
Release, publication, deployment, and production acceptance are separate operational concerns.

Read `AGENTS.md` and its task-specific references before changes.

Format: `- [ ] [B042] (P1) {I007} Title`

## BugFixes

- [x] [B014] (P2) Wait for checkout interaction before browser test input
  Goal: Enter the receipt email after checkout navigation completes.
  Evidence: Chromium and WebKit filled the field while its parent was inert. The email remained empty and blocked order creation.
  Requirements: Wait for the checkout URL and interactive destination before form input. Preserve checkout assertions and timeouts.
  Validation: All 30 checkout cases passed across three browsers. Final CI passed with 604 browser cases and eight declared skips.
  Resolution: The helper waits for the checkout URL and interactive destination before input.

- [x] [B013] (P2) Focus the page heading after navigation
  Goal: Put keyboard focus on the visible destination heading.
  Evidence: The focus regression selected the hidden MPR settings modal heading.
  Requirements: Select headings within page content. Preserve the navigation scroll and player.
  Validation: All 42 navigation cases and nine layout focus cases passed. Final CI passed.
  Resolution: Navigation selects the visible heading within page content.

- [x] [B012] (P2) Complete navigation scroll before destination interaction
  Goal: Keep a destination stable before its controls accept input.
  Evidence: A Firefox album click occurred during navigation scroll. No album request followed.
  Requirements: Keep destination controls inert through the final frame and instant scroll. Preserve heading focus and playback.
  Validation: The controlled-frame regression reproduced interaction before navigation completed. Focused checks and final CI passed.
  Resolution: The destination remains inert through the final frame and instant scroll.

- [x] [B011] (P1) Preserve music playback across site navigation
  Goal:
  Keep the selected track and audio element active during same-site page navigation.

  Requirements:
  - Preserve playback position, queue, volume, and pause state.
  - Keep page controls and browser history operational.
  - Preserve the current page and audio when a page request fails.
  - Validate navigation with silent automated browsers.

  Validation:
  - The initial browser test confirmed that navigation removed the audio element.
  - The corrected player passes fifteen navigation checks in headless Chromium, Firefox, and WebKit.
  - The checks cover browser history, failed requests, album selection, page controls, and unsaved Studio edits.
  - Final `make ci` passed, including 505 browser cases and eight existing browser-specific skips.
  - Twenty-eight repeated WebKit checks passed after the stylesheet correction.
  - The complete CI log is `output/playwright/b011/ci-final.log`.
  - The documentation language check and Git whitespace check passed.
  - The Governor check reports four existing differences in files outside B011.
  - Production publication remains a separate operation.

- [x] [B010] (P1) Supply the music runtime catalog in the deployment image.
  The deployed music container exits because `/media/selected.json` is absent.
  Caddy then returns HTTP 502 for `/music/readyz`.
  The current public catalog declares 50 external tracks and requires no private audio packages.
  The image omits its required catalog and allowlist metadata.
  Earlier host tests supplied these files through separate test setup.

  Requirements:
  - Generate runtime metadata from `data/site.json` during the image build.
  - Use `catalog.json` as the canonical media catalog filename.
  - Start the declared service with empty retained storage.
  - Reject an HLS declaration without its required prepared media.
  - Keep private recordings outside public artifacts and images.
  - Verify startup and container replacement through the declared command.

  Validation: The initial container regression reproduced the missing catalog failure before the image correction.
  The corrected image passes startup and container replacement with empty retained storage.
  Metadata generation rejects an HLS declaration without prepared media.
  The local stack passes all four tests, and the container tests pass protected audio access.
  Gateway v4.3.0 accepts the release, publication, and deployment plans in the isolated repository fixture.
  The original container failure and focused results are under `output/playwright/b010/`.
  Final Linux CI passed, including 583 browser cases and 21 explicit skips.
  The complete log is `output/playwright/b010/b010-ci-final.log`.
  The Governor check reports three existing differences in unchanged governance files.
  The documentation language check and Git whitespace check pass.
  Production deployment remains a separate operation.

- [x] [B009] (P2) Correct the Time Series action row width in Linux WebKit.
  The Gateway adoption CI run measured 396 pixels at a 390-pixel viewport on `/timeseries/`.
  The failure occurred after `Load Example` and `Generate Report` in `tests/site/refactoring.spec.mjs:51`.
  The focused Linux WebKit rerun reproduced the same width without a source change.
  The retained regression traces are under `output/playwright/b004-b009-red/music-results/`.

  The action row kept all three buttons on one line and pushed `Load Example` beyond the viewport.
  The action row now permits wrapping without hiding content or changing the width assertion.
  The browser assertion now reports the page path and overflowing elements.

  Validation: The initial Linux WebKit regression reproduced the overflow before the CSS change.
  Run `make music-browser-test MUSIC_BROWSER_ARGS='--project=webkit tests/site/refactoring.spec.mjs:33'` in the Linux CI image.
  The corrected B004 and B009 checks passed all eight cases across four browser projects.
  Final validation: `make music-ci-container` passed, including 583 browser cases and 21 explicit skips.
  The complete log is `output/playwright/b004-b009-ci-final.log`.

- [ ] [B008] (P2) Diagnose the intermittent load-test segment count.
  The shared API CI run failed the assertion `evidence.requests.segment.count >= 8` in `tests/music/load.test.mjs`.
  The load command returned success, but the test did not retain its temporary report after the assertion failed.
  The focused `make music-load-test` rerun passed without a code change.
  A separate run recorded eight segment requests, eight seek requests, and no HTTP or network errors.
  The cause of the first failure is unknown.
  Validation: Reproduce the failure with a retained report before changing the scheduler or its acceptance checks.

- [x] [B007] (P2) Resolve one published shared UI release for browser fixtures.
  Goal: Test one complete published UI release when mutable CDN aliases disagree.
  The shared API validation received `mpr-ui-config.js` and `mpr-ui.js` from version `4.1.0`, but CSS from `4.0.0`.
  `make local-test` failed with `shared_ui_mixed_published_versions`.
  The browser CI fixture failed on the same prerequisite, so that run was stopped.
  The explicit `4.1.0` asset URLs all returned version `4.1.0`.
  The fixture now resolves the release once from the configuration asset and retrieves the other assets by that version.
  It rejects an invalid release version and keeps its mixed-version check.
  This change does not qualify production CDN convergence or change application authentication.
  Validation: `make local-test` passed all four cases with published release `4.1.0`.
  The shared-origin `make ci` run passed, including 583 browser cases and 21 explicit skips.

- [x] [B006] (P2) Wait for completed navigation before album layout checks.
  Goal: Measure the album layout after the browser completes navigation.
  The B005 CI run failed the WebKit album-navigation test at a 390-pixel viewport.
  The page measured 3,008 pixels while `document.readyState` was `interactive` and the album layout was `block`.
  After the load event, the same page measured 390 pixels and used its declared grid layout.
  The original focused test failed twice in three runs.
  A temporary diagnostic confirmed the transition without a stylesheet change.
  The corrected test waits for the navigation load event before its existing width assertion.
  It does not increase the timeout or change the expected width.
  Validation: The corrected focused WebKit test passed all three runs.
  Command: `make music-browser-test MUSIC_BROWSER_ARGS='tests/site/navigation.spec.mjs --project=webkit --grep "album covers" --repeat-each=3'`.
  Final validation: `make ci` passed, including 583 browser cases and 21 explicit skips.

- [x] [B005] (P1) Remove manual proxy-address configuration from the shared music API.
  Goal:
  Expose Gallery and music through `api.tyemirov.net` without an operator-maintained music proxy list.
  The owner replaced the dedicated streaming hostname with this shared API decision.
  TAuth continues to use its established integration, tenant, and routing contract.
  This issue corrects the deployment boundary exposed during F001 acceptance after B001.

  Observed failure:
  On September 13, 2026, `make deploy` failed for application commit `310fff6e0114551bbef2cb1f796848471dd31c18`.
  Gateway `v4.1.0` used source commit `2bdddf6dc69671aa7331ed84c4277516215b706a`.
  The private-value lookup returned `app_lifecycle.private_binding_absent` during deployment preparation.
  `MUSIC_TRUSTED_PROXIES` was absent from the canonical `.mprlab/deploy/.env` file.
  Both Gallery bindings were present and nonempty.
  The `v1.1.0` release and publication receipts already existed.
  Expected: Caddy supplies the network boundary without a manually copied proxy address.

  Current application contract:
  - Use `api.tyemirov.net/gallery` and `api.tyemirov.net/music` for the application APIs.
  - Keep one generated `apiOrigin` in `/config-site.json`.
  - Remove the separate streaming hostname and `musicOrigin` field without an alias.
  - Keep the existing TAuth integration and private inputs.
  - Keep media behind service authorization and the private backend port.
  - Keep the host-only Secure, HttpOnly, `SameSite=Strict` music cookie with `Path=/music`.
  - Apply all request-rate limits at Caddy without application proxy CIDRs.
  - Remove service request quotas for grant creation, renewal, and media.
  - Keep service authorization and session, grant, and concurrent-response capacity.
  - Return `503 media_unavailable` for concurrent-response capacity and `409 grant_limit` for active-grant capacity.
  - Keep sealed receipts and use the canonical lifecycle for a corrected application commit.

  Required Caddy policy:
  The intended music limit is 6,000 requests per connection address in a 60-second window.
  It counts all requests under `/music`, including preflight, grants, playlists, and segments.
  The target is 100 listeners behind one address.
  Six-second segments need approximately 1,000 requests per minute for that group during continuous playback.
  The policy leaves capacity for startup, seeking, and renewal.
  Gallery and TAuth requests must not share this music limit.
  Caller-supplied forwarding headers must not select the address limit.
  Caddy rate responses must include credentialed CORS and expose `Retry-After`.
  The player must honor that header without an application error body.
  The old service address policy counted only grant creation, at 60 per minute with a burst of 20.
  The two policies are not equivalent.

  Gateway adoption:
  Gateway B568 and I245 are implemented in installed runtime `v4.2.0`, source `5d50c59d986d515166e6db6cf0deeb2a4cc3cf5d`.
  Direct runtime validation passed on September 14, 2026.
  The selected music handler now declares its 6,000-request budget and exact credentialed browser origins.
  Gallery and TAuth retain their existing handler policies.
  A hostname-wide budget remains a valid alternative policy, but this application selects an independent music budget.
  The CI container now installs Gateway `v4.2.0`.

  The earlier dedicated-host trial accepted all 6,001 requests despite its declared limit.
  The corrected Gateway applies each declared limit before its selected upstream handler.
  `docs/b005-gateway-rate-limit.md` records the historical defect and current installed-runtime qualification.

  Validation evidence:
  The initial lifecycle regression reproduced the missing proxy binding with valid Gallery inputs.
  The service regression initially rejected the twenty-first distinct session behind one address.
  Both corrected checks passed before the shared-origin revision.
  The earlier dedicated-host trial passed real playback in Chromium, Firefox, and WebKit.
  Its final `make ci` run passed 583 browser cases and skipped 21 cases after the B006 test correction.

  The shared-origin Pages regression initially rejected the extra `musicOrigin` field.
  The corrected Pages build and local-preparation checks pass with only `apiOrigin`.
  The shared-origin isolated test passes private-port isolation, TLS, CORS, byte ranges, grant removal, and renewal.
  One hundred clients behind one address obtain grants and media.
  Chromium, Firefox, and WebKit pass playback, seeking, and reload through `api.tyemirov.net`.
  The music cookie does not accompany Gallery paths.

  The first shared-origin traffic trial failed because the required Caddy policy was absent.
  The shared-origin revision passed final repository CI with 583 browser cases and 21 explicit skips.
  The owner then assigned all request-rate limits to Caddy.
  HTTP regressions reproduced the service grant-creation, renewal, and media quotas before their removal.
  The corrected service retains capacity limits and passes those HTTP regressions.
  Final repository CI for quota removal passed, including 583 browser cases and 21 explicit skips.
  Both container tests passed with the corrected service.
  The player cooldown tests passed with plain-text proxy responses.

  The installed `v4.2.0` host regression first accepted all 6,001 requests without the application handler policy.
  After the declaration change, `make music-host-test` passed with the installed package's tasks and Caddy template.
  It verified the request limit, positive `Retry-After`, both permitted browser origins, and rejection of forged address headers.
  A distinct connection address retained its own budget.
  Gallery and auth probe upstreams remained available after the music budget was exhausted.
  These probes qualify route isolation, not Gallery business operations or live TAuth login.

  Playback, seeking, reload, private-port isolation, TLS, protected media, and 100 shared-address listeners passed.
  The first Linux CI run with Gateway `v4.2.0` passed 581 browser cases, with 21 explicit skips and two failures.
  B004 records the Studio order timeout, and B009 records the Time Series report width.
  The focused Linux rerun passed the Studio case and reproduced the report width failure.
  The separate Gallery API, contract, and static checks passed after browser CI stopped.
  The complete CI log is `output/playwright/b005-v420-ci-final.log`.

  B004 corrected the order test to use pagination beyond its first 50 records.
  B009 corrected the Time Series action row to wrap on narrow screens.
  Both regressions failed before correction and passed all eight focused cases across four browser projects afterward.
  Final `make music-ci-container` passed, including 583 browser cases, 21 explicit skips, and the Gallery backend checks.
  The current CI log is `output/playwright/b004-b009-ci-final.log`.

  Completion:
  The implementation and required code validation are completed.
  Production deployment and public acceptance are separate operational concerns and do not control B005 closure.
  Existing sealed receipts remain unchanged.

- [x] [B004] (P2) Resolve the WebKit Studio order timeout in the full browser suite.
  The full browser suite timed out in the owner order test at `tests/gallery/studio.spec.mjs:112`.
  The test waited for the created order and its `Open order` button.
  Expected: The owner can open the created order and verify access reissue and logout.
  Validation: The full run had 574 passed tests, 21 skipped tests, and one failure.
  The isolated retry passed with `make music-browser-test MUSIC_BROWSER_ARGS='--project=webkit tests/gallery/studio.spec.mjs:108'`.

  The September 14 Gateway adoption run reproduced this timeout in Linux WebKit.
  That run passed 581 browser cases, skipped 21 cases, and also failed B009.
  The focused Linux rerun passed this Studio case without a source change.

  The API sorts orders by UUID and returns 50 records per page.
  The test assumed that its new order appeared on the first page, despite orders from earlier tests.
  A regression created 51 orders and selected the largest UUID, which reproduced the timeout in isolation.
  The corrected test uses `Load more orders` until the target appears.
  It waits for each response and its rendered records before it requests another page.
  The 51-order setup preserves coverage beyond the first page in an isolated run.

  The application pagination contract and test timeout remain unchanged.
  Validation: The corrected B004 and B009 checks passed all eight cases across four browser projects.
  Final `make music-ci-container` passed, including 583 browser cases and 21 explicit skips.
  The Studio case passed in the full WebKit run in 1.5 seconds.
  The complete log is `output/playwright/b004-b009-ci-final.log`.


- [x] [B003] (P2) Include required site files in the CI image.
  The CI image omitted `config-ui.yaml` and `gallery/studio/` from its build context.
  The site contract tests failed with `ENOENT` for those required public files.
  The image now includes both paths.
  Validation: `make music-ci-container MUSIC_CI_TARGET=site-contract-test` passed all 12 tests.


- [x] [B001] (P1) Align application publication with the current Gateway contract
  Goal:
  Make the application lifecycle obey the current repository deployment policy before production music activation.

  Requirements:
  - Use the current application declaration and sibling Gateway contract.
  - Keep the website on GitHub Pages with the `gh-pages` publication branch.
  - Keep music service configuration in the selected application.
  - Keep shared deployment machinery in Gateway.
  - Leave production execution to the operator.

  Deliverables:
  - Resolve the absent application declaration and local release-helper drift documented in the implementation plan, section 14.
  - Record actual Pages configuration and isolated-host deployment evidence.
  - Provide the canonical operator handoff for F001.

  Validation:
  - Expected: the application has a validated production declaration and the canonical Gateway lifecycle entry points.
  - Initial failure: the lifecycle integration test could not read the absent declaration.
  - The declaration now selects computercat, private media storage, the media route, and the Pages artifact container.
  - Real Gateway release, publication, and deployment plans pass with synthetic inventory and local Git origins.
  - All three public lifecycle commands delegate to Gateway and reject non-default source in isolated Git fixtures.
  - Gateway owns Pages domain and release metadata. The artifact container exports only public site content.
  - The service consumes `MUSIC_TRUSTED_PROXIES` through the declared private-value binding and rejects invalid CIDRs.
  - Final Linux CI passed after these changes, including all Gateway plans and 106 headless browser checks.
  - Both actual container image checks passed.
  - The container test verifies the declared AMD64 image and waits for the service readiness event before HTTP checks.
  - The isolated-host test passed Gateway volume creation, private SSH transfer, AMD64 media validation, and protected HTTP.
  - The test verified retained media after container replacement.
  - The extended host test passed HTTPS through the selected route rendered with Gateway's actual Caddy template.
  - Cookie authorization, CORS, byte ranges, grant removal, and client address limits passed through the proxy.
  - The actual application release passed canonical CI and sealed both artifacts with the isolated Docker host.
  - An exact release retry preserved the receipt and skipped CI and artifact assembly.
  - The exported source bundles, artifact hashes, release tag, and CI receipt passed independent verification.
  - The actual publication command pushed and verified the sealed image through a real isolated TLS registry.
  - Local provider fixtures and Git repositories received the release metadata and immutable Pages artifact reference.
  - An exact publication retry preserved the receipt and skipped artifact publication.
  - Exported registry data and the publication-to-release identity passed independent checks.
  - Actual Gateway foundation and application deployment commands passed on the isolated Linux host.
  - Gateway verified all six declared resources and the Caddy handler.
  - Exact retries kept the service container, desired resource generation, and Pages deployment identity.
  - The Pages HTTPS fixture served the activated Git artifact and its exact release marker.
  - Protected HTTPS media passed anonymous rejection, authorized access, byte ranges, and grant removal.
  - The actual Gateway cleanup playbook and its exact retry passed with an explicit isolated-host profile.
  - Production host, provider, DNS, TLS, and real-recording acceptance remain separate operator gates under F001.
  - GitHub reports `gh-pages` as the current Pages source, with `tyemirov.net` and HTTPS enforced.
  - The owner selected computercat. Gateway inventory maps group `computercat` to `computercat-host`, and read-only SSH checks reached its Docker runtime.
  - Final Linux CI passed after the deployment fixture changes, with 106 browser checks, six intentional skips, and no failures.

- [x] [B002] (P2) Restore the global site filter
  Goal:
  Apply the selected category to the public site sections.

  Requirements:
  - Keep content in `data/site.json`.
  - Connect visible category controls to the shared filter action.
  - Apply the selected category before section rendering.

  Validation:
  - Source review found that the existing filter action sets `currentFilter` and renders all sections without category selection.
  - This behavior predates F001. The catalog migration only changed the argument passed to `renderAll`.
  - Add browser coverage for category selection and clearing before the repair.
  - The initial browser checks failed because the visible category controls were absent.
  - Section and source filters now select content before the card limit, with keyboard focus preserved after selection and clearing.
  - Narrow-screen checks found and corrected overflow from fixed grid widths and hero links.
  - All eight filter checks passed in the final headless Linux CI run.

## Improvements

- [x] [I007] (P1) Update shared repository rules
  Goal: Use the reviewed shared rules before production operations.
  Requirements: Preserve local requirements, issue history, private inputs, and existing lifecycle records.
  Deliverables: Update the approved managed guides and the current issue format.
  Validation: Governor and Git diff checks passed. New local prose passed the scoped language checks.
  Resolution: Updated the managed guides and preserved local rules. Production operations remain separate.


- [x] [I006] (P1) {B012,B013,B014} Use the explicit shared theme control contract
  Goal: Complete the repository part of shared I010.
  Requirements: The conditional footer uses an ordered light and dark cycle. Other footer pages and the album template retain no picker.
  Deliverables: Replace obsolete selectors and declare `tyemirov:theme` as the application storage key.
  Validation: `CI=1 make ci </dev/null` passed, including the load check and 604 browser cases.
  Eight browser cases retained their declared skips.
  Central browser acceptance verified pointer selection, keyboard selection, and reload for every mode.
  Resolution: The ordered cycle preserves the button control. Pages without the initializer option have no picker.

- [x] [I001] (P1) Prepare the current shared footer and theme contract
  Goal:
  Use the current MPR UI contract on every public page before central I009 publication.

  Requirements:
  - Use literal `@latest` for each MPR UI asset.
  - Use one footer initializer with the sectioned menu and shared theme configuration.
  - Obtain project links from `MPRUI.getFooterSiteCatalog()`.
  - Preserve the contact link, catalog content, tracking pixel, and supporting article links.
  - Preserve the gallery and music application behavior.
  - Keep automated music tests silent and headless.

  Deliverables:
  - Convert all 14 footer entry points and their current browser tests.
  - Record the exact shared candidate, local validation, and public observations.
  - Retain final-candidate qualification and operator publication in central I009.

  Validation:
  - Preserve failed real-page menu and theme tests before production changes.
  - Verify every footer at phone and desktop widths.
  - Verify contact links, delayed library initialization, theme changes, and current asset URLs.
  - Run final native Linux CI after the last source change.
  Resolution:
  - Converted all 14 footer entry points to one current initializer and shared stylesheet.
  - Passed all 116 footer and theme checks across four browser projects.
  - Final Linux CI passed with 234 browser checks and 18 engine-specific skips.
  - Lifecycle, artifact, Go race, and media checks passed.
  - Both actual Pages and media image checks passed.
  - Recorded the B069 candidate digests and seven public HTTP observations.
  - Preserved F001 and its existing production acceptance gates.

- [x] [I002] (P1) Reduce portrait prominence on the homepage
  Goal:
  Make the portrait a small secondary part of the introduction.

  Original comment:
  > I dont think such a giant portrait of myself is necessary or is the current design

  Requirements:
  - Keep the introduction and navigation more prominent than the portrait.
  - Remove the full-width portrait block from narrow layouts.
  - Use a compact image with a deliberate crop, or remove the image if the owner selects that design.
  - Verify the result in the existing internal browser tab after the local stack starts.

  Deliverables:
  - A compact profile layout across phone, tablet, and desktop widths.
  - Before and after browser evidence that corresponds to the page shown to the owner.

  Validation:
  - The original annotated page showed a portrait that filled the content width below the introduction.
  - On September 9, the internal browser initially retained the earlier homepage layout.
  - After return navigation, the portrait measured 80 by 80 pixels at a viewport width of 769 pixels.
  - Treat that measurement as partial implementation evidence, not owner acceptance.
  - Verify the portrait at widths of 390, 769, and 1280 pixels, after reload and return navigation.
  - Keep this issue open until the displayed design satisfies the original comment.
  - Current headless checks cover initial load, reload, and return navigation at all three required widths.
  - The served portrait measures 80 by 80 pixels at 390 and 769 pixels.
  - The served portrait measures 112 by 112 pixels at 1280 pixels.
  - Local screenshots and measurements are recorded in `docs/homepage-gallery-validation.md`.
  - The internal browser connection reports "Browser use requires a trusted Node REPL browser service".
  - Historical review status: The required internal-tab review remains open.

  Resolution:
  - On September 23, 2026, the owner confirmed: "i have reviewed the site and it looks great".
  - The owner review satisfies the remaining site design review requirement.
  - Closure uses the recorded implementation and automated validation, plus the owner review.
  - This record update did not run application tests again or validate unrelated working-copy changes.
  - The implementation evidence remains in [Homepage And Gallery Validation](../docs/homepage-gallery-validation.md).

- [x] [I003] (P1) Consolidate the homepage navigation into one compact row
  Goal:
  Keep the five hero links together when the viewport has sufficient width.

  Original comment:
  > I am not sure why do we need two rows of buttons here, it seems like it could have been one

  Requirements:
  - Arrange Writing, Music, Arts, MPR Lab, and the contact link in one row at 769 pixels and wider.
  - Keep the labels readable and the keyboard focus visible.
  - Use a compact phone layout with no horizontal overflow.
  - Keep the contact link beside the other links when sufficient horizontal space remains.

  Deliverables:
  - One shared responsive navigation layout.
  - Browser evidence from the existing internal tab and focused automated coverage.

  Validation:
  - Initial internal-browser inspection showed four buttons followed by the contact button on a second row.
  - After return navigation, all five links shared document position y=302 and measured 40 pixels high.
  - The observed viewport measured 769 by 456 pixels.
  - Verify initial load, reload, and return navigation at widths of 390, 769, and 1280 pixels.
  - Keep this issue open until the owner-visible page meets the requested layout.
  - New browser checks found that `/music` did not load the album scripts through the static test host.
  - The canonical hero link now uses `/music/`.
  - The five links occupy one row at 769 and 1280 pixels after initial load, reload, and return navigation.
  - Phone checks found no horizontal overflow.
  - Keyboard checks verify link order and visible focus in Chromium, Firefox, and WebKit.
  - Historical review status: The required internal-tab review remains open.

  Resolution:
  - On September 23, 2026, the owner confirmed: "i have reviewed the site and it looks great".
  - The owner review satisfies the remaining site design review requirement.
  - Closure uses the recorded implementation and automated validation, plus the owner review.
  - This record update did not run application tests again or validate unrelated working-copy changes.
  - The implementation evidence remains in [Homepage And Gallery Validation](../docs/homepage-gallery-validation.md).

- [x] [I004] (P1) Make Soliloquies Vol. II visible throughout the music catalog
  Goal:
  Show Soliloquies Vol. II consistently on the homepage, music index, and album page.

  Original comment:
  > The SOLILOQUIES VoL II seems to be missing

  Requirements:
  - Use the canonical music catalog for every album presentation.
  - Include the approved cover, all nine track titles, and the correct order.
  - Use the supplied recordings in the local media service.
  - Preserve the private media boundary defined by F001.
  - Diagnose the difference between an already open homepage and a newly loaded page.
  - Verify the served result in the internal browser before reporting that the album is visible.

  Deliverables:
  - A visible homepage card and complete album page for Soliloquies Vol. II.
  - Consistent catalog content after local stack updates, reloads, and return navigation.
  - Evidence for catalog visibility and local playback as separate checks.

  Validation:
  - Initial internal-browser inspection listed Vol. I, Songs of Desire, and Egyptian Nights on the homepage.
  - Vol. II was absent from that initial document.
  - The music index subsequently showed Vol. II with nine tracks.
  - Return navigation then showed Vol. II as the first homepage music card.
  - Determine why the owner retained the earlier page before selecting a repair.
  - Verify all three page entry points against the same served catalog.
  - Run silent headless playback checks for all nine supplied recordings under F001.
  - Keep this issue open until the owner-visible catalog satisfies the comment.
  - A new browser test reproduced an old catalog after an actual history-cache return.
  - The homepage now retrieves the catalog after that return.
  - Catalog requests now require HTTP cache validation.
  - `make local-recordings-test` passed all nine supplied tracks through hls.js and native HLS.
  - All 18 anonymous playlist requests returned HTTP 401.
  - `make up` completed with the current local catalog and existing certificate authority.
  - Historical review status: The internal-tab review and the exact historical tab diagnosis remain open.

  Resolution:
  - On September 23, 2026, the owner confirmed: "i have reviewed the site and it looks great".
  - The owner review satisfies the remaining site design review requirement.
  - Closure uses the recorded implementation and automated validation, plus the owner review.
  - This record update did not run application tests again or validate unrelated working-copy changes.
  - The implementation evidence remains in [Homepage And Gallery Validation](../docs/homepage-gallery-validation.md).

- [x] [I005] (P1) Reduce empty vertical space throughout the homepage
  Goal:
  Make the homepage easier to scan with less scrolling between useful content.

  Original comment:
  > it has a lot of empty vertical space and I am not sure that this empty space is required or usefull

  Requirements:
  - Review the complete page, including the hero, section introductions, cards, actions, and footer.
  - Reduce excessive margins, padding, and repeated introductory space.
  - Keep text readable and controls accessible.
  - Preserve the bottom player and footer without blank space that exceeds their actual height.
  - Coordinate the portrait and navigation layouts with I002 and I003.

  Deliverables:
  - A compact spacing system shared across homepage sections.
  - Before and after screenshots with the viewport dimensions and total page height.
  - Browser coverage for content visibility, overflow, and player placement.

  Validation:
  - The original annotations showed large gaps around the hero links, music action, and gallery entrance.
  - The refreshed internal-browser page measured 3030 pixels high at a viewport width of 769 pixels.
  - Its hero measured 435 pixels high, and the essay section measured 1141 pixels high.
  - The music section started at document position y=2026, and the arts section started at y=2534.
  - Use these observations as a baseline for the complete spacing review.
  - Compare widths of 390, 769, and 1280 pixels with the player hidden and visible.
  - Verify the actual visual result in the internal browser before closure.
  - New browser tests reproduced excessive page height, section gaps, and a footer that covered page content.
  - Homepage sections now use shared spacing values, and the footer stays in the document flow.
  - Essay cards keep their text with less space between labels, titles, descriptions, and actions.
  - Phone layouts show three album covers per row.
  - Page heights decreased from 4918, 3022, and 2627 pixels to 3618, 2520, and 2285 pixels at the three widths.
  - All 24 spacing tests pass across four browser projects, including filtering, contact menu access, and the real album player.
  - With the player visible, the page reserves only its measured height, and the footer stays accessible.
  - The homepage has no player controls. The player checks use the actual album page.
  - Historical review status: The internal-tab review is still open because the computer-use service requires `NODE_REPL_TRUSTED_SERVICES`.
  - The rebuilt local website shows the new spacing with live CDN assets and no browser errors.
  - The published shared UI now supplies the current footer menu under release `4.0.0`.

  Resolution:
  - On September 23, 2026, the owner confirmed: "i have reviewed the site and it looks great".
  - The owner review satisfies the remaining site design review requirement.
  - Closure uses the recorded implementation and automated validation, plus the owner review.
  - This record update did not run application tests again or validate unrelated working-copy changes.
  - The implementation evidence remains in [Homepage And Gallery Validation](../docs/homepage-gallery-validation.md).

## Maintenance

- [ ] [M400R] (P2) Backlog hygiene and archive
  Goal:
  Keep the issue tracker reliable, readable, and focused on active work while preserving resolved history in the appropriate archive.

  Requirements:
  - Cadence: run weekly during active development and before each release cut.
  - Validate section names, identifier prefixes, recurrence suffixes, priority markers, dependencies, and duplicate IDs against the current `issues-md-format.md`.
  - Reconcile stale statuses, duplicate issues, broken references, obsolete instructions, and entries filed in the incorrect section.
  - Before archival, update source documents with durable results from each resolved non-recurring issue.
  - Preserve the complete issue entry and its ID in the repository archive.
  - Keep active, blocked, planning, and recurring entries visible in `ISSUES.md`.

  Deliverables:
  - Normalized `ISSUES.md` structure and statuses.
  - Updated archive with complete entries removed from the active tracker.
  - A short `Last run:` note summarizing the cleanup and any follow-up issues filed.

  Validation:
  - Read `ISSUES.md` after edits and confirm that each issue is in the correct section.
  - Confirm that each issue has a unique section-aware ID.
  - Confirm recurring entries remain open and keep the `R` suffix.
  - Confirm no active, blocked, recurring, or planning work was archived.

- [ ] [M401R] (P2) Polish open issues
  Goal:
  Keep unresolved work executable by making each open issue concrete, ordered, and testable.

  Requirements:
  - Cadence: run weekly during active development and before handing a repo to automated execution.
  - Review every unresolved non-recurring issue for missing context, dependencies, repro steps, acceptance criteria, and validation expectations.
  - Make priorities concrete and make sure that each open issue has actionable deliverables.
  - Merge duplicate open issues or add explicit dependency links when separate entries must remain.
  - Do not close or implement issues as part of this polish pass unless that work is separately requested.

  Deliverables:
  - Open issues with enough detail for a person or agent to execute without rediscovery.
  - New or updated dependency markers where ordering matters.
  - A short `Last run:` note listing the number of issues polished and any blockers found.

  Validation:
  - Sample the open entries after the pass and confirm each has clear next actions and validation expectations.
  - Confirm that no recurring runbook has a closed status.
  - Confirm duplicates were merged or explicitly cross-referenced.

- [ ] [M402R] (P2) Architecture and policy review
  Goal:
  Catch architecture, policy, and workflow drift before it becomes hidden maintenance debt.

  Requirements:
  - Cadence: run monthly, before large refactors, and after major framework or runtime changes.
  - Review the codebase, docs, and workflow against `AGENTS.md`, `POLICY.md`, stack guides, and the current architecture notes.
  - Look for drift from forward-only contracts, edge-validation boundaries, smart-constructor usage, testing policy, and module ownership.
  - Classify each finding by its requested outcome. Record concrete scope, priority, and validation.
  - Close the pass with a no-action note only when the review finds no actionable drift.

  Deliverables:
  - Correctly classified issues for each actionable architecture or policy drift finding.
  - Updated notes on areas reviewed and areas intentionally left unchanged.
  - A short `Last run:` note with the review scope and outcome.

  Validation:
  - Confirm every finding is represented as an issue with owner-readable context and validation criteria.
  - Confirm no implementation changes were mixed into the review runbook unless separately requested.
  - Confirm all recurring runbooks remain open.

- [ ] [M403R] (P1) Dependency and security audit
  Goal:
  Keep third-party dependencies, runtime versions, and security-sensitive configuration within the current supported contract.

  Requirements:
  - Cadence: run weekly for active apps and before each release cut.
  - Inspect package managers, lockfiles, language toolchains, container bases, and generated clients for known vulnerabilities or stale direct dependencies.
  - Review auth, secret, CORS, CSP, SQL, network, and service-authorization configuration for drift from the current contract.
  - Prefer current supported dependencies.
  - Do not add compatibility shims for obsolete dependency behavior.
  - File each actionable vulnerability, unsupported runtime, or security-contract gap under its outcome-based issue section.

  Deliverables:
  - Documented audit commands or data sources used for the pass.
  - Updated issues for each actionable dependency or security finding.
  - A short `Last run:` note with clean result or follow-up issue IDs.

  Validation:
  - Rerun the repository-native audit, lint, or dependency checks used for the pass.
  - Confirm every finding is either filed, fixed under a separate issue, or explicitly marked not applicable with evidence.
  - Confirm no secrets or private payloads were written into the tracker.

- [ ] [M404R] (P1) CI, release, and artifact health
  Goal:
  Keep the repository's validation, release, publication, and generated artifact surfaces trustworthy.

  Requirements:
  - Cadence: run before every release, publish, or deploy, and weekly for critical services.
  - Verify repository-native CI, lint, format, coverage, release, publish, Docker image, Pages, and artifact workflows still match the documented contract.
  - Do a check of generated artifacts, release tags, published images, and Pages outputs for source-to-public drift.
  - File concrete follow-up issues for failing gates, stale artifacts, missing release prerequisites, or undocumented workflow changes.
  - Do a production deployment only when the operator explicitly requests it.

  Deliverables:
  - Recorded gate status and artifact surfaces inspected.
  - Follow-up issues for each reproducible CI, release, publish, or artifact drift problem.
  - A short `Last run:` note with commands run and any skipped surfaces.

  Validation:
  - Use repository-native `make` targets or documented release helpers for checks.
  - Confirm release and deployment ownership boundaries remain separate.
  - Confirm public or published artifacts match the intended source revision when that surface is inspected.

- [ ] [M405R] (P1) Code contract and static hygiene
  Goal:
  Keep source contracts explicit, current, and statically guarded against policy drift.

  Requirements:
  - Cadence: run monthly and before large refactors.
  - Scan for dead code, unused exports, duplicated literals, silent fallbacks, legacy aliases, compatibility reads, and zero-but-invalid domain states.
  - Do a check of static analysis, coverage, schema, and contract guards that prevent drift.
  - File each concrete violation under its outcome-based issue section.
  - Keep only the current canonical contract.
  - Preserve obsolete behavior only when a current product requirement explicitly specifies it.

  Deliverables:
  - Issue entries for each actionable static hygiene or contract violation.
  - Notes on static tools, searches, and contract guards used during the pass.
  - A short `Last run:` note with clean result or follow-up issue IDs.

  Validation:
  - Rerun the relevant static checks, contract tests, or repository searches used to identify drift.
  - Confirm every finding has a narrow follow-up issue and does not duplicate existing backlog work.
  - Confirm no implementation changes were mixed into the audit unless separately requested.

- [ ] [M406R] (P1) Production drift and health
  Goal:
  Detect drift between runtime state and the intended repository contract.

  Requirements:
  - Cadence: run weekly for deployed services and after each publish or deploy.
  - Compare current source, runtime configuration, published images, public routes, scheduled jobs, and health checks for drift.
  - Inspect real operator-facing surfaces rather than assuming merged source is deployed.
  - File follow-up issues for stale images, stale Pages output, missing routes, failed monitors, invalid production config, or undocumented runtime differences.
  - Stop before production deploy or destructive operator actions unless the operator explicitly requests them.

  Deliverables:
  - Recorded source revision, public artifact, route, image, or health surfaces inspected.
  - Follow-up issues for each source-to-runtime drift finding.
  - A short `Last run:` note with evidence links or commands used.

  Validation:
  - Verify inspected production or public surfaces directly where access is available.
  - Confirm any deploy-required finding is filed with the exact publish/deploy boundary and owner.
  - Confirm no production state was changed by the audit unless explicitly requested.

- [ ] [M407R] (P2) Documentation and runbook hygiene
  Goal:
  Keep durable documentation and runbooks aligned with the current behavior users and operators actually rely on.

  Requirements:
  - Cadence: run before release cuts and after merge bursts that change user-facing or operator-facing behavior.
  - Review README, ARCHITECTURE, PRD, CHANGELOG, docs, runbooks, setup guides, and local workflow notes for stale behavior or missing new contracts.
  - Review changed English technical prose against `.mprlab/AGENTS.DOCS.md`. Use `.mprlab/AGENTS.STE.md` only for explicitly required formal compliance.
  - Add approved repository terms to `.mprlab/TERMINOLOGY.md`.
  - Update docs when closed issues changed durable behavior, public APIs, operator workflows, release semantics, or deployment expectations.
  - Remove or rewrite stale instructions instead of preserving obsolete alternatives.
  - File separate issues for documentation gaps that require product or implementation decisions.

  Deliverables:
  - Updated documentation or filed follow-up issues for each gap.
  - A short `Last run:` note listing docs inspected and changes made.
  - Cross-references from archived issue history to durable docs when useful.

  Validation:
  - Review changed prose against its sources, repository terminology, and the applicable documentation contract.
  - For explicitly selected formal STE scope, run the skill `prepare-ste-reference` script and use its verified official PDF.
  - For that formal scope, run the skill `check-ste` script on each changed document or section.
  - Within that formal scope, review the changed text against Part 1 writing rules and the Part 2 dictionary.
  - Confirm that the producing agent completed the applicable review without end-user work.
  - Do a check of links, command names, paths, and public contract descriptions changed by the pass.
  - Confirm docs describe the current canonical path only.
  - Confirm issue archive and active tracker references remain consistent.

## Features

- [x] [F001] (P1) Add private HLS music playback to the personal website
  Goal:
  Play complete songs on the website through an owner-operated media service with temporary cookie authorization.

  Status: Implementation, private package preparation, and required code validation are completed.
  B001 and B005 are closed.
  A36 records separate production execution and public acceptance, which do not control F001 closure.

  Requirements:
  - Implement [the implementation plan](../docs/private-hls-implementation.md), including its acceptance matrix and operator boundaries.
  - Use one canonical music catalog in `data/site.json`.
  - Authorize playlists, initialization files, and segments before each media response.
  - Keep original recordings and media packages outside public website artifacts.
  - Use native HLS and hls.js through the same current media contract.
  - Start with generated audio and integration-first evidence.
  - Use Playwright-managed headless browsers with muted audio for automated tests.
  - Keep desktop browsers outside the test workflow.
  - Provide a Linux container that runs the full CI suite.
  - Complete B001 before production readiness.

  Deliverables:
  - Provide the Go service, offline package commands, player, catalog migration, and accessible controls.
  - Provide focused Make targets, browser coverage, package validation, and the operations runbook.
  - Record local, publication, deployment, and live acceptance separately.
  - Record physical mobile testing as not feasible, with no pending acceptance action.

  Validation:
  - Complete the code milestones and record acceptance results A01 through A35 from the implementation plan.
  - Record A36 separately as production acceptance outside issue closure.
  - Preserve the expected failing integration results before production behavior changes.
  - Run the final repository CI after the last stack change.
  - Current evidence: [implementation validation](../docs/private-hls-validation.md) records the package, HTTP, and browser results.
  - The earlier Safari check is historical evidence only, and remote automation is off.
  - The current workflow excludes SafariDriver and physical devices.
  - Chromium, Firefox, and automated WebKit passed catalog, playback, recovery, and authorization checks.
  - `make music-ci-container` passed the full Linux CI suite with 106 browser checks and six intentional configuration-specific skips.
  - The 15-minute generated-audio load run completed all 100 listeners with zero errors and p95 grant latency of 34 milliseconds.
  - The Chromium hls.js check started playback in 459 milliseconds at 10 Mbps and 100 milliseconds of emulated latency.
  - These local results do not establish computercat capacity or production network behavior.
  - Repeated WebKit resume checks exposed an initial seek race. hls.js now owns its start position, and ten repeated checks passed.
  - Browser tests use muted audio and preserve real media decoding and playback progression.
  - The request log audit found an absent public track ID. The new HTTP integration case failed before the correction.
  - Structured request logs now include known track identity and exclude cookie, grant, asset, and private-path values.
  - Browser acceptance also verifies actual album navigation, footer contact, and the player's live-region attributes.
  - Final Linux CI passed after the acceptance audit, including 14 Go integration cases and 106 browser checks.
  - The offline activation command and pinned Linux container smoke test passed.
  - The [operations runbook](../docs/private-hls-operations.md) describes current local commands and production prerequisites.
  - The owner supplied the Music share. All 41 website tracks have local WAV candidates.
  - SoundOn lists six releases with 50 tracks. Four missing Volume II WAV files were exported from Suno.
  - All 50 mapped source WAV files pass full decode. All 41 website tracks use validated private HLS packages.
  - All 82 real-recording browser checks passed: 41 tracks through native HLS and 41 through hls.js.
  - A31 uses automated checks. The owner requires silent headless tests, with no manual listening gate.
  - Physical mobile acceptance is not feasible and is excluded from completion gates by the owner.
  - Final code validation after B005 passed `make music-ci-container`, including 583 browser cases and 21 explicit skips.

- [x] [F002] (P1) Implement the gallery owner and visitor workflows
  Current implementation: The [redesign record](../docs/redesign-implementation.md) contains Studio, contract, routing, and article evidence.
  The published shared UI release now supplies nested authentication configuration.
  Goal:
  Provide a working gallery for image uploads, arrangement, exhibits, purchases, and full-resolution file delivery.

  Original comment:
  > We need to actually dug up the notest and implement the gallery

  Requirements:
  - Use the owner clarification about image uploads, arrangement, purchases, collections, and exhibits.
  - Treat `gallery/OPERATING-PLAN.md` as a proposed replacement plan, not the recovered historical plan.
  - Provide authenticated owner access for image uploads and metadata changes.
  - Keep originals private and generate separate public preview images.
  - Support saved drafts, image arrangement, preview, and explicit publication.
  - Store artworks once and reference them from independently ordered collections and dated exhibits.
  - Provide artwork detail views and keyboard-accessible image navigation.
  - Verify payment on the server before protected file delivery.
  - Provide order records, receipts, expiring download links, and authorized link renewal.
  - Include the required gallery services in local orchestration with gHTTP and persistent storage.
  - Track sale masters, prices, license terms, and production activation in the separate operations record.

  Deliverables:
  - The working owner Studio, public gallery, order service, and protected download service.
  - One canonical content model and a bounded migration of the existing four artworks.
  - Integration coverage for uploads, arrangement, publication, purchases, and delivery.
  - Separate local, payment-provider, and production acceptance records.

  Validation:
  - Internal-browser review opened a gallery with one closed exhibit, The Third Act, and four artwork cards.
  - The page showed basket actions and a Collection section assembled from exhibits.
  - The current operating plan states that owner uploads and protected delivery require implementation.
  - A plan document and homepage previews do not satisfy this implementation request.
  - Upload images, change their order, reload saved drafts, and publish one complete catalog candidate.
  - Reuse an artwork in two exhibits without changing its collection order.
  - Verify purchase and exact file delivery through the local provider integration tests.
  - Track PayPal sandbox qualification in the separate operations record.
  - Reject unpaid, expired, and revoked download requests, including duplicate payment events.
  - Verify all flows in the internal browser and through deterministic integration tests before closure.
  - The canonical model migration passed 48 gallery browser checks across four browser projects.
  - Collections and exhibit sections refer to one root artwork catalog with independent order.
  - The old embedded shape and unverified sale claims were removed.
  - The Pages container, artifact rejection checks, and local preparation checks passed.
  - Private asset, draft, and publication HTTP tests now pass with the race detector.
  - The executable passes OpenAPI validation and the shared public catalog validator.
  - Focused Linux API, OpenAPI, and Go static checks pass with network access disabled.
  - Published `mpr-ui@latest` resolves to `3.11.11` and rejects the required nested provider configuration.
  - Historical review status: Browser authentication requires the shared library release before integration can continue.
  - Order creation now preserves server prices, private revisions, and idempotent retries.
  - Concurrent requests and a lost response after restart preserve one provider capture.
  - Verified events require the correct order, merchant, currency, and amount before entitlement creation.
  - Buyer cancellation persists after restart and cannot hide a capture or its uncertain result.
  - Verified refunds revoke access before or after completion.
  - Completion events received after a refund cannot make access active again.
  - Protected downloads preserve purchased bytes after catalog changes and service restart.
  - Download grants expire after ten minutes and permit authorized renewal without a new purchase.
  - Refunds reject existing download grants, conditional requests, and renewal requests.
  - The user selected `vadym@tyemirov.net` as the Studio owner email.
  - The service processes stored verified events after provider outages and restart through a persistent retry schedule.
  - Verified events supply provider associations after lost creation or capture responses without another payment capture.
  - Receipt processing preserves order access during email failures and uses a persistent retry schedule after restart.
  - Pinguin status requests retain the accepted notification ID without another receipt submission.
  - The buyer order page verifies purchased bytes and keeps authorization outside URLs and browser storage.
  - Gallery and buyer checks pass 76 browser cases, including refunds, cancellation, expired grants, and private state removal.
  - The Pages container includes the buyer page and rejects invalid API configuration.
  - Checkout uses server prices and preserves request identity after a lost creation response.
  - The buyer must keep the access code and accept the purchase terms before the page shows payment controls.
  - Gallery, checkout, and buyer order checks pass 100 browser cases, with the pending Studio test excluded.
  - The artifact and Pages container checks pass with the checkout files included.
  - Owner order pages support email and status filters with bounded cursor pages.
  - Access reissues require the verified buyer email and keep one audit record across concurrent retries and restart.
  - Access reissue keeps unpaid and revoked download restrictions.
  - The owner HTTP checks and the 52 buyer and checkout browser cases pass.
  - The Studio interface now provides owner order details and verified access reissue.
  - The CLI now creates validated database snapshots and restores them into new paths.
  - Recovery tests keep draft revisions, purchased bytes, receipt state, publication archives, and access audit records.
  - Invalid sources, schema changes, broken foreign keys, and existing destination journals prevent restoration.
  - Backup recovery passes through the CLI and restored HTTP service on the native host and in the Linux container.
  - `make up` now starts the gallery API through gHTTP with the existing certificate authority and an independent local signing key.
  - The local integration test verifies draft revisions and original private image bytes after shutdown and restart.
  - The test also verifies owner access, origin restrictions, and separation from public website files.
  - The focused duplicate-port test passes, and the running website and both APIs pass HTTPS checks.
  - The local gallery uses `--payments=paypal` and `--receipts=pinguin` with persistent local provider implementations.
  - The mail executable receives a receipt from the real gallery API and keeps its contents after restart.
  - `make local-receipts` provides inspection through the published Pinguin gRPC interface.
  - Local lifecycle tests verify the mail container, stored message, inspection command, and persistent API key after restart.
  - The local payment provider stores orders, approvals, captures, and completed payment events in SQLite.
  - All three local tests pass, including browser checkout, keyboard approval at phone width, stored receipts, and purchased file downloads.
  - An approved local payment can complete after restart, while forged payment events and unauthorized approval origins fail.
  - Shutdown keeps payment records, service keys, and the private provider certificate.
  - Verified full and partial reversals now revoke purchase access through the refund resource contract.
  - Reversal tests verify existing download links, delayed completion, lost capture responses, and stored retries after restart.
  - The complete native API suite passes, and focused reversal and executable checks pass in the Linux container.
  - Live email delivery and provider acceptance still require qualification.
  - The production gallery image now packages the canonical public catalog and referenced images with its executable.
  - The AMD64 container test verifies owner authorization, publication image bytes, and saved drafts after container replacement.
  - The manifest declares the gallery image, retained data volume, HTTP capability, HTTPS route, and public readiness check.
  - Gateway accepts its release, publication, and deployment plans in the isolated repository fixture.
  - All three local tests pass after the image build-context change, including the complete purchase workflow and data after restart.
  - The production service disables payments and receipts until provider configuration and qualification are completed.
  - The user supplied the public Google OAuth web client ID from project `temirov`.
  - The manifest now declares `gallery-auth` with that client reference and the fresh gallery signing key.
  - Gateway accepts all three lifecycle plans with that tenant declaration in the isolated fixture.
  - The supplied client export includes the production website origin but excludes `https://localhost:8443`.
  - Local Google login needs that authorized origin, and browser-facing TAuth routing still requires qualification.
  - The CI image now includes local orchestration source, and its local preparation and Pages artifact checks pass without network access.
  - Qualification scripts now include both service images and gallery HTTPS, authorization, catalog, and persistence assertions.
  - Publication and deployment preflight checks reject the old release because its gallery image is absent.
  - Historical review status: Complete qualification still requires internal browser review, live provider acceptance, and a new sealed release.
  - The Studio test no longer requires password login, which the owner workflow does not require.
  - The earlier published config loader rejected nested Google configuration with `config-ui.yaml missing auth.googleClientId`.
  - The published shared UI now resolves to `4.0.0`, and Studio uses its nested provider configuration.
  - All 36 Studio browser checks pass, including owner isolation, uploads, arrangement, conflicts, export, access reissue, and logout.
  - Shared session recovery preserves unsaved edits, and unapplied editor changes require an explicit discard choice.
  - The local stack includes TAuth and passes all three checks with persistent TAuth and gallery volumes.
  - The final redesign `make ci` checkpoint passed with 491 browser passes, 21 configuration-specific skips, and no failures.

  Resolution:
  - On September 23, 2026, the owner confirmed: "i have reviewed the site and it looks great".
  - The owner review satisfies the remaining site design review requirement.
  - Closure uses the recorded implementation and automated validation, plus the owner review.
  - This record update did not run application tests again or validate unrelated working-copy changes.
  - The redesign record reports 36 Studio checks and a final CI result of 511 browser passes.
  - Provider qualification and production activation remain in [Gallery Operations](../docs/gallery-operations.md).
  - Site design approval does not establish a live payment, receipt delivery, or production deployment.

## Planning
