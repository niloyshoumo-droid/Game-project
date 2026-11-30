# Weekly Report - Week 1

**Week:** 1
**Student:** Niloy Shoumo Dhar (ID: 11230321236)
**Project:** 2D Penalty Shootout Game

## Completed tasks
- Created the Godot 4 project and the GitHub repository
- Organized folders: Scenes, Scripts, Assets, Weekly_Reports
- Built the main scene: field, goal, goalkeeper and ball
- Added direction selection (left, center, right) with a yellow aim marker
- Added shooting: the ball moves toward the selected direction
- Added result detection: Goal, Saved and Miss
- Added counters for goals, saves, misses and shots

## Progress
About 35%. A basic playable scene is available.

## Problems
- The ball and goalkeeper movement needed to finish at the same time to decide a result correctly
- A miss needed a clear definition, because power control is not added yet

## Solutions
- Used one shot timer so the ball and goalkeeper move together, and the result is checked when the timer ends
- For Week 1, a small random chance of an off-target shot is used to test miss detection. Shot power will replace it in Week 2

## Next week's plan
- Improve goalkeeper behavior
- Add shot power
- Add five attempts per match
- Add scoreboard, start screen, game-over screen and restart
