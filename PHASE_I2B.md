# URBAN LEGACY — Phase I.2B campus social appointments

Base: recovered latest I.2A from authorized transfer pack. Preserved all previous project content. Reviewed other chat's Master Integration Pack: GHI draft's invitation and daily trust model already partly integrated in I.1 and I.2A; reused the concept in the existing richer campus controller instead of overwriting it. Later phase drafts preserved in handoff, not merged out of order.

## Implemented and tested
- Available familiar campus students independently offer a study invitation upon approaching the player. Chat can accept one library appointment when trust >= 1 and needs/schedule allow; class, rest, meal, no trust or remote invitation rejected.
- College library and hostel sixth-floor library use actual existing room and lift. For an NPC in the same room, keep their physical actor and walk through authored corridor targets. For another floor, NPC travel is simulated by timed schedule (not an animated NPC elevator trip), then the NPC spawns in the correct floor and walks to the library. Player uses existing physical lift.
- Persistent appointment with student, player identity, destination floor, travel ETA and deadline. Explicit cancellation, timeout, existing library action priority, only initiating character can complete. No reward until NPC arrives and player physically approaches and completes existing study animation. Daily completion cap; group study, trust, normal knowledge and skill recorded in existing saved state. Study cancellation no longer grants normal or group reward.
- Updated handoff includes exact recovered original patch pack, historical checklist, W mission/cinematic plan and latest feedback/Legacy Bond clarification. No APK produced; no later-phase feature marked done.

## Runtime test evidence
Godot 4.8 editor import, isolated headless tests: 14 suites, **457 passing assertions** including 21 college group study and 13 hostel group study new checks. First campus suite had an intermittent ObjectDB shutdown warning that was absent on rerun; original log retained. Final selected logs have no assertion failure or reported error/warning. Device visual, input, voice and FPS acceptance remain pending.

| Suite | Pass |
|---|---:|
| campus14 | 38 |
| character_effects_f | 25 |
| cinematic_g | 49 |
| group_study_i | 21 |
| hostel_group_i | 13 |
| interaction_g | 39 |
| navigation_h | 43 |
| shop23 | 33 |
| social_i | 27 |
| street_ai19 | 49 |
| student15 | 40 |
| student_ai18 | 15 |
| venue_i | 37 |
| video_h | 28 |
| **Total** | **457** |

## Next
I.2C: complete worker lifecycle and actor-category census, deepen NPC routine/invitations. Existing street route geographical coverage remains 99.51%; not a measured fraction of all NPCs. Keep metro crowd/queue network integration at N, separate intercity at O/P; do not skip open I acceptance and move to J prematurely. 
