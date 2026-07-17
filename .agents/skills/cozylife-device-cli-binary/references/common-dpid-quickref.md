# Common DPID Quick Reference

Use this reference only after identifying the product family. The same DPID can have different meanings across products.

| Product family | User intent | DPID | Writable value or range | Example payload |
| --- | --- | --- | --- | --- |
| Switch | Turn all packed channels off | `1` | Bitfield `0` to `255` | `{"1":0}` |
| Switch | Turn packed channels 1 and 3 on | `1` | Bitfield value `5` | `{"1":5}` |
| Switch | Turn channel 1 on | `44` | `0` or `1` | `{"44":1}` |
| Switch | Set switch 1 countdown | `2` | Seconds | `{"2":60}` |
| Switch | Set power-on behavior | `18` | `off`, `on`, `memory` | `{"18":"memory"}` |
| Lighting | Turn light on | `1` | `0` or `1` | `{"1":1}` |
| Lighting | Set static mode | `2` | `0` | `{"2":0}` |
| Lighting | Set brightness | `4` | `10` to `1000` | `{"4":300}` |
| Lighting | Set color temperature | `3` | `0` to `1000` | `{"3":500}` |
| Lighting | Set hue | `5` | `0` to `360` | `{"5":180}` |
| Lighting | Set saturation | `6` | `0` to `1000` | `{"6":800}` |
| Motor | Start motor | `1` | `0` stop, `1` start | `{"1":1}` |
| Motor | Reverse direction | `2` | `0` normal, `1` reverse | `{"2":1}` |
| Motor | Move to percentage | `4` | `0` to `100` | `{"4":50}` |
| Motor | Set fan speed | `9` | `0` low, `1` medium, `2` high | `{"9":2}` |
| Sensor | Set report interval | `14` | Seconds | `{"14":60}` |
| Sensor | Set maximum temperature | `20` | Tenths of a degree Celsius | `{"20":300}` |
| Sensor | Set temperature unit | `26` | `0` Celsius, `1` Fahrenheit | `{"26":0}` |
| Sensor | Enable door-open alarm | `27` | `0` or `1` | `{"27":1}` |
| Doorbell | Set motion sensitivity | `4` | `1` low, `2` medium, `3` high | `{"4":3}` |
| Doorbell | Toggle motion detection | `105` | `1` enable, `2` disable | `{"105":1}` |
| Doorbell | Set motion action | `108` | `1` none, `2` snapshot, `3` call, `4` both | `{"108":4}` |
| Doorbell | Rotate image | `121` | `0`, `1`, `2`, `3` for 0, 90, 180, 270 degrees | `{"121":1}` |

Many sensor values are read-only or report-only. Complex lighting scene fields use structured strings and are intentionally omitted; do not improvise them.
