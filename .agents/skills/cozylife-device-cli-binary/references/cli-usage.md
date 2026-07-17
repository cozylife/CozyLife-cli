# CLI Binary Usage Reference

Always read the top-level `bin` string from `~/.config/cli/config.json` with a structured JSON parser or structured file reader. Validate that it points to a regular executable file, then substitute that exact quoted path for `<cli-bin>` below. Do not print the complete config or use another executable.

## Commands

```bash
CL_AUTH_CODE=<auth-code> <cli-bin> init
<cli-bin> device ls
<cli-bin> device ls --page 2 --count 50 --output json
<cli-bin> device get <device-id>
<cli-bin> device get <device-id> --timestamp 1712800000 --output json
<cli-bin> device set <device-id> '{"1":1}'
<cli-bin> device set <device-id> '{"1":1,"2":0}' --output json
<cli-bin> device log <device-id> --dpid 1
<cli-bin> device log <device-id> --dpid 1 --dpid 2 --page 1 --page-count 20 --output json
<cli-bin> doctor
<cli-bin> doctor --output json
```

## Common Errors

- `CL_AUTH_CODE is required`: supply `CL_AUTH_CODE` before `init`.
- `No token found. Run \`cli init\` first.`: initialize with a user-supplied authentication code.
- `payload keys must be numeric dpid strings`: use JSON keys such as `"1"` and `"2"`.
- `--dpid is required`: provide `--dpid` at least once for `device log`.
