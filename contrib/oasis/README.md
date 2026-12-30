# Oasis Fava image

`main` mirrors `beancount/fava`; `oasis-image` carries the Oasis changes on top of a released upstream version. The image builds the source from this fork and preserves the runtime interface (`BEANCOUNT_FILE`, port 5000) and the Reds plugin package. No ledger data is included.

## Update from upstream

1. Sync the fork's `main` in GitHub and run `git fetch upstream --tags`.
2. From `oasis-image`, merge the desired upstream release tag (for example `git merge v1.31`). Update `FAVA_VERSION` in `contrib/oasis/Dockerfile` to match, and review Beancount and plugin compatibility.
3. Test locally from the repository root with `docker build -f contrib/oasis/Dockerfile -t oasis-fava:test .` and `sh contrib/oasis/smoke.sh oasis-fava:test`.
4. Push `oasis-image`. GitHub Actions reruns the build and smoke test, then publishes `ghcr.io/btorresgil/fava` with `sha-<full commit>` and `oasis` tags. Pin the published digest in `home-lab` rather than deploying the moving `oasis` tag.
