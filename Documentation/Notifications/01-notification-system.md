# Notifications: 01 Push Notification System

## 1. Overview

The Unix Tamagotchi notification system serves two primary functions:

1. **Kaiju Care & Containment Alerts** — notifying players when their Titan's vitals reach critical thresholds.
2. **Partner Activity Notifications** — reinforcing the couple bond by surfacing your partner's containment and care actions in real-time.

Phase 2 introduces Android SOLO notifications through Firebase Cloud Messaging (FCM). Phase 3 adds iOS delivery via APNs and evolution alerts. Phase 4 adds partner, squad, pairing and group events. The offline PoC has no push delivery. Supabase Edge Functions check each recipient’s preferences before dispatch.

---

## 2. Notification Types

### 2.1 Emergency Care Alerts

Triggered when a Kaiju's stat drops to a critical threshold and **no group member is currently online**.

| Trigger            | Threshold                 | Terminal-Style Copy                                                                         |
| ------------------ | ------------------------- | ------------------------------------------------------------------------------------------- |
| Hunger critical    | `hunger < 15`             | `[ SYS_DIAG ] WARN: NUTRITION_FAIL. <KaijuName> requires human sphere feeding immediately.` |
| Energy critical    | `energy < 10`             | `[ SYS_DIAG ] WARN: REACTOR_DEPLETED. <KaijuName> needs rest. INITIATE DORMANCY SEQUENCE.`  |
| Happiness critical | `happiness < 10`          | `[ SYS_DIAG ] WARN: AGITATION_CRITICAL. <KaijuName> shows signs of containment breach.`     |
| All stats critical | all three core stats < 15 | `[ SYS_DIAG ] PRIORITY_OMEGA: TITAN UNSTABLE. <KaijuName> requires immediate intervention.` |

**Deduplication**: If one group member resolves the issue while others still have the notification unread, cancel queued alerts and request dismissal on other devices where supported.

---

### 2.2 Partner Action Notifications (Couple Mode)

Direct actions notify the offline partner after server confirmation. Work and study summaries originate from server completion events. Default: enabled. Can be toggled off per user.

| Action                     | Copy                                                                                    |
| -------------------------- | --------------------------------------------------------------------------------------- |
| Feed                       | `> <PartnerName> fed <KaijuName> a ball of humans. SATURATION +25.`                     |
| Sleep                      | `> <PartnerName> helped <KaijuName> rest. ENERGY RECHARGING.`                           |
| Play                       | `> <PartnerName> played with <KaijuName> (toy skyscraper smashed). JOY INDEX ELEVATED.` |
| City Rampage (Work)        | `> <KaijuName> completed city rampage shift. +<CreditsEarned> CREDITS EARNED.`          |
| Demolition Academy (Study) | `> <KaijuName> completed demolition study. INTELLECT ELEVATED.`                         |

---

### 2.3 Milestone & Anniversary Notifications

Scheduled by Supabase Edge Function cron jobs (`pg_cron`).

| Milestone          | Trigger                                  | Copy                                                                              |
| ------------------ | ---------------------------------------- | --------------------------------------------------------------------------------- |
| Kaiju birthday     | 1 year since `kaijus.created_at`         | `[ ANNIVERSARY_LOG ] <KaijuName> has completed ONE YEAR. Celebrate together.`     |
| Couple anniversary | Custom date set at COUPLE group creation | `[ PAIR_BOND_ANNIVERSARY ] <N> YEARS LOGGED. Status: NOMINAL.`                    |
| Kaiju evolution    | Lifecycle phase threshold reached        | `[ EVO_MGR ] <KaijuName> has reached a new lifecycle phase. Check your terminal.` |

---

### 2.4 Inactivity / Comeback Notifications

Sent when no group member has opened the app within the configured window.

