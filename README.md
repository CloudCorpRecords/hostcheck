# hostcheck

A hosts-file auditor. Parse hosts-format files and report duplicate
hostnames, duplicate IPs with their names, invalid lines with line
numbers, and names mapped on both IPv4 and IPv6. One bash script,
read-only, deterministic sorted output (LC_ALL=C).

## CLI

```
$ hostcheck /etc/hosts
entry_lines: 11
valid_lines: 7
hostnames: 7
duplicate_hostnames: 1
  printer.local: 2 mappings (192.168.1.10, 192.168.1.11)
duplicate_ips: 1
  192.168.1.10: 2 lines (printer, printer.local, scanner.local)
invalid_lines: 4
  line 7: bad address: 999.1.1.1
  ...
dual_family: 1
  localhost: ipv4 and ipv6
issues: 6
```

A hostname is a duplicate when it is mapped more than once in one
address family, so normal dual-stack localhost is reported under
`dual_family` and is not an issue. An IP is a duplicate when it
appears on more than one line; aliases on one line are fine.
Validation covers IPv4 octets, IPv6 groups and `::` compression
(including embedded IPv4), and hostname labels. Comments and blank
lines are skipped, hostnames compare case-insensitively, and
`--strict` exits 1 when duplicates or invalid lines exist, for CI.

## MCP

`hostcheck mcp` serves `hosts_audit` over stdio, taking `text` or
`path`. MCP mode requires jq; CLI mode needs bash, awk, and sort.

Part of the CloudCorpRecords fleet: the same script works as a CLI and
as an MCP server, over the same logic.

## Tests

```
bash test/run_tests.sh
```

Fixture-driven with asserted exact output, 17 checks, including a
full MCP round-trip (initialize, tools/list, tools/call).

## License

MIT
