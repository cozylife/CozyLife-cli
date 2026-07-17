# Control Examples

Resolve and validate `<cli-bin>` from `~/.config/cli/config.json` first. Confirm the product family and current state before writing.

| Product family | Intent | Command |
| --- | --- | --- |
| Switch | Turn all packed channels off | `<cli-bin> device set <device-id> '{"1":0}'` |
| Switch | Turn packed channels 1 and 3 on | `<cli-bin> device set <device-id> '{"1":5}'` |
| Switch | Turn channel 1 on | `<cli-bin> device set <device-id> '{"44":1}'` |
| Lighting | Turn on and set brightness | `<cli-bin> device set <device-id> '{"1":1,"4":300}'` |
| Lighting | Set static warm light | `<cli-bin> device set <device-id> '{"2":0,"3":700}'` |
| Motor | Move to 50 percent | `<cli-bin> device set <device-id> '{"4":50}'` |
| Motor | Set high fan speed | `<cli-bin> device set <device-id> '{"9":2}'` |
| Sensor | Set 60-second report interval | `<cli-bin> device set <device-id> '{"14":60}'` |
| Doorbell | Enable motion and snapshot plus call | `<cli-bin> device set <device-id> '{"105":1,"108":4}'` |

Do not use these payloads until the target product's DPID mapping and write direction are confirmed.
