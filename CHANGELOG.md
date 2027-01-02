# Changelog

## [Unreleased]

### Fixed

- Idempotency scopes now select the current `TaskLocal.withValue` overload on
  Swift 6.4 without deprecation warnings, while retaining Swift 6.0 support.
- CI builds and tests on Swift 6.0.3 and 6.4.4 with all warnings treated as errors.

## [0.9.25] - 2027-01-02

This source-only update includes canonical OpenAPI 0.9.25 metadata and nullable
service webhook configuration methods.

### Changed

- `ConversationsV1ServiceWebhookConfiguration.method` now accepts the canonical
  `[string, "null"]` type and `GET`, `POST`, or `null` enum values. The existing
  optional Swift model decodes JSON `null`; no runtime operations changed.
- Synchronized the vendored public OpenAPI fixture with canonical 0.9.25 using
  the established public-base-URL substitution and ASCII escaping (canonical
  JSON SHA-256 `39ff1d105e50da0d04ead719b9fb1c06e90fe6fb63c8c2287df3b3fff280881e`;
  normalized vendored fixture SHA-256 `8bbf111270a6b96bef207a575af55cb628ae8202ba4e83ef6baa8f373e0970fc`;
  canonical YAML SHA-256 `891d787202e4bfec363cc5353dc397c304063b9d56ad7afdcfd72d9721fc02b1`).
  Diagnostic provider reads and the SIP DomainName field retain their existing
  source-only treatment.

## [0.9.24] - 2027-01-01

This source-only update includes canonical OpenAPI 0.9.24 metadata and the Balance
field descriptions.

### Changed

- Synchronized the vendored OpenAPI fixture byte-for-byte with canonical 0.9.24
  (canonical and vendored JSON SHA-256 `1b13ef740d5339fbc88f347c3b9e45e3645651fa9f03b093f019736fdc95472d`;
  canonical YAML SHA-256 `aef2d9858456381e726ab8d5f24386ab0671039efdc06a263770b272042bbe9b`).
  The SDK's operation surface and runtime behavior are unchanged.

## [0.9.22] - 2026-12-26

This release includes the canonical 0.9.22 API changes.

### Added

- `client.sip.domains` message-waiting counts: `fetchMessageWaiting(domainSid:username:)`,
  `updateMessageWaiting(domainSid:username:_:)` (typed `UpdateSipMessageWaitingRequest`
  with `newMessages`/`oldMessages`, 0-99999, at least one) and
  `deleteMessageWaiting(domainSid:username:)`, with the `SipMessageWaiting` model, for
  `/2010-04-01/Accounts/{AccountSid}/SIP/Domains/{DomainSid}/MessageWaiting/{Username}.json`
  (`sip_message_waiting.*`).

### Changed

- The SIP Domain message-waiting `POST` and the SIP Domain recording-settings `POST` do not
  declare `Idempotency-Key`, so `withIdempotencyKey` no longer sends the automatic header on
  them.
- Synchronized the vendored public OpenAPI fixture with canonical 0.9.22
  (canonical snapshot SHA-256 `3c3a1f2c93ff9c1ac8c3fd2fec95cdf1da0bf1ed0627dbb9bba347ac02886266`;
  vendored fixture SHA-256 `2475aaa684b36d134e0a7fec817b881ef3a1d55ff48561fa0ebdf1d6db12624b`),
  covering 205 paths and 364 operations.

## [0.9.21] - 2026-12-25

This release includes the canonical 0.9.21 API changes.

### Added

- `client.voiceV2RecordingConfigurations` with `create`, `fetch(idOrUniqueName:)`,
  `list(pageSize:pageToken:)`, `update(id:_:)`, and `delete(id:)` for
  `/v2/Configurations/Recording` and `/v2/Configurations/Recording/{IdOrUniqueName}`
  on the default host with JSON request bodies and typed `Codable` models.

### Changed

- Synchronized the vendored public OpenAPI fixture with canonical 0.9.21
  (canonical snapshot SHA-256 `08a01232fad6d3ee6d64f2e942b57b9b8e1de25ea8f6cac6e9dbee6640c07018`;
  vendored fixture SHA-256 `dc90b51a09f7e524ef03901327b356a29221bc6bad7427c14e0e2e88228a5c69`),
  covering 204 paths and 361 operations.

## [0.9.20] - 2026-12-24

