---
name: rule-smallest-diff
description: "Apply when sizing any change, or when tempted to add an option, a layer, an interface, or a fix the task didn't ask for. Make the smallest change that meets the done condition, and delete before adding."
disable-model-invocation: true
---

# Smallest diff

## The rule

Make the smallest change that meets the item's done condition. Delete what the change replaces in the same diff. Every new file, export, option, flag, layer or dependency traces to words in the item.

## When it applies

Any change, and especially: a config option nobody asked for, an interface with one implementation, a helper with one caller, a "while I'm here" fix.

## Bad

```ts
// item: "export reports as CSV"
class CsvExporter implements Exporter {
  constructor(private opts: { delimiter?: string; bom?: boolean } = {}) {}
  export(rows: Report[]) { /* ... */ }
}
```

## Good

```ts
export function reportsToCsv(rows: Report[]): string {
  return [HEADER, ...rows.map(toCsvRow)].join("\n");
}
```

One format was asked for, so it's one function. The interface comes when a second format does.

## Gate

For each added file, export, option, flag and dependency in the diff, name the words in the item that need it. Anything you can't point at gets deleted, or queued as a Follow-up.
