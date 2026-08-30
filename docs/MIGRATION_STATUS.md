# Live customization migration status

This matrix distinguishes source that has actually been ported from behavior
that is still supplied by an installed GNOME Shell extension. A local clone or
an item in the plan is not considered migrated.

| Current source | Stillglass owner | Status | Evidence / remaining scope |
| --- | --- | --- | --- |
| Popup Glass v6 | Shell | Ported | Native popup blur module, stable geometry-only invalidation and shared Shell surfaces are in the pinned Shell revision. |
| Silent Screenshot v1 | Shell / Desktop | Ported | Shell no longer paints a white flash. The guarded helper recognizes native quiet mode only when the running Shell executable matches the installed Stillglass package marker. |
| Ad-hoc Shell accent CSS | Shell | Ported | The current accent is a replaceable token, not part of the Stillglass identity. |
| Ad-hoc GTK 3/4 CSS | GTK theme | Ported | Matte popovers, Nautilus sidebar, accent token and 180 ms interaction states are in the pinned GTK revision. |
| Custom WhiteSur icon overlay | Icon theme | Ported | Custom application icons, the optional Firewatch folder palette and Adwaita panel overlay are staged and validated. |
| Blur My Shell 72 | Shell | Ported for the accepted surface profile | Stable native surfaces own popups, the panel and dock; overview and workspace backgrounds use actor blur, which is enabled only for a visible overview state with a positive actor allocation; the native lock-screen blur matches the profile; Nautilus glass is gated on its first client frame. The extension settings and generic application pipeline are not runtime inputs. |
| Dash to Dock 105 | Shell | Ported | The native dock owns placement, the accepted multi-monitor split, edge autohide, indicators, counters and the Stillglass schema. Derived user session modes, including the isolated F5 profile, start the same native host; the F5 contract rejects the stock overview dash fallback. No extension manifest, preferences process or runtime stylesheet is used. |
| Flourish | Shell | Ported | The accepted hover, neighbor, press and launch recipe is source-owned and connects directly to the native dock manager, with the stock overview dash as a fallback. |
| Just Perfection 36 | Shell | Ported for the active profile | The pinned Shell revision owns the configured 32 px panel, icon and indicator metrics, 0.8 animation tempo, hidden workspace rail and popup, disabled workspace peek, and app-grid workspace suppression. A zero-sized hidden workspace background is retained as a finite valid allocation during the transition. Unused extension options were not copied. |
| AppIndicator 65 | Shell / Icon theme | Ported | A GPL-attributed native StatusNotifierItem/DBusMenu host owns the accepted click roles, 16 px compact geometry and theme-name icon mapping. Six monochrome tray glyphs, including qBittorrent's pixmap override, are installed by the pinned icon theme; no extension schema, preferences or absolute home paths are required. |
| Weather O'Clock 25 | Shell | Ported by reimplementation | The pinned Shell revision shares the date menu's native weather client and renders its icon and temperature after the clock without extension settings or duplicate polling. |
| Window Title Pro 14 | Shell | Ported by reimplementation | The pinned Shell revision provides only the enabled behavior: focused application name, AppMenu and a 120 ms crossfade. No extension source or unused feature table was copied. |
| Nautilus first-frame blur workaround | Shell | Ported | Shell recognizes Nautilus windows but creates their background glass only after `WindowActor::first-frame`, preventing a standalone blurred rectangle during startup. |

## Acceptance boundary

Nothing in this matrix implies that the downstream Shell, GTK theme or icon
theme has been installed into the live session. A row becomes deployable only
after a staged build, rollback preparation and visual QA of the running desktop.