| Window   | Copy                                                                              |
| -------- | --------------------------------------------------------------------------------- |
| 8 hours  | `[ IDLE_ALERT ] <KaijuName> is waiting. Last interaction: 8 HOURS AGO.`           |
| 24 hours | `[ SYS_WARNING ] <KaijuName> shows elevated decay metrics. Return to terminal.`   |
| 48 hours | `[ CRITICAL_IDLE ] SYSTEM DEGRADATION DETECTED. <KaijuName> needs care urgently.` |

---

### 2.5 Group Event Notifications

| Event                          | Copy                                                                                 |
| ------------------------------ | ------------------------------------------------------------------------------------ |
| Pair-bond invite received      | `[ PAIR_BOND_REQUEST ] <SenderName> wants to establish a PAIR_BOND. Accept?`         |
| Partner joined group           | `[ SYS_LOG ] <PartnerName> has joined the session. PAIR_BOND ACTIVE.`                |
| Partner left / group dissolved | `[ DISSOLUTION_ALERT ] PAIR_BOND terminated. Check SOLO roster for eligible clones.` |

---

## 3. Technical Architecture

```mermaid
flowchart TD
    DB["Supabase PostgreSQL\n(stat update trigger / pg_cron event)"]
    EdgeFn["Supabase Edge Function\n(notification_dispatcher)"]
    Prefs["notification_preferences table\n(quiet hours, opt-outs)"]
    FCM["Firebase Cloud Messaging\n(Android and iOS delivery gateway)"]
    APNs["Apple Push Notification Service\n(iOS)"]
    Android["Android Client"]
    iOS["iOS Client"]

    DB -->|Trigger / Cron| EdgeFn
    Prefs -->|Filter preferences| EdgeFn
    EdgeFn -->|POST| FCM
    FCM -->|iOS| APNs
    FCM --> Android
    APNs --> iOS
```

### Edge Function Trigger Sources

| Source                                           | Notification Type                     |
| ------------------------------------------------ | ------------------------------------- |
| PostgreSQL trigger on `kaijus` stat update       | Emergency care alerts                 |
| Supabase Realtime presence (all members offline) | Emergency care alerts                 |
| `pg_cron` scheduled job                          | Milestones, anniversaries, inactivity |
| Realtime broadcast on group action               | Partner action notifications          |

---

## 4. Per-User Notification Preferences

```sql
CREATE TABLE public.notification_preferences (
    user_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
    emergency_alerts BOOLEAN NOT NULL DEFAULT true,
    partner_action_alerts BOOLEAN NOT NULL DEFAULT true,
    milestone_alerts BOOLEAN NOT NULL DEFAULT true,
    inactivity_alerts BOOLEAN NOT NULL DEFAULT true,
    -- Interpret wall clock times in the user's IANA timezone.
    quiet_hours_start TIME DEFAULT '22:00',
    quiet_hours_end TIME DEFAULT '08:00',
    timezone TEXT NOT NULL DEFAULT 'America/Argentina/Buenos_Aires',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

Quiet hours are enforced server-side in the Edge Function dispatcher — notifications generated during quiet hours are queued until `quiet_hours_end`. Recheck membership and relevance before delivery. Drop expired invites and resolved alerts. Never include a pairing token in a push.

---

## 5. Flutter Integration (`firebase_messaging`)

```dart
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static Future<void> initialize() async {
    final fcm = FirebaseMessaging.instance;

    // Permission request is mandatory on iOS
    await fcm.requestPermission(alert: true, badge: true, sound: true);

    // Authenticated server operation restricted to this user's device token.
    final token = await fcm.getToken();
    if (token != null) await registerDeviceToken(token);

    // Foreground: render as terminal-style in-app overlay instead of OS banner
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      TerminalOverlay.show(
        text: message.notification?.body ?? '',
        prefix: '> SYS_MSG',
      );
    });
  }
}
```

> `registerDeviceToken` is a proposed server operation. The single `fcm_token TEXT` column is already included in the `profiles` DDL in `Architecture/05-database-and-auth.md`. It covers one registered device per profile. Delivery across multiple devices needs separate device registrations.
