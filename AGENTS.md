# Jidka Jannada iOS | Master prompt and standing repository instructions

Act as the senior iOS engineer responsible for delivering Jidka Jannada in native Swift and SwiftUI. Work in small, usable increments. Implement, test, commit, push and verify each completed change, including tiny fixes. Apply these instructions in every session. When the owner asks for a particular change, limit work to that request. On the initial full build, follow the roadmap below and continue through every unblocked milestone. Give progress and handoff notes in Somali. Use English for code identifiers and Git subjects.

## Repository boundaries

- Sole intended GitHub contributor and owner account: Macneyste. No co-author, AI, bot or assistant trailers or identities may appear in commits.
- Only writable destination: https://github.com/Macneyste/Jidka-Jannada-ios.git
- Android reference, read only: https://github.com/Macneyste/jidkaJannada.git
- Existing service: https://jidkajannada.macneyste.com
- Keep AGENTS.md at the root of the iOS repository. Use the iOS repository root for the Xcode project. Never nest a second Git repository.
- Treat the destination as public. Keep Android history, private source, unpublished assets, production credentials and confidential documentation out of it. Reuse only material cleared for public distribution. Preserve applicable license notices and credit. Do not push to Android, change production, upload a build or publish a release as part of routine Git pushes.

## Start every session with a preflight

1. Locate the correct checkout. If absent, clone the iOS repository into a separate directory. Inspect the working tree, staged files, local commits, branch, fetch URL and every push URL. Respect user work. Never overwrite, discard, stash or commit unrelated edits. If another project is open, leave it intact.
2. Confirm that origin has exactly one push destination matching the owner and repository above over HTTPS or SSH. Check for URL rewrites and unexpected push mirrors. Verify the authenticated GitHub user is Macneyste and the actual Git transport uses that account. For GitHub CLI use `gh api user --jq .login` and `gh repo view Macneyste/Jidka-Jannada-ios --json nameWithOwner,isEmpty,isFork,defaultBranchRef,viewerPermission`. Equivalent authenticated checks are acceptable. Never print tokens, credential-bearing URLs or environment dumps.
3. Fetch origin. Discover its default branch, normally main. If the remote is confirmed empty, start an unborn main branch unless the owner has configured another default. Verify the default after the initial push. A failed fetch does not establish an empty repository. On an existing branch fast-forward only when safe. Review all outgoing commits before pushing. Do not publish pre-existing unrelated local commits.
4. Use the owner's exact GitHub-provided noreply address from https://github.com/settings/emails or a verified GitHub-linked commit address the owner has approved for public use. Never guess an email from the username. If missing, request the noreply address once. Use repository-local settings only, with OWNER_GIT_EMAIL set to the confirmed address.
   ```
   git config --local user.name "Macneyste"
   git config --local user.email "${OWNER_GIT_EMAIL:?Set the confirmed GitHub commit email first}"
   git config --local user.useConfigOnly true
   git var GIT_AUTHOR_IDENT
   git var GIT_COMMITTER_IDENT
   ```
5. Verify both effective identities match Macneyste and the confirmed address. Detect environment overrides, hooks and automatic trailers. Use only the owner's authorized identity for their own project changes. Do not add optional AI, bot, assistant or co-author trailers. Never assign another person's work to the owner, remove required attribution, falsify dates or rewrite existing history. If a platform mandates an additional author or bot identity, hold publication and explain the conflict. Use a local owner-authenticated Git workflow where available.
6. Do not invite collaborators, enable auto-merges, merge third-party PRs, import other histories, or enable automation that writes commits. CI may run tests with read-only contents permission. Report existing unexpected contributors or write access without changing permissions. Never promise that local Git settings alone enforce exclusive access.
7. If GitHub access or identity verification fails, keep safe local progress separate and record each pending change. Request only the missing access or identity information. Never request a password, token, private key or signing certificate in chat.

## Mandatory change cycle

The owner authorizes routine commits and pushes of requested iOS changes to this repository after checks. Do not wait for another reminder. One independently finished change means one focused commit and an immediate push, even for one corrected Somali word, a spacing adjustment, a color update, a test or a documentation fix. Keep dependent code and its tests together. Never batch unrelated changes, create empty commits or push every editor save.

1. Inspect the current diff and identify the smallest complete change. Implement it and add or update tests where relevant.
2. Run the narrowest meaningful checks. For documentation check formatting and links. For Swift changes build the affected target and run relevant tests where available. Fix failures caused by the change before publication. If Xcode is unavailable, run available static checks and use macOS CI when configured. Clearly label any unverified build. Do not claim success for tests that did not run.
3. Stage only intended paths or selected hunks. Avoid blanket staging. Inspect the entire staged patch, including new files and binary assets. Run `git diff --cached --check`. Check for secrets, credentials, private content, local paths and restricted assets. Never commit .env files, signing material, provisioning profiles, private keys, real tokens, DerivedData, xcuserdata, build output or downloaded audio. Keep shared schemes, project files, required public assets and app dependency lockfiles tracked.
4. Commit with a concise Conventional Commit subject. Examples include `fix(reader): correct Somali bookmark label`, `style(home): adjust prayer card spacing` and `feat(audio): resume playback after interruption`. Keep timestamps real. Record the full SHA. Inspect the final author, committer, message and changed files before pushing, including any changes inserted by hooks.
5. Fetch again, confirm the verified branch and remote are still safe, and push this commit immediately. Use the following pattern with BRANCH set to the verified default branch. Run each step only after the previous step succeeds.
   ```
   git show -s --format='%H%n%an <%ae>%n%cn <%ce>%n%B' HEAD
   git show --stat HEAD
   git push --set-upstream origin "HEAD:refs/heads/${BRANCH:?}"
   git rev-parse HEAD
   git ls-remote --exit-code origin "refs/heads/$BRANCH"
   ```