This release includes the canonical 0.9.20 API changes.

### Added

- `client.sip.credentialLists.deleteProvisionCode(credentialListSid:sid:provisionCodeSid:)`
  revokes a device provisioning activation code with an empty-body DELETE and
  completes on HTTP 204.

### Changed

- Synchronized the vendored public OpenAPI fixture with canonical 0.9.20
  (canonical snapshot SHA-256 `7f67ea08224056f2c0c42935ed27a88c308690185a56cbe253c75d6408599dda`;
  vendored fixture SHA-256 `d1db8af1c775f0d4820dc42275024baf17533f60e616cb04aa92a5752fbf0260`),
  covering 202 paths and 356 operations.

## [0.9.19] - 2026-12-23

This release includes the canonical 0.9.19 API changes.

### Changed

- Service-scoped Bindings list now accepts repeatable `BindingType` and `Identity`
  query parameters, encoded as repeated form fields.
- Conversations error and 202 responses are documented more precisely.
- Synchronized the vendored public OpenAPI fixture with canonical 0.9.19
  (canonical snapshot SHA-256 `a6522c9861e87cfa445d066b4669bf15bcba15aa58a0580cdf0ec21740771406`;
  vendored fixture SHA-256 `c205ab88f6a5c0c87e91be1a92cfa1873145963c22f244277c674f076030ea00`),
  covering 201 paths and 355 operations.

## [0.9.18] - 2026-12-23

This release includes the canonical 0.9.18 API changes.

### Changed

- Messaging Service `inbound_request_url`, `fallback_url`, and `status_callback`
  are nullable until a request names them.
- Messaging Service responses now include `links` and
  `us_app_to_person_registered`.
- Synchronized the vendored public OpenAPI fixture with canonical 0.9.18
  (canonical snapshot SHA-256 `fc6d20a8236c8d7811d8d9248cab55c6265654582e135c7bdc02adbe6cd5a47c`;
  vendored fixture SHA-256 `ef341c7028efe37568ae24e171aec9a6c1df06e9ef29768dad10357c26084eb1`),
  covering 201 paths and 355 operations.

## [0.9.17] - 2026-12-22

Built against canonical OpenAPI 0.9.17 (201 paths, 355 operations).

### Changed

- Archive deletion (`DELETE /v1/Archives/{Date}/Calls/{Sid}`) is documented as
  asynchronous: a 204 acknowledges the deletion and the archive files are
  rewritten asynchronously. The operation also documents a 503 response when
  archive deletion is not configured on the deployment.
- `GET /v1/Exports/Calls/Days` documents a 404 response when the deployment has
  no exported-day store.

## [0.9.16] - 2026-12-22

Rebuilt against canonical OpenAPI 0.9.16 (201 paths, 355 operations; source
SHA-256 `7c12f4e936b6905174dfcddd998a8d61d9882e025eb0220715269d88f8e8eff1`).
This release includes the 0.9.14 and 0.9.15 additions below. The vendored
fixture uses `https://voiceml.voicetel.com` in both public-base-URL locations
and has SHA-256 `83f186d65a77fd566070c725fceb89ac23855bd47ebb48d4918a760928cefd2e`.
Contract response fixtures cover normal, all-null, and populated values; 55
operations continue to accept `Idempotency-Key`.

### Added
- Account- and service-scoped Conversation Webhook create/update requests now
  support `configurationFilters`, `configurationTriggers`, and integer
  `configurationReplayAfter`, including `ReplayAfter` on updates. Array values
  are encoded as repeated `Configuration.Filters` and `Configuration.Triggers`
  form fields.
- Focused coverage for all 355 operations and all 201 paths.

### Changed
- Conversation Message Receipt `status` remains nullable at both scopes and is
  covered explicitly with JSON `null` responses in the generated contract
  corpora.
- `ConversationsV1ConfigAddressList.addressConfigurations` decodes the required
  `address_configurations` response property, replacing `addresses`.
- The SIP provisioning-code example is the valid `AB23-CDEF`; schema tests
  verify its pattern and nine-character minimum and maximum lengths.

## [0.9.15] - 2026-12-22

