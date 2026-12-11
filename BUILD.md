# BUILD - hostcheck (Shell)

Date: 2026-12-10. Status: built and tested locally; publish record is
in the GitHub release for v0.1.0.

## What it does

Hosts-file auditor: duplicate hostnames and IPs, invalid lines, and dual IPv4/IPv6 names.

Fleet shape: one bash script, CLI + MCP stdio server over the same
logic (tool: hosts_audit). jq is a declared dependency for mcp mode
only. No network access, read-only, LC_ALL=C deterministic ordering.
Bash 3.2 compatible core where practical (no associative arrays, no
mapfile); awk code avoids gawk-only extensions.

## Gates

- bash -n hostcheck: clean. bash -n test/run_tests.sh: clean.
- shellcheck: not installed on the build machine, so not run.
- bash test/run_tests.sh: 17 checks, ALL TESTS PASSED, including an
  exact-match fixture report and an MCP initialize, tools/list, and
  tools/call round-trip over stdio.
- CLI smoke run against the fixture before publishing.

## Files

- hostcheck - the tool (single bash script, executable)
- test/run_tests.sh and test/fixtures/ - asserted fixture tests
- README.md, LICENSE (MIT), server.json (io.github.CloudCorpRecords/hostcheck)
- BUILD.md - this record