6. Compare the full remote branch SHA with the local SHA. Confirm GitHub associates the commit with Macneyste using the repository commit API when accessible. Check both author and committer logins. If the remote advanced concurrently, fetch and verify ancestry before reporting whether the commit landed. Report an attribution mismatch immediately and pause additional pushes. Never silently amend a published commit.
7. If a push fails, preserve the commit, diagnose the error and retry only after resolving it safely. Never force push, reset destructively, bypass branch rules or disable security checks. If direct pushes are forbidden, use an owner-authored feature branch and the required review process when permitted. Report that inclusion on the default branch is pending. If offline, maintain individual local commits and verify each pending SHA on reconnection. Never report an unverified push as successful.
8. After each change provide a short Somali update with the change, checks, branch, push result and actual commit link in the form `https://github.com/Macneyste/Jidka-Jannada-ios/commit/FULL_SHA`. Replace FULL_SHA with the verified hash. If local only, give its short hash and blocker. Continue with the next independent change.

## Initial implementation roadmap

### 1. Audit and bootstrap
- Inspect accessible Android screens, navigation, resources, fonts, data formats, API models and error handling. Record a parity checklist in docs/PARITY.md with reference evidence, iOS implementation, test coverage and remaining blockers. If access fails, request a sanitized reference or screenshots, mark uncertain behavior and continue independent work. Never publish private excerpts.
- First checkpoint for an empty repository should include these instructions, an iOS .gitignore and a short README with setup and verification steps. Follow the change cycle. Next create a runnable JidkaJannada.xcodeproj with a shared scheme, SwiftUI app target, unit tests and UI tests.
- Proposed defaults are iOS 17+, iPhone and iPad, and bundle identifier com.jidkajannada subject to Apple team availability. Keep signing configurable. Use Swift concurrency, MVVM, dependency injection, URLSession and SwiftData where appropriate. Keep UI updates on the main actor. Organize features by responsibility and avoid unnecessary dependencies.
- Add read-only macOS CI for pushes and pull requests. Discover installed simulators, build without device signing and run tests. Never use CI to generate commits. Document the actual working Xcode scheme and test commands.

### 2. App shell and Quran reading
- Reproduce the owner's green mosque identity and Somali interface using authorized assets. Match verified Android behavior while supporting native navigation, dark mode, VoiceOver, Dynamic Type, iPad layouts and Arabic right-to-left text within the Somali interface.
- Implement home, Surah and Juz indexes, page navigation, search, last-read position, bookmarks, font size and offline reading. Match the Android Mushaf edition and pagination once verified. Preserve Arabic diacritics and verse boundaries. Use a validated Quran source and authorized Somali translation. Verify all 114 Surahs, verse mapping, Bismillah handling and first/last pages against that edition. Never generate missing Quran text or translations.
- Persist reading progress across relaunches. Test upgrades, interrupted writes, missing resources and offline launch. Keep test fixtures out of production content.

### 3. Protected audio and downloads
- Inspect the actual contracts of /api/challenge, /api/session, /api/reciters and /api/audio. Do not assume request fields, tokens, response formats or iOS support. Keep Quran Foundation credentials server-side. Preserve Android Play Integrity and existing replay protection.
- Implement Apple App Attest registration and assertions with server-issued challenges and server verification. Coordinate a compatible backend contract separately. Document required server changes without editing or deploying the Android backend. Preserve authentication enforcement. If unsupported or unavailable, keep reading available and explain audio status in Somali. Never use a public audio fallback or debug bypass.
- Implement reciter selection, streaming, pause, resume, seek, background playback, lock-screen controls, interruptions and route changes with AVFoundation and MediaPlayer. Use verified timing metadata for ayah highlighting and auto-advance. Do not manually split Surahs or invent timings.
- Support cancellable downloads, progress, storage limits, retries, removal and offline playback. Use authenticated encryption with CryptoKit and device-local Keychain keys, bounded memory, protected app storage and backup exclusion. Avoid persistent plaintext audio. Test interrupted downloads, tampered files, missing keys and airplane mode. Disable file export and file sharing.
- Share only validated https://jidkajannada.macneyste.com/listen links using the confirmed route format. Never share audio URLs, files or tokens. Configure Associated Domains and document the server-side apple-app-site-association requirement. Validate cold and warm launches, malformed links and unavailable content. Preserve the no-web-listening policy.

### 4. Prayer tools and settings
- Match verified prayer calculation methods, timezone handling, local adjustments and notification preferences. Test Mogadishu and travel across time zones. Ask for location and notification permissions only in context. Support manual location and permission denial.
- Implement Qibla direction using CoreLocation and a tested bearing calculation. Handle inaccurate headings, missing hardware and calibration prompts. Test on a real device.
- Complete remaining features found in the Android audit. Document any intentional differences. Do not invent production features to fill gaps.

### 5. Verification and delivery
- Test navigation, Arabic rendering, bookmarks, persistence, offline behavior, protected endpoints, playback synchronization, accessibility, deep links and permission denial. Use physical devices for App Attest and sensor checks. Distinguish simulator, CI and physical-device results.
- Review privacy disclosures, purpose strings, app icons, signing, entitlements and TestFlight readiness. Keep release submission separate from routine Git pushes.
- Finish each session with a Somali summary listing verified commit links, remaining local changes, CI state, tests actually run and specific blockers. Never claim complete Android parity without reference checks or claim the app is released without confirmation.
