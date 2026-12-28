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

## Preview a changing document

Use `Scene.watch_chart(path, bind)` at setup to validate the first document and register the
same conversion for later saves. The binder takes ownership of a copy of the rig and the
decoded JSON document and returns either a complete replacement rig or an error. Preserve
the scene's handles in the new rig. Only watched rigs need to be cloneable.

The preview checks for changed file contents about every 0.2 seconds, even when paused.
Start with `--preview --at f150` to watch a fixed frame. The playhead stays put on a save.
**DATA LIVE** indicates that the data changed since verification. A partial write, missing
file or rejected value leaves the previous picture visible with **LAST GOOD**. The viewer
worker checks the file on each request and reports diagnostics on stderr.

One document can drive many related charts. Write it atomically to prevent a valid partial
document from appearing. Run verification again after editing. Renders and stills use the
initial snapshot for their entire invocation.
