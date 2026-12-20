# Play Console — Data safety answers

**Does your app collect or share any of the required user data types?** Yes

| Data type | Collected | Shared | Purpose | Optional? |
| --- | --- | --- | --- | --- |
| Email address | Yes (only if the user creates an account) | No | Account management | Optional |
| User IDs (Firebase anonymous id) | Yes | No | App functionality (sync) | Optional (cloud backup) |
| App activity: in-app actions (jaap, puja history) | Yes | No | App functionality (sync) | Optional |
| Device or other IDs (advertising ID) | Yes (AdMob SDK) | Yes (Google, for ads) | Advertising, analytics, fraud prevention | Required for the free version |
| Approximate location (from IP, AdMob) | Yes (AdMob SDK) | Yes (Google) | Advertising | — |
| Purchase history | Handled by Google Play | No | — | — |

- **Is data encrypted in transit?** Yes (Firebase and AdMob use TLS).
- **Can users request deletion?** Yes, by email to your support address. Consider also adding an in-app "Delete account" option before launch, because Play requires a deletion path for apps that offer accounts.
- **Committed to the Play Families policy?** No (not directed at children).

Other Play Console declarations:
- **Ads**: contains ads.
- **Content rating**: devotional content, no violence or gambling. Expect *Everyone* / *3+*.
- **Target audience**: 13 and over.
- **Health / Financial features**: none.
