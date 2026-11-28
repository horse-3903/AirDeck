# Layouts

A layout is where every control sits and how it behaves. The Android app and the browser controller use the same format, so layouts move between them as text.

## The editor

Open Settings, Layouts, then Edit, or choose Customise layout in the app.

- **Select** - tap a control to select it. Controls in a group select the group first, and a second tap picks the member.
- **Move and resize** - drag to move. Size, width and height sliders stretch a control without changing its text size. Positions may go well past the screen edge in either direction.
- **Snapping** - positions and sizes snap lightly to other controls' edges, centres and sizes, with guide lines.
- **Anchor** - nine anchor points. Changing the anchor keeps the control where it is.
- **Hide** - hidden controls show faintly in the editor and disappear while playing.
- **Groups** - shoulders, left cluster, right cluster and the top row move together by default. Regroup them as you like.
- **Undo and redo** - a slider drag counts as one step.
- **Edit and Preview** - preview plays the layout live. Cancel asks before discarding changes.
- **Touch areas** - sticks have a width, height and corner rounding for their touch area. Zero means automatic.

## The layout library

- Save any number of named layouts, preview them, duplicate, rename and drag to reorder.
- A locked Default layout always sits last. Editing it creates an unsaved layout.
- Switch layouts mid-game from Quick settings.
- Importing one layout applies it and keeps a copy. Importing a whole library adds every layout.

## Suggested layouts

Racing, Platformer, Shooter, Fighting and Party games ship with placement and a full set of behaviour settings. Press Use to save a copy under that name and apply it.

| Layout | Tuned for |
|---|---|
| Racing | Tilt steering on the left stick, gradient triggers with a trigger curve, haptics tuned for triggers |
| Platformer | One direction at a time on the D-pad, crisp press and release haptics |
| Shooter | Floating left stick with a wide touch area, custom stick curve, drag triggers, stick click on a short hold |
| Fighting | Wider diagonal zone, crisp haptics, button triggers |
| Party games | Larger dead zone, large forgiving left stick area, gentle haptics |
| One-handed (right) and (left) | Built for one thumb: move or press one at a time. Stick and face buttons on the edge, triggers and bumpers above, Select and Start under the face buttons. Mirrored for the other hand |
| Large and forgiving | Big controls, wide dead zone, large touch areas and strong haptics for tremor or limited reach |

## Per-layout settings

The editor only changes geometry. How a layout plays is stored with the layout as overrides of your global settings. Sticks, D-pad, Triggers and Haptics each have a switch between Global defaults and This layout. The effective value is the layout override if there is one, otherwise the global setting. Each overridden row has a Reset.

Overridable settings: stick position, snap, dead zone, sensitivity, response curve, hold to click, invert, tilt steering and its range, dead zone and curve, D-pad single direction and diagonal zone, trigger mode and curve, and every haptics option.

## Sharing text

Layouts export as JSON with a version, the controls, the groups and an optional `behaviour` object.

```json
{
  "version": 2,
  "buttons": { "LEFT_ANALOG_STICK": { "visible": true, "scale": 1.0, "offsetX": 0.0, "offsetY": 0.0, "anchor": "BOTTOM_START" } },
  "groups": [ { "id": "left", "name": "Left cluster", "members": ["LEFT_ANALOG_STICK", "DPAD"] } ],
  "behaviour": { "curve": "precise", "tilt": "left" }
}
```

Flags in `behaviour` are true or false, choices are names, and the rest are numbers. A library export wraps layouts as `{ "version": 2, "presets": { name: { buttons, groups } } }`. Older texts without groups or behaviour still import. Custom curves are `{ "smooth": true, "points": [[x, y]] }`.
