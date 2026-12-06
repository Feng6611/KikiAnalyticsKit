# KikiAnalyticsKit

Product-neutral analytics for Kiki macOS apps. The Kit owns mechanisms; apps own product events.
Privacy settings and the 31-key SDK allowlist live in `Sources/KikiPostHog/KikiPostHogTransport.swift`
and are locked by `KikiPostHogTests` and `AnalyticsBoundaryTests`.

## Non-mechanized boundaries

- Never add arbitrary-string property factories to `KikiAnalyticsValue`, `identify`, product events,
  UI surfaces, a Settings toggle, or `.trackOnAppear`.
- Keep `storagePrefix` stable once shipped.
- **SDK upgrade hazard**: `@_spi(PostHogInternal) persistOptOut = false` is the sole SDK SPI;
  re-audit it and the 31-key macOS allowlist in `PostHogEventFilter` on every `posthog-ios` bump.

## Verification

Run both Debug and Release tests (`-c release` exercises the non-`assertionFailure` reserved-key drop path):

```sh
swift test
swift test -c release
```

In sandboxed environments where `~/.cache/clang` or `~/.swiftpm` is read-only, set
`CLANG_MODULE_CACHE_PATH` and `SWIFTPM_CACHE_PATH` to a writable scratch directory.
