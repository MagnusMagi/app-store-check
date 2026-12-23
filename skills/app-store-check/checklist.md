# App Store checklist

Source: App Review Guidelines, **Last Updated: October 16, 2026**, and Apple's upload requirements (read on December 23, 2026).
Each line is a summary; Apple's text is what counts. Link to a guideline: `https://developer.apple.com/app-store/review/guidelines/#<number>`.
Format: **Item** rule → *Look for:* what to search for in code and config. 👤 = not visible in code; confirmed in App Store Connect (ASC) or by the developer.
Words in quotes are English examples: search for their equivalents in the app's own languages too.

## A. Completeness, technical and upload requirements

- **U1 SDK**: Must be built with Xcode 26+ and the iOS 26 SDK (since April 28, 2026). → *Look for:* `eas.json` `build.*.ios.image`, the CI's Xcode version, the Expo/RN version.
- **U2 Minimum version**: iOS/iPadOS deployment target ≥ 13 (since September 9, 2026). → *Look for:* `IPHONEOS_DEPLOYMENT_TARGET`, `Podfile`, `expo-build-properties`.
- **U3 Privacy manifest**: Required-reason APIs (UserDefaults, file timestamps, boot time, disk space, active keyboards) must be in `NSPrivacyAccessedAPITypes` with an approved reason. An SDK declares its own use in its own manifest. → *Look for:* `PrivacyInfo.xcprivacy`, Expo `ios.privacyManifests`, the app's own native modules.
- **U4 Third-party SDKs**: SDKs on Apple's list must carry a manifest and a signature. → *Look for:* outdated versions of Firebase, FBSDK, GoogleSignIn, OneSignal, Lottie, Alamofire, SDWebImage and so on. List: https://developer.apple.com/support/third-party-SDK-requirements/
- **U5 Encryption declaration**: `ITSAppUsesNonExemptEncryption` must be set and correct; without it ASC asks on every build. → *Look for:* Info.plist / `ios.infoPlist`, custom crypto libraries.
- **U6 Age rating** 👤: The current questions must be answered (since January 31, 2026); the **Shared Location** and **Dating and Relationships** declarations are required when submitting an update, with a deadline of January 12, 2027 for all apps. Dating and Relationships means a minimum rating of 18+. → *Look for:* real-time location sharing, dating, romantic AI companions.
- **U7 EU trader status (DSA)** 👤: Without the declaration, the app is removed from the App Store in the EU.
- **U8 Libraries vs. Info.plist**: Apple scans the binary, libraries included. If a library references a protected API, the purpose string is required **even if the app never uses it** (ITMS-90683; Apple: "While your app might not use these APIs, a purpose string is still required"). Fix, in this order: remove the library or switch off its permission module; if that isn't possible, add a specific, true purpose string. Never claim a use the app doesn't have. → *Look for:* the output of `scripts/plist-scan.sh`; also entitlements that permit access (HealthKit, HomeKit, Siri, NFC) without their string, and strings left over from removed libraries. For each `MISSING` line, open the library's code and docs: does it only reference the API or request the permission, is it linked on iOS, can the module be switched off (Expo plugin option, `setup_permissions`, a Podfile flag)? For each `UNUSED?` line: a leftover, or a development tool's string? A match alone is ⚠️: some references upload without trouble. ❌ if the code can really request the permission without a string (it crashes), or Apple already named the key. Source: https://developer.apple.com/help/app-review/guideline-reference/5-1-1-purpose-strings
- **2.1(a) Finished app**: No crashes, placeholder text, blank screens or dead links. Apple says more than 40% of unresolved issues fall under this guideline. → *Look for:* `lorem`, `TODO`, "coming soon", `example.com`, `localhost`, staging URLs, empty `onPress`, unhandled errors, behavior without a network.
- **2.1(a) Review access** 👤: If there is a login, a working demo account (a demo mode needs Apple's prior approval); the backend must be up during review. For new apps, App Review may also ask for a screen recording on a physical device with the latest iOS, starting at launch and showing login, account deletion, UGC moderation and paid content; prepare it before submitting. → *Look for:* does an email code, SMS, 2FA, region lock or invite code keep the reviewer out?
- **2.1(b) Complete IAP** 👤: Products must be visible, working and submitted with the version. → *Look for:* what the paywall shows when products fail to load, whether product IDs are consistent.
- **2.2 Not a beta**: Demos, trials and betas belong on TestFlight. → *Look for:* "beta/test" in the name, icon or interface, a developer menu in the production build.
- **2.4.1 iPad**: An iPhone app should also run on iPad where possible; even with `supportsTablet: false`, the reviewer may open it on an iPad in compatibility mode. → *Look for:* `supportsTablet`, fixed sizes.
- **2.4.2 Power**: Nothing that drains the battery or heats the device, no crypto mining in the app.
- **2.4.4** Users aren't asked to restart the device or change unrelated system settings.
- **2.4.5 Mac App Store** (macOS only): sandboxed, no updater or license keys of its own, no auto-launch without consent.
- **2.5.1 Public APIs**: No private APIs; frameworks used for their intended purpose. → *Look for:* `dlopen`, `NSSelectorFromString`, UIKit selectors starting with `_`, `prefs:root`, `App-Prefs:`.
- **2.5.2 Self-contained bundle**: No downloaded code that adds or changes features. → *Look for:* EAS Update/CodePush (bug fixes are fine, new features are risky), `eval`, remote scripts.
- **2.5.4 Background modes**: Only for their real purpose. → *Look for:* code that backs each `UIBackgroundModes` value.
- **2.5.5 IPv6**: No hardcoded IPv4 addresses. → *Look for:* `\d+\.\d+\.\d+\.\d+`.
- **2.5.6 Web**: Apps that browse the web use WebKit.
- **2.5.9** System buttons and standard interface behavior aren't changed or blocked.
- **2.5.11 / 2.5.12 Siri, CallKit, SMS filter**: Only intents the app can handle itself; call/SMS blocking is explained in the store text and its data isn't used for anything else.
- **2.5.16 Widgets, extensions, App Clips**: Related to the app's own content; everything in an App Clip is also in the main app.
- **2.5.13 Face recognition**: LocalAuthentication for account login; another way in for users under 13.
- **2.5.14 Recording**: Recording the camera, microphone, screen or user activity needs explicit consent and a visible or audible indicator. → *Look for:* session replay SDKs (Sentry, PostHog, Clarity, FullStory).
- **2.5.18 Ads**: Only in the main app (not in extensions, widgets, notifications, keyboards or on the Watch); full-screen ads have an easy-to-see close button; a way to report inappropriate ads; no targeting based on sensitive data.
- **2.5.19 No hidden features** (its own guideline since October 2026): No hidden, dormant or undocumented features, and no obfuscation that conceals them. → *Look for:* remotely enabled flags, secret taps/menus, code that behaves differently during review. Explain remaining flags in Notes for Review.

## B. Payments, subscriptions and business model

- **3.1.1 Digital content = IAP**: Features/content unlocked in the app are sold with IAP; no unlocking with license keys, QR codes or crypto. → *Look for:* Stripe, PayPal, Paddle, Lemon Squeezy, Razorpay, Mercado Pago, iyzico and other local providers, `checkout`, payment in a web view, promo code fields.
- **3.1.1 Restore**: A visible "Restore Purchases" for restorable purchases. → *Look for:* `restorePurchases`, `AppStore.sync`, the button on the paywall.
- **3.1.1 Other**: Purchased credits don't expire; loot box odds are shown before purchase; a non-subscription free trial is a zero-price IAP named "XX-day Trial".
- **3.1.1(a) External links**: Buttons, links or calls to action to other payment methods are free to use on the US storefront. Elsewhere they are banned, except in the regions where Apple grants an External Purchase Link entitlement (reader apps: External Link Account entitlement). → *Look for:* "buy on our website", "cheaper online", links to a pricing page; separation by storefront.
- **3.1.2(a) Subscriptions**: Ongoing value, at least 7 days, valid on all of the user's devices. Features already paid for aren't taken away.
- **3.1.2(b) Upgrades and downgrades**: Users can't end up with two variants of the same subscription. → *Look for:* 👤 all plans in one subscription group; a lifetime purchase next to an active subscription.
- **3.1.2(c) Subscription information**: Before purchase, the name, length, full price, what the user gets and auto-renewal/cancellation must be clear; working **Terms of Use (EULA)** and **Privacy Policy** links (DPLA Schedule 2). → *Look for:* the paywall; does the price come from the store (`priceString`/`displayPrice`) or is it hardcoded; is the billed amount of a yearly plan more prominent than its monthly equivalent; what is charged when the trial ends.
- **3.1.2(c) ASC side** 👤: A terms link in the description or the EULA field; the store text says what costs money (2.3.2).
- **3.1.3 Exceptions**: Reader apps, multiplatform services (the same item is also offered as IAP in the app), enterprise, one-to-one live services, free companion apps. → *Look for:* if there is external payment, which exception does it rely on?
- **3.1.3(e) Physical goods/services**: IAP is **not** used for things consumed outside the app; use Apple Pay or cards.
- **3.1.5 Crypto**: Wallets need an organization account; no mining on the device; no coins for completing tasks.
- **3.2.1(viii) Finance**: Trading/investing apps are submitted by the licensed institution.
- **3.2.2 Unacceptable**: App Store-like storefronts, fake ad impressions/clicks, unauthorized fundraising; loans need an APR ≤ 36% and a term > 60 days; (x) features or content aren't conditional on ratings, reviews or downloading other apps.
- **4.9 Apple Pay**: All information before purchase; for recurring payments, the length, amount and how to cancel.
- **4.10** System capabilities such as push, the camera or iCloud aren't sold.
- **5.6.1 Asking for ratings**: Only with Apple's API; no custom "rate us" prompt. → *Look for:* `SKStoreReviewController`/`requestReview`/`expo-store-review`, an "Enjoying the app?" pre-filter.
- **5.6.2 / 5.6.3** Developer information is accurate; no fake reviews or chart manipulation.

## C. Privacy, accounts and data

- **5.1.1(i) Privacy policy**: Easy to reach both in ASC and **inside the app**; states which data, how, why, third parties, retention/deletion and how to withdraw consent. → *Look for:* the link in settings, whether the page opens, whether the text matches the actual SDKs.
- **5.1.1(ii) Permission texts**: A specific purpose sentence for every sensitive API used; generic or empty text gets rejected. → *Look for:* `NS*UsageDescription`, Expo plugin permission texts, translations; missing or leftover texts are U8. Texts are translated into every language the app supports (Apple requires it): `InfoPlist.strings`/`.xcstrings`, Expo `locales`.
- **5.1.1(ii) Consent**: Data collection is based on consent that is easy to withdraw. Paid features don't depend on granting data access.
- **5.1.1(iii) Data minimization**: Only the data needed; pickers instead of full access (`PHPicker`, contact picker). → *Look for:* permission for all photos/contacts.
- **5.1.1(iv) Respecting a refusal**: An alternative when permission is denied (for example, typing an address). No manipulative or misleading pre-permission screen.
- **5.1.1(v) Required login**: Usable without login unless there are significant account-based features. → *Look for:* a login wall at first launch; which feature really needs an account?
- **5.1.1(v) Account deletion**: If accounts can be created, deletion starts **inside the app**; it is easy to find; deactivation alone isn't enough; no email/phone requirement outside regulated fields; the user's data and content are deleted too; users are told about active subscriptions. → *Look for:* the settings flow and the backend delete function. Details: https://developer.apple.com/support/offering-account-deletion-in-your-app
- **5.1.1(v) Apple token revocation**: With Sign in with Apple, deletion revokes the token through the REST API. → *Look for:* `appleid.apple.com/auth/revoke`, storage of the `authorizationCode`.
- **5.1.1(vi)–(viii)** No secret collection of passwords/private data; SafariViewController isn't hidden; no profiles of people compiled without their knowledge.
- **5.1.1(ix) Regulated fields** 👤: Banking, health, gambling, crypto, airline and similar apps are submitted from an organization account.
- **5.1.1(x) Contact information**: Asking for a name or email is optional, and features don't depend on it (accounts: see 5.1.1(v)). → *Look for:* required name/email/phone fields in onboarding.
- **5.1.2(i) Sharing with third parties**: Say clearly where personal data goes and get **explicit permission first**, **including third-party AI**. → *Look for:* calls to OpenAI, Anthropic, Gemini and so on (also through the backend), the provider's name on the consent screen.
- **5.1.2(i) Tracking (ATT)**: ATT permission if users are tracked across other companies' apps/sites. → *Look for:* `NSUserTrackingUsageDescription`, `requestTrackingAuthorization`, IDFA, Meta/AdMob/AppsFlyer/Adjust; SDKs that start before permission.
- **5.1.2(i) No conditions**: Turning on push, location or tracking can't be a condition for a feature or reward.
- **5.1.2(ii)–(vi)** Data isn't reused for other purposes; no hidden profiles/fingerprinting; contacts aren't used for mass messages; HealthKit/HomeKit/face data doesn't go to advertising.
- **Privacy labels** 👤: The App Privacy answers in ASC match what is really collected (SDKs included). → *Look for:* make an SDK inventory (crash, analytics, ads, payments, backend) and list what is collected, so the user can compare.
- **5.1.3 Health**: Health data isn't used for ads/marketing and isn't stored in iCloud; research needs consent and an ethics board.
- **5.1.4 / 1.3 Children**: In the Kids category, no third-party analytics/ads (narrow exceptions), external links and purchases behind a parental gate; COPPA/GDPR-K.
- **5.1.5 Location**: Only if directly relevant to the feature, with notice and consent first. → *Look for:* is the `Always` permission really needed?
- **1.6 Data security**: → *Look for:* tokens in Keychain/SecureStore, ATS exceptions (`NSAllowsArbitraryLoads`), secret keys bundled in the app, open RLS/security rules.
- **4.8 Login services**: If Google/Facebook or similar is a way to set up the primary account, there must also be an equivalent option that collects only name and email, can hide the email and doesn't track for ads without consent (the usual answer: Sign in with Apple). Exempt: only your own account system, enterprise/education, government ID, clients for a single service. → *Look for:* social login buttons, `usesAppleSignIn`, the entitlement.

## D. Content, design, store metadata and legal

- **1.1 Objectionable content**: No hate, realistic violence, pornography or "nudify" features, fake features/prank apps (1.1.6), or exploiting current crises.
- **1.2 User-generated content (UGC), including AI content generation**: Filtering, reporting + timely response, blocking users, published contact information; all of them. Random/anonymous chat and non-consensual intimate images are banned. → *Look for:* `report`, `block`, moderation, a contact screen.
- **1.2.1(a) Creator apps**: Content above the age rating is marked and restricted by verified/declared age.
- **1.4.1 Medical**: Accuracy claims need evidence; no claims to measure blood pressure, temperature, glucose and so on with sensors alone; a "consult a doctor before making decisions" notice.
- **1.4.2–1.4.5** Drug dosage calculators come from an approved entity; no encouragement of tobacco, illegal substances or dangerous use.
- **1.7 Reporting crime**: Involves local law enforcement, and is offered only where that is active.
- **1.5 Support**: An easy way to get in touch, in the app and at the support URL. → *Look for:* a support email/form in settings.
- **2.3.1(a) Honest presentation** 👤: New features are described specifically in Notes for Review (generic wording gets rejected); no promises such as fake virus scans and no misleading prices.
- **2.3.2–2.3.4** 👤 Screenshots show the app in use (not only the splash/login screen); paid features are marked; the preview video is a screen recording.
- **2.3.5 / 2.3.6** 👤 The right category, an honest age rating.
- **2.3.7 Name and keywords**: Name ≤ 30 characters, unique; no trademarks, competitor names, prices or irrelevant words. → *Look for:* `name`, `CFBundleDisplayName`, metadata files if present.
- **2.3.8** Store images/icons suitable for 4+; alternate icons resemble each other; "For Kids" only in the Kids category.
- **2.3.9 Rights and sample data** 👤: The developer has the rights to everything in the icon, screenshots and previews; they show fictional account data, not a real person's.
- **2.3.10 No other platforms**: No names/icons of Android, Google Play and so on in the app or its text. → *Look for:* `Android`, `Google Play`, `Play Store` in text visible on iOS; translation files.
- **2.3.12 / 2.3.13** 👤 "What's New" states significant changes; in-app event information is accurate and timely.
- **2.3.14 Creative assets** 👤 (new in October 2026): No specific/discounted prices or unverifiable claims.
- **3.1.2 / 4.2 Minimum functionality**: App-like, not a repackaged website, a list of links or marketing material. → *Look for:* how much of the main screens is a web view.
- **4.2.3** Works without installing another app; if first launch needs a large extra download, states the size and asks.
- **4.2.6 Template apps**: If made from a template, the content owner submits it from their own account.
- **4.1 Copycats**: Another app's name, icon, brand or interface isn't used (4.1(c)).
- **4.2.7 Remote desktop**: Connects only to the user's own computer or console on the local network; no store-like interface, no thin clients for cloud apps.
- **4.3 Spam**: Not several bundle IDs of the same app (one app per city/team); in a saturated category it needs a clear difference.
- **4.4 Extensions**: Widgets, keyboards and Safari extensions are functional and disclosed; keyboards work without a network; no marketing/IAP/ads in extensions.
- **4.5.2 Apple Music**: The user starts playback, with standard controls; access isn't paid or monetized; the permission text discloses access to the user's music data.
- **4.5.3 / 4.5.4 Push**: Not required for the app to work; carries no sensitive information; marketing push needs explicit consent and an in-app way to turn it off; no spam/phishing. → *Look for:* when permission is requested, notification settings.
- **4.5.6 / 5.2.5 Apple assets**: Apple emoji aren't embedded as images; no design that can be confused with an Apple product/interface; no implied Apple endorsement. WeatherKit data is attributed.
- **4.7 Mini apps/chatbots**: The developer is responsible for software that isn't in the bundle; filtering, reporting, age restriction; native APIs aren't exposed to it; consent before each one gets user data or permissions (4.7.3); an index with universal links to all of them (4.7.4).
- **5.2.1–5.2.3 Intellectual property**: Third-party content, brands and APIs are used with permission; no unauthorized downloads from YouTube and similar sources. → *Look for:* logos, images, fonts, scraped data, map/weather attribution. Proof of rights 👤.
- **5.3 Contests/gambling**: Contest rules in the app, with "Apple is not a sponsor"; real-money apps are licensed, restricted by country, free and without IAP.
- **5.4 VPN / 5.5 MDM**: NEVPNManager and an organization account; data collection is disclosed first; data isn't sold.
- **Legal/government information apps** (5.0, 1.1.6, 2.3.1): Information that is wrong or looks official is risky. → *Look for:* source links, a "not a government agency" notice.

## Apple sources

Bug Fix Submission: for an app already on the store, Apple doesn't hold bug fixes back over violations other than legal or safety issues, if the developer asks in App Store Connect and fixes the problem in the next submission (guidelines, "After You Submit").

- Guidelines: https://developer.apple.com/app-store/review/guidelines/ · All guides: https://developer.apple.com/app-store/guidelines/
- App Review and common rejection reasons: https://developer.apple.com/distribute/app-review/
- Upload requirements: https://developer.apple.com/support/upcoming-requirements/ · News: https://developer.apple.com/news/
- October 2026 changes: https://developer.apple.com/news/?id=92th7e5i · Age declarations: https://developer.apple.com/news/?id=yxkh08us
- Account deletion: https://developer.apple.com/support/offering-account-deletion-in-your-app
- Privacy labels: https://developer.apple.com/app-store/app-privacy-details/
- Required-reason APIs: https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api
- Subscriptions: https://developer.apple.com/app-store/subscriptions/
