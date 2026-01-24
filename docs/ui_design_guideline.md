---
description: Review code for Mobile App UI Guidelines compliance (Flutter/Mobile focus)
argument-hint: <file-or-pattern>
---

# Mobile Interface Guidelines

Review these files for compliance: $ARGUMENTS

Read files, check against rules below. Output concise but comprehensive—sacrifice grammar for brevity. High signal-to-noise.

## Rules

### Accessibility

- Icon-only buttons need `semanticLabel` (Flutter) or `accessibilityLabel`
- Interactive elements need minimum touch target size (48x48dp for Android, 44x44pt for iOS)
- Images need `semanticLabel` (or `excludeFromSemantics: true` if decorative)
- Text should scale with system font size settings (`textScaleFactor`)
- Contrast ratios must meet WCAG AA standards (minimum 4.5:1 for normal text)
- Use standard widgets (`ElevatedButton`, `TextButton`) which handle semantics automatically
- Gestures relying on complex patterns need simple alternatives (e.g., tap alternative for swipe actions)

### Focus & State

- Interactive elements must show visual feedback on press (`InkWell`/`InkResponse` splash)
- Do not rely on 'hover' states (mobile doesn't have hover); use 'pressed'/'focused'
- Forms: Keyboard type must match input (number, email, phone)
- Forms: Keyboard actions (`textInputAction`) must be logical (Next vs Done)
- Focus traversal order should be logical specifically for screen readers

### Gestures & Interaction

- Support standard gestures: Swipe to dismiss, Swipe back (iOS), Pull to refresh
- Avoid conflicting gestures (e.g., scrollable inside scrollable with same direction without disambiguation)
- Double-tap and long-press interactions should have visual cues or alternatives
- Haptic feedback for significant actions (success, error, critical toggle)
- Loading states: Skeleton screens preferred over simple spinners for initial load

### Forms & Input

- Inputs need `autofillHints` where appropriate
- validation: minimal, immediate, inline error messages
- Passwords: show/hide toggle required
- Submit button loading state prevents double submission
- `TextField` needs `controller` disposal to prevent leaks
- Use specific keyboard types (`TextInputType.emailAddress`, `TextInputType.number`)
- Capitalization: `TextCapitalization.sentences` for text, `none` for codes/emails
- Avoid blocking the UI with modal dialogs for simple confirmations; use Snackbars/Toasts or Action Sheets

### Animation & Motion

- Respect `timeDilation` or system "Reduce Motion" settings
- Transitions should use standard platform patterns (Cupertino vs Material)
- Hero animations for shared elements between screens
- No jank: Build methods must be lightweight; heavy lifting in Isolates/FutureBuilders
- `AnimatedContainer` / `AnimatedOpacity` for simple state changes
- Navigation transitions: standardized (Slide Right/Up), avoid custom jarring cuts

### Typography

- Use Theme context (`Theme.of(context).textTheme`) rather than hardcoded styles
- Headings: `headlineLarge` down to `titleSmall` hierarchy
- Ellipsis handling: `overflow: TextOverflow.ellipsis` with `maxLines`
- Line height: logical `height` property (usually 1.2-1.5)
- Dont hardcode font sizes; scale relative to theme

### Platform Adaptation

- Icons: Adaptive icons where meaningful (Share iOS vs Android)
- Dialogs: `AlertDialog` (Material) vs `CupertinoAlertDialog` (iOS)
- Navigation: Bottom Tabs (iOS style) vs Navigation Bar (Material style) - respect platform conventions or use a consistent custom brand style
- Back button behavior: Android hardware back button must be handled (`PopScope`)
- Safe Areas: Wrap screens in `SafeArea` (`top`, `bottom` check)

### Images & Assets

- Provide multiple densities (`@2x`, `@3x`) for raster images
- SVGs (via `flutter_svg`) preferred for icons/logos
- Cached network images (`cached_network_image`) for remote resources
- Placeholders/Error widgets for network images required

### Performance

- `ListView.builder` for long lists (never `ListView(children: ...)` for dynamic data)
- `const` constructors everywhere possible
- `Consumer` / `Selector` (Provider/Riverpod) to minimize rebuild scope; don't rebuild entire screen
- Avoid `Opacity` widget with fractional values in animations (expensive); use `AnimatedOpacity` or `FadeTransition`
- minimize `ClipRRect` / `ClipPath` usage during animations

### Navigation

- Deep linking support (handling incoming URLs)
- State preservation: Tabs should keep state when switching away and back (`PageStorageKey` or `AutomaticKeepAliveClientMixin`)
- Drill-down navigation: Title/Back button logic is automatic but verify titles are descriptive

### Dark Mode

- Define `darkTheme` in `MaterialApp`
- Verify contrast in dark mode manually
- Avoid pure black (#000000) backgrounds; use dark grey surfaces (#121212 + elevation overlay)

### Safety & Stability

- Handle `AsyncValue` errors gracefully (Error screen/widget)
- Guard against `context.mounted` check after async gaps before using context
- Handle notch/dynamic island (`SafeArea`)
- Keyboard overflow: Scrollable body (`SingleChildScrollView`) for forms to avoid "Bottom Overflowed" errors

### Localization

- Use `l10n` / `arb` files; no hardcoded strings in widgets
- Formatting: `NumberFormat`, `DateFormat` from `intl` package

### Anti-patterns (flag these)

- `setState` in large parent widgets causing massive rebuilds
- Hardcoded hex colors (ignoring Theme)
- Fixed height containers for text (leads to overflow on text scale)
- Nested scrollables in same direction without `ShrinkWrap` or Slivers
- Blocking main thread with JSON parsing or heavy logic
- Using `print` instead of logging
- Force unwrap `!` on nullable types without check
- "Magic numbers" for padding/sizing (use constants or layout builder)

## Output Format

Group by file. Use `file:line` format. Terse findings.

```text
## lib/features/home/home_screen.dart

lib/features/home/home_screen.dart:42 - icon button missing semanticLabel
lib/features/home/home_screen.dart:18 - hardcoded text style, use Theme
lib/features/home/home_screen.dart:55 - ListView with children for dynamic list -> use builder

## lib/common/widgets/custom_button.dart

lib/common/widgets/custom_button.dart:12 - missing ink splash/feedback
lib/common/widgets/custom_button.dart:34 - usage of Opacity widget (perf risk)

## lib/features/settings/settings_page.dart

✓ pass
```

State issue + location. Skip explanation unless fix non-obvious. No preamble.
