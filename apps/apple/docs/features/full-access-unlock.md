# Unrestricted personal exports

This personal Apple build does not require purchases, receipts, or a free-export allowance. Manual, scheduled, Shortcut, and direct exports all retain their normal Health permission, destination, and pairing checks.

There is no unlock or restore-purchase screen. Existing quota or purchase state cannot restrict export access.

See [Personal Apple build](../personal-build.md) for the distribution differences, hosted-service limitations, and TestFlight preparation commands. Upstream's commercial distribution has its own purchase behavior.

The local access policy is implemented by `HealthMd/Shared/Managers/PurchaseManager.swift`.
