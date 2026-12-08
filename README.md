# Days Since

A personal iOS app that counts the days since an event, such as the day you quit a habit.

- Track as many events as you like, each with a name, start date, color, and icon
- Reset an event to today; the finished streak is kept in its history, with your best streak shown
- Home Screen widgets: a small single-event widget, and a medium/large list of events
- Lock Screen widgets: circular, rectangular, and inline
- Tapping a widget opens that event

Requires Xcode 15 or later and an iPhone on iOS 17 or later. No third-party dependencies.

## First run

1. Open `DaysSince.xcodeproj` in Xcode.
2. Select the **DaysSince** project in the sidebar, then for **both** targets
   (`DaysSince` and `DaysSinceWidgetExtension`) open **Signing & Capabilities**
   and pick your **Team** (your Apple ID's "Personal Team" works).
3. Choose the **DaysSince** scheme and your iPhone (or a simulator), then press Run.
4. On a real iPhone the first time:
   - turn on **Settings > Privacy & Security > Developer Mode**
   - after installing, trust your certificate in **Settings > General > VPN & Device Management**
5. Add an event in the app, then long-press the Home Screen or Lock Screen to add a widget.
   On the small and Lock Screen widgets, long-press and choose **Edit Widget** to pick the event.

With a free Apple ID the app stops launching after 7 days; press Run in Xcode again to renew it.
Your events are kept as long as you don't delete the app.

## If signing fails

Bundle IDs and the App Group all derive from one build setting, `BUNDLE_ID_PREFIX`
(currently `com.jackwalsh`). If Xcode says an identifier is unavailable, change the prefix
to something unique: select the project (not a target) > **Build Settings** > search for
`BUNDLE_ID_PREFIX` and edit it there.

If the app shows "Widgets can't see these events yet", the App Group wasn't provisioned.
Check that both targets list the same App Group under **Signing & Capabilities** and
that both use the same Team.

## Layout

| Folder | Contents |
| --- | --- |
| `Shared/` | Event model, JSON storage in the App Group container, colors and icons. Compiled into both targets. |
| `DaysSince/` | The app: event list, detail screen, add/edit sheet. |
| `DaysSinceWidget/` | The widget extension: single-event widget, event list widget, and the event picker. |

Day counts use calendar days, so they roll over at local midnight.
