# Technical Implementation: Terminal Status Bar Overflow

## Step 1: Constrain the diagnostic rows

In `apps/mobile/lib/core/widgets/system_header_bar.dart`, give each of the three
header and footer fields a proportional `Expanded` allocation. Keep each field
to one line and use ellipsis overflow. Align the center field centrally and the
right field to the trailing edge. Preserve the existing palette and typography.

> **NEXT STEP:** Proceed to [Step 2: Rebuild and documentation sync](#step-2-rebuild-and-documentation-sync).

## Step 2: Rebuild and documentation sync

From `apps/mobile`, rebuild and launch on an Android phone emulator. Confirm
both bars fit without a `RenderFlex` overflow at the emulator's narrow viewport.
Ensure `Documentation/Design/02-terminal-component-library.md` states the
single-line, proportional-width, ellipsis behavior. This step is the final
verification and documentation sync step for this bugfix chain.

> **FINAL STEP:** Report the build result and confirm documentation sync.
