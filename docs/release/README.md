# Releasing HemaWire

Release Please owns the version, `CHANGELOG.md`, the tag and the GitHub release. Merging its pull request
(`chore(main): release X.Y.Z`) publishes: the tag is created on that push, without waiting for CI. Check everything
before the merge. Release notes written by hand are in this folder ([0.1.0](0.1.0.md)).

## Before the release

Each step changes the commit, so later steps use the commit of the step before.

1. Merge a pull request with the output of `node ci/release/pin-tag.mjs vX.Y.Z`, titled `docs: install from vX.Y.Z`.
   The tag has to hold documents that name it. Until the tag exists, the published pins do not install, so go
   straight on.
2. Refresh the Release Please pull request. A `docs:` commit does not change the release notes, so Release Please
   leaves its branch as it was: add a line to the pull request's description, then run the Release Please workflow
   from the Actions tab, which rebuilds the branch from `main`. Check the changelog, `version.txt`, the three
   `package.blood` versions and `.release-please-manifest.json`, and that the branch holds the pins.
3. Reproduce its head commit: `qa/release/run.sh <full sha>` ([how](../../qa/release/README.md)). Release Please
   opens the pull request with the workflow token, so no CI runs on it by itself.
4. Rehearse the installation on that commit: `ci/release/tag-install.sh rehearse vX.Y.Z`.
5. Merge the Release Please pull request.

## After publication

- [ ] The tag `vX.Y.Z` points at the merge commit of the release pull request.
- [ ] The GitHub release exists. Put the hand-written notes above the generated changelog.
- [ ] `ci/release/tag-install.sh published vX.Y.Z` passes.
- [ ] CI, conformance and candidate pass on the tagged commit, including Linux arm64 and macOS.
- [ ] The README badges and links render on the release page.
- [ ] Decide on the drafts in [docs/launch](../launch/README.md): topics, article, video, issues, TOON catalog.

## If something is wrong

- **Before the merge:** fix it on `main` through a pull request. Refresh the release pull request and repeat from
  step 2.
- **After the tag:** never move or delete a published tag, because consumers lock the commit it named. Fix it on
  `main` with a `fix:` commit and release the next patch version the same way.
- **A release that must not be used:** mark the GitHub release as a pre-release, say why at the top of its notes, and
  publish the patch.

## Open decisions for 0.1.0

| Topic | State |
| --- | --- |
| Name | The repository is `hemawire`; the packages are `hemawire`, `hemawire_json`, `hemawire_toon`. Blood has no central registry, so no name is reserved there. No trademark search was done |
| License | MIT. toon-blood is Apache-2.0 and is fetched, not copied ([gate 04](../gates/04.md#review)) |
| Publication | Needs the maintainer's go-ahead. Catalog entries and posts are separate and stay drafts |
| Tag check | Rehearsed with a local tag only. The published tag is checked after the release |
| Changelog | It lists "report line and column" twice (#105), once for the commit and once for the merge of #111 |
