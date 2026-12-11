#!/usr/bin/env bash
set -u; export LC_ALL=C; cd "$(dirname "$0")/.." || exit 1
T=./hostcheck; fail=0; count=0
pass(){ count=$((count+1)); echo "PASS $1"; }
bad(){ count=$((count+1)); echo "FAIL $1"; fail=1; }
has(){ if printf '%s\n' "$2" | grep -qF "$3"; then pass "$1"; else bad "$1"; fi; }
got=$("$T" test/fixtures/hosts.txt)
exp='entry_lines: 11
valid_lines: 7
hostnames: 7
duplicate_hostnames: 1
  printer.local: 2 mappings (192.168.1.10, 192.168.1.11)
duplicate_ips: 1
  192.168.1.10: 2 lines (printer, printer.local, scanner.local)
invalid_lines: 4
  line 7: bad address: 999.1.1.1
  line 8: no hostname for 10.0.0.5
  line 9: bad hostname: -bad-host
  line 12: bad address: 1:2:3:4:5:6:7:8:9
dual_family: 1
  localhost: ipv4 and ipv6
issues: 6'
[ "$got" = "$exp" ] && pass "exact fixture report" || { bad "exact fixture report"; printf '%s\n' "$got"; }
[ "$("$T" < test/fixtures/hosts.txt)" = "$got" ] && pass "stdin matches file" || bad "stdin matches file"
"$T" --strict test/fixtures/hosts.txt >/dev/null; [ $? -eq 1 ] && pass "strict exits 1 on issues" || bad "strict exits 1 on issues"
clean=$(printf '127.0.0.1 localhost\n::1 localhost\n' | "$T" --strict); rc=$?
[ $rc -eq 0 ] && pass "strict clean dual-stack exits 0" || bad "strict clean dual-stack exits 0"
has "dual not an issue" "$clean" "issues: 0"
has "empty input" "$("$T" < /dev/null)" "entry_lines: 0"
has "comments only" "$(printf '# x\n\n' | "$T")" "issues: 0"
has "case-insensitive duplicate" "$(printf '10.0.0.1 Host.Local\n10.0.0.2 host.local\n' | "$T")" "duplicate_hostnames: 1"
has "embedded v4 in v6" "$(printf '::ffff:192.0.2.1 mapped.local\n' | "$T")" "valid_lines: 1"
has "double compression invalid" "$(printf '1::2::3 x.local\n' | "$T")" "invalid_lines: 1"
has "short v6 without compression invalid" "$(printf '1:2:3 x.local\n' | "$T")" "invalid_lines: 1"
has "aliases one line not duplicate ip" "$(printf '10.0.0.1 a.local b.local\n' | "$T")" "duplicate_ips: 0"
has "trailing dot hostname" "$(printf '10.0.0.1 a.local.\n' | "$T")" "valid_lines: 1"
"$T" /no/such 2>/dev/null; [ $? -eq 1 ] && pass "missing exits 1" || bad "missing exits 1"
out=$(printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"hosts_audit","arguments":{"text":"10.0.0.1 a.local\n10.0.0.2 a.local\n"}}}' | "$T" mcp)
has "mcp initialize" "$out" '"name":"hostcheck"'
has "mcp tools/list" "$out" '"name":"hosts_audit"'
has "mcp tools/call" "$out" 'duplicate_hostnames: 1'
echo "$count checks"
[ "$fail" = 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"; exit "$fail"
