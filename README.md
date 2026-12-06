# KikiAnalyticsKit

Product-neutral, anonymous analytics for Kiki macOS apps (`Package.swift` declares `KikiAnalytics`,
`KikiPostHog`, and `KikiAnalyticsTesting`).

## Integration & Privacy

- Define closed-enum events conforming to `KikiAnalyticsEvent` (only `KikiAnalyticsValue` safe types).
- Read `KikiPostHogProjectToken` (and optional `KikiPostHogHost`) from `Info.plist` via
  `KikiPostHogConfiguration.fromBundle()`; Release archives verify token presence via
  `script/check_posthog_config.sh`.
- Host apps own privacy policy disclosure and the PostHog project's server-side IP discard setting.

## Verification

```sh
swift test
swift test -c release
```
