# Room View and Scenario Transition Fix

## Objective

Correct the room perspective and make scenario transitions feel deliberate. The kaiju must visibly walk fully off the current scene, the screen must fade to black during the scenario swap, and the room must read as a top-down space with the kaiju resting on a bed.

## Authoritative documentation

- `Documentation/Design/03-kaiju-dithered-sprite-engine.md`
- `Documentation/Design/04-screens-flow-and-navigation.md`
- `Documentation/Plugins/04-scenarios-and-environments.md`
- `Documentation/Features/01-core-kaiju-actions.md`

## Ordered execution chain

1. Read these specifications and current transition/render code. Follow `01-visual-transition-fix.md` Step 1.
2. Continue through Step 2, then complete `02-documentation-and-review.md` Step 1.

## Decisions

- Keep the configured room exit, fade, and door timings dynamic, with a safe minimum exit duration so the full kaiju clears the stage.
- Walk out first; fade to black; swap scenario while black; fade the destination in; close the room door before starting Sleep.
- Render the room from overhead with top surfaces and the kaiju bed clearly beneath the sleeping pose.
- Match the walk direction to the kaiju's left-facing sprite and spread wake, exit, fade, door, and sleep-entry animation over several seconds.
- Share one celestial sky renderer between the city and the trapezoid room window, including the sun, moon, stars, and shooting stars.

```text
README.md
  └──► 01-visual-transition-fix.md -> Step 1
         └──► 01-visual-transition-fix.md -> Step 2
                └──► 02-documentation-and-review.md -> Step 1
```
