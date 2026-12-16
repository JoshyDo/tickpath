# Security policy

## Reporting a vulnerability

Report vulnerabilities privately through
[GitHub's private vulnerability reporting][report]. Do not open a public
issue.

Include the affected commit or version, the steps to reproduce, and the
impact as you understand it.

[report]: https://github.com/JoshyDo/tickpath/security/advisories/new

## Scope

tickpath reads data from the network. Bugs are security relevant if
crafted input can corrupt memory, crash the process, hang it, or make
the XDP program pass or redirect packets it should not. This applies in
particular to:

- the MoldUDP64 and ITCH 5.0 decoders,
- the XDP program in `bpf/`.

## Supported versions

Until 1.0, only the latest commit on `main` receives fixes. From 1.0,
the latest release does as well.

## Response

tickpath has a single maintainer. Reports are answered on a best-effort
basis. Fixes are published together with a
security advisory that credits the reporter, unless they prefer
otherwise.
