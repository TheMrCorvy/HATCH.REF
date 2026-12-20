# Visual and Transition Fix

## Step 1: Add a procedural walk cycle and overhead room layout

Use the `walking_out` presentation state to drive alternating feet and a body bob while the left-facing kaiju walks left through the room door and fully offstage from either scenario. Replace side-wall room shapes with a top-down floor, wall boundaries, a large trapezoid window, desk, short rectangular bed and door. Put the pillow at one end of the bed and center the curled kaiju on the mattress. Extract the city sun, moon, stars and shooting stars into one shared scene-sky resource and render that resource through the room window.

**Next:** `01-visual-transition-fix.md` -> Step 2.

## Step 2: Add a black scenario transition

Sequence scene changes as walk-out, fade to black, update the active scenario while black, fade into the destination, and close the room door before Sleep. Increase the configured wake, exit, fade, door, and sleep-entry durations so transitions take several seconds. Keep timings in the action configuration, enforce a safe minimum exit time, and ensure the screen returns to its scene if an action transition completes.

**Next:** `02-documentation-and-review.md` -> Step 1.