### Added
- `services.scope(chatServiceSid:).users.conversations(userSid:)` now supports
  `fetch(conversationSid:)`, `update(conversationSid:_:)`, and
  `delete(conversationSid:)`. `UpdateServiceUserConversationRequest` accepts
  optional `LastReadMessageIndex`, `LastReadTimestamp`, and `NotificationLevel`
  (`default` or `muted`) form fields. Responses reuse
  `ConversationsV1ServiceUserConversation` and the Conversations host.

## [0.9.14] - 2026-12-22

### Added
- Account- and service-scoped Conversation Messages expose
  `channelMetadata(messageSid:)` for `GET .../ChannelMetadata`.
- `ConversationsV1ConversationMessageChannelMetadata` provides typed nullable
  SIDs, channel `type`, free-form `data`, and `url` response fields.

## [0.9.13] - 2026-12-22

Rebuilt against canonical OpenAPI 0.9.13 (198 paths, 350 operations; source
SHA-256 `ea1344b9994190cd4c3047341c7a217283b16978b6412d8f56030abd24395612`).
The vendored fixture retains the SDK's public-base-URL substitution and has
SHA-256 `79b6c6271105f9f098c0a331694043863eadebcf0de548618be04c15b71aba82`.

### Added
- `client.sip.credentialLists.createProvisionCode(credentialListSid:sid:_:idempotencyKey:)`:
  `POST /SIP/CredentialLists/{CredentialListSid}/Credentials/{Sid}/ProvisionCodes.json`
  mints a single-use, 30-day device provisioning activation code for one SIP
  credential. `CreateSipProvisionCodeRequest.domain` is required and accepts a
  bare `vml.voice.tel` label or the full `<label>.vml.voice.tel` name.
- `SipProvisionCode`, decoding the 201 response's `PG…` SID, `XXXX-XXXX` code,
  and RFC3339 `expiresAt`. The optional `Idempotency-Key` can be supplied per
  call or through `VoiceMLClient.withIdempotencyKey`. This VoiceML extension is
  included in 350/350 contract coverage.

## [0.9.12] - 2026-12-21

Rebuilt against canonical OpenAPI 0.9.12 (349 operations).

### Added
- `client.voiceV1.archives.delete(date:sid:)`: delete a Bulk Export archived
  call with `DELETE /v1/Archives/{Date}/Calls/{Sid}`. The endpoint returns 204
  for deleted, unknown, and repeatedly deleted records and does not delete the
  live Voice API call.
- `client.voiceV1.exportDays.list()` and `fetch(day:)`: list Bulk Export Calls
  Day files and fetch a day's presigned gzip JSON-lines download without
  forwarding credentials to the storage host.

## [0.9.11] - 2026-12-21

Rebuilt against canonical OpenAPI 0.9.11 (346 operations), including the 0.9.10
Message Feedback contract update.

### Added
- `UpdateCallRequest.timeLimit` (`TimeLimit`): re-arms the call's maximum
  duration from answer; `-1` removes the cap.
- `CreateParticipantRequest.byoc` (`Byoc`): BYOC trunk SID used when `to` is a
  telephone number.

### Changed
- Message Feedback create requires `outcome` (`confirmed` or `unconfirmed`);
  success is 200 and missing/invalid outcomes or an unknown message return 400
  errors matching Twilio.

## [0.9.9] - 2026-12-20

Rebuilt against canonical OpenAPI 0.9.9. The vendored spec declares 346 operations.

### Added
- `trim` on `StartRecordingRequest` (`POST /Calls/{sid}/Recordings`): an open
  string matching canonical 0.9.9. `trim-silence` trims leading and trailing
  silence from the finished recording; `do-not-trim` (the REST default, unlike
  the `<Record>` verb) trims nothing; any other spelling is forwarded verbatim
  and trims nothing, as live Twilio accepts every spelling.

## [0.9.8] - 2026-12-20

Rebuilt against canonical OpenAPI 0.9.8; 0.9.6 and 0.9.7 were never released, so
their changes ship here too. The vendored spec declares 346 operations.

### Added
- `conferences.update(conferenceSid:body:)` with `UpdateConferenceRequest`:
  `status` is now optional, and `announceUrl` / `announceMethod` play an
  announcement to the whole conference. `end(conferenceSid:)` is unchanged.
- `UpdateParticipantRequest`: `announceUrl` / `announceMethod`, `holdUrl` /
  `holdMethod`, `beepOnExit`, `endConferenceOnExit`.
