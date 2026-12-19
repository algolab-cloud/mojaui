# The Playwright container for MojaUI's browser tests (plan 8.6).
#
# Screenshot baselines are made and compared only here, so they never depend on
# the fonts and the renderer of a developer's machine. The image carries the
# browsers of the pinned Playwright version and the e2e npm packages; the
# suite itself is mounted at run time by scripts/e2e-docker.sh.
#
# Build it through the script, which passes the version pinned in
# e2e/package.json and refuses a mismatch.
ARG PLAYWRIGHT_VERSION=1.66.1
FROM mcr.microsoft.com/playwright:v${PLAYWRIGHT_VERSION}-noble

# Packages live one level above the mounted suite (/opt/e2e/suite), so Node
# finds them by walking up from the suite's files.
WORKDIR /opt/e2e
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund && npm cache clean --force

ENV MOJA_E2E_CONTAINER=1
WORKDIR /opt/e2e/suite
ENTRYPOINT ["node", "/opt/e2e/node_modules/@playwright/test/cli.js"]
CMD ["test"]
