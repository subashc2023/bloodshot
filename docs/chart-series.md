# Animate data from a JSON snapshot

Call `read_chart_json` in setup. Pass a JSON object to `ChartSeries.bind`. Supply keys for a fixed display order, or `[]` to use the order in the file. A value can be a number, a numeric string or a nonempty array of samples. Each array contributes its arithmetic mean.

```blood
// {"red":{"seconds":[0.12,0.14]},"blue":{"seconds":[1.5,1.9]},"green":"unavailable"}
let row = bloodshot.read_chart_json("run.json")?
let times = bloodshot.ChartSeries.bind(row, ["red","blue","green"], bloodshot.ChartOptions {
    field:"seconds", scale:1000.0, missing:["unavailable"]
})?
let fastest = times.best(true)
```

The two measured values are 130 and 1700 ms. A null or declared missing label maps to `.None` and preserves its label in `gaps`. Unknown fields, malformed numbers and empty sample arrays fail setup. A measured zero stays numeric. The first best index wins ties. To show every tied leader, compare present values against that index. Use `best(false)` for the largest value.

Use the same series for labels and geometry inside the painter. A bar's value is its ratio to the supplied ceiling, multiplied by an eased progress value. Set a common ceiling for comparable panels. Negative values stay signed. An invalid ceiling, out-of-range index or missing result yields `.None`.

```blood
let motion = bloodshot.ChartMotion {
    duration_ns:bloodshot.ms(1100), stagger_ns:bloodshot.ms(45), ease:.QuartOut
}
let fraction = times.bar(i, 1700.0, sample.t_ns, motion)
```