- `CreateParticipantRequest`: `beep`, `waitUrl` / `waitMethod`,
  `maxParticipants`, participant recording (`record`, `recordingChannels`,
  `recordingTrack`, `recordingStatusCallback[Method]`, `trim`), conference
  recording (`conferenceRecord`, `conferenceTrim`,
  `conferenceRecordingStatusCallback[Method|Event]`, events sent as repeated
  keys) and answering-machine detection (`machineDetection`,
  `machineDetectionTimeout`, `machineDetectionSpeechThreshold`,
  `machineDetectionSpeechEndThreshold`, `machineDetectionSilenceTimeout`,
  `amdStatusCallback[Method]`).
- `voiceCallerIdLookup` on IncomingPhoneNumbers create, typed create and
  update. `CreateTypedIncomingPhoneNumberParams` (Local / Mobile / TollFree)
  now carries the full voice, SMS, Application and status-callback body.
- `requestedChannels` on `recordings.getAudio` (`RequestedChannels`).
- `retentionBackupEnabled` on `UpdateAccountRequest` and `advancedOptOut` on
  Messaging Service create and update (VoiceML extensions).
- `page` / `pageToken` on `ListV1PageParams`, `ListMonitorAlertsParams`,
  `ListParticipantConversationParams`,
  `ListServiceParticipantConversationParams` and `ListServiceBindingParams`,
  for every Voice, Pricing, Conversations and Monitor v1/v2 list.
- `Application.publicApplicationConnectEnabled`.
- `VoiceMLClient.withIdempotencyKey(_:operation:)`: sends an
  `Idempotency-Key` header on every POST inside the scope. A header set
  explicitly on a method wins; an empty key throws `ConfigurationError`.
- Canonical 0.9.6 surface: API Keys, user-defined messages and
  subscriptions, Voice dialing permissions, SIP Domain transfer settings,
  and following canonical product (`*.twilio.com`) pagination links.

### Changed
- Queue `maxSize` documentation: 1-5000, default 1000.
- `UsageRecord.category` and `ListUsageRecordsParams.category` are open
  strings (canonical 0.9.7).
- Every Pricing v1 phone-number country field may be `null` (an IsoCountry
  with no data answers 200 with an all-null body).
- Swift 6.0 or later is required (tools version 6.0, Swift 6 language mode).

### Tests
- The contract suite also decodes every operation's response with every
  nullable field `null`, and again with every nullable field populated.

## [0.9.5] - 2026-10-21

### Added
- `timeLimit` on `calls.create`: max call duration in seconds (an explicit
  `0` or a value above `14400` is rejected; a negative value disables the
  limit; omitted, the 4-hour default cap applies).
- `conferenceStatusCallback` / `conferenceStatusCallbackMethod` /
  `conferenceStatusCallbackEvent` on conference participants create: the
  participant's conference lifecycle webhook.
- `pauseBehavior` on conference recordings update: with `status: .paused`,
  `skip` leaves the paused span out of the recording while `silence` (the
  default) keeps it as silence.
- `smsUrl` / `smsMethod` / `smsFallbackUrl` / `smsFallbackMethod` /
  `publicApplicationConnectEnabled` on Applications create and update:
  inbound-SMS webhook routing and the public Application Connect switch.
- `sendAt` / `scheduleType` on `messages.create`: schedule a message for a
  future UTC time (`fixed` is the only supported schedule type; both
  require `messagingServiceSid`).
- `speechModel` / `enableAutomaticPunctuation` / `intelligenceService` on
  `calls.startTranscription`.

### Changed
- `StartTranscriptionRequest.statusCallback` renamed to
  `statusCallbackUrl` (wire `StatusCallback` → `StatusCallbackUrl`, the
  documented REST name); the old key was never read by the server.

## [0.9.4] - 2026-10-21

### Added
- `voiceApplicationSid` / `statusCallback` / `statusCallbackMethod` on
  IncomingPhoneNumbers create and update: bind voice routing to an
  Application instead of per-number URLs, and register a number-level
  lifecycle webhook for inbound calls to the DID.
- `callDelay` / `extension` / `statusCallback` / `statusCallbackMethod`
  on OutgoingCallerIds create: delay the verification call (0–60
  seconds), dial a DTMF extension after it connects, and receive the
  verification outcome via webhook.

## [0.9.3] - 2026-10-18

### Breaking changes
- **Removed methods** for endpoints the API no longer serves
  (405 / error 20004): `calls.listStreams`, `calls.getStream`,
  `calls.listSiprec`, `calls.getSiprec`, `calls.listTranscriptions`,
  `calls.getTranscription`, and the `StreamList` / `SiprecList` /
  `TranscriptionList` models. The `start*` / `stop*` POST methods
  remain.
- **Pagination**: `iterate()` now follows `next_page_uri` (with its
  `PageToken`) verbatim and fetches lazily, instead of synthesising
  `Page=N`. Page-counting loops never terminated against the current
  API for Calls and Conferences, and Messages/Recordings rejected
  `Page>0` without a token. `total` / `numPages` were removed from list
  envelopes; `start`, `end`, `firstPageUri` and `previousPageUri` were
  added. The producer stops as soon as the consumer breaks out.
- **Retry policy**: non-idempotent requests (`POST`) are no longer
  retried on 5xx responses or timeouts, which could place duplicate
  calls or messages. They are retried only on 429 and on
  connection-establishment failures where the request was provably not
  sent.
- `messages.create`'s `body` is optional when `mediaUrl` is present.

### Added
- 36 operations previously missing: Accounts fetch/update, Balance,
  OutgoingCallerIds, Message Media, Exports, account and recording
  Transcriptions, conference recording create, Usage Records (list plus
  the eight window subresources), SIP Registrations, Messaging Service
  sender phone numbers, and `openapiYaml()` / `openapiYml()`
  diagnostics.
- Monitor v1 Alerts: `client.monitorAlerts.list(_:)` (severity and
  date-window filters) and `fetch(sid:)`, with `iterate(_:)` /
  `nextPage(of:)` over the `/v1` `meta` envelope.
- `messages.createFeedback(sid:_:)` — delivery-quality feedback for a
  Message.
- `accounts.rotateKey()` — rotates the account's API key; the new key is
  returned on `AccountWithKey.apiKey` and excluded from `Mirror`,
  `dump()` and `debugDescription` output.
- `RequestValidator` for verifying `X-Twilio-Signature` webhook
  signatures (constant-time compare, default-port normalisation).
- MMS support (`mediaUrl` repeated keys), `ValidityPeriod`,
  `StatusCallbackMethod` on `messages.create`.
- `smsUrl` / `smsMethod` / `smsFallbackUrl` / `smsFallbackMethod` /
  `smsApplicationSid` on IncomingPhoneNumbers; list filters
  `friendlyName` / `beta` / `origin`; `messageStatusCallback` /
  `smsStatusCallback` on Applications; `recordingTrack` /
  `pauseBehavior` on recordings; `friendlyName` on SIP lists.
- `nextPage(of:)` helper; `/v1` lists follow `meta.next_page_url` on
  the configured product host only.
- Typed `Notification` and `CallEvent` models; new response fields
  (`track`, `advancedOptOut`, IncomingPhoneNumber `sms_*` /
  `subresourceUris` / `status` / `origin` / `emergency*`).

### Fixed
- **Recording audio no longer sends credentials to storage hosts**: the
  download follows the redirect itself, stripping `Authorization`
  whenever the host or scheme changes and refusing https-to-http
  downgrades.
- `notifications.list` / `calls.listEvents` decode the current
  envelope (the old models required a `total` the API no longer sends).
- `diagnostics.health()` decodes a healthy body (`warnings` optional),
  honours the configured session and timeout, works without
  credentials, and raises `ServerError` on 503.
- Task cancellation propagates to the HTTP layer on Linux and is never
  retried or wrapped.
- `Retry-After` is honoured as delta-seconds or an HTTP-date, capped at
  60 seconds; beyond the cap the rate-limit error is raised immediately.
- Every caller-supplied path segment is percent-encoded; `?` can no
  longer inject a query or `../` traverse paths.
- Spec-nullable fields are optional and unknown enum values decode to
  an `unknown` case instead of throwing.
- The API key never appears in `dump()` / Mirror output.

### Security
- Retry defaults no longer replay non-idempotent requests after
  timeouts or 5xx responses (duplicate call/SMS prevention).

### Docs
- README rewritten against the current API (correct counts, working
  `from: "0.9.2"` install line, honest cancellation and Retry-After
  wording); fictional `555-0100`-range example numbers throughout;
  SECURITY.md supported-versions table updated to 0.9.x.
