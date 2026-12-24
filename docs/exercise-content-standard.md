# Exercise content and media standard

This document defines the content contract for every exercise detail page in the app.

## Page layout
1. Exercise name, aliases, category and favourite action.
2. Three selectable presentation modes:
   - **Anatomical 3D:** anatomical model with an optional muscle-highlight overlay. The muscle overlay is a toggle within this mode, not a separate fourth mode.
   - **Real athlete video:** genuine recorded demonstrations.
   - **Realistic 3D athlete animation:** clothed athletic model demonstrating the movement.
3. Media gallery containing every distinct, useful asset available for the exercise. Do not arbitrarily limit the number of views.
4. Technique and coaching information, then target muscles, equipment and classification.

## Media coverage
For every asset, retain its source and URL and record its kind, camera/view angle, and movement stage when known. Support front, side, rear, three-quarter, top, bottom and close-up views. Support start, middle, end and full-cycle stages. Keep multiple distinct angles and clips; remove only exact duplicates, broken files, or genuinely redundant copies. A missing angle is not a reason to fabricate an asset. Group media by the three presentation modes and let users switch modes.

## Coaching information
Populate each field when reliable exercise-specific information is available:
- setup and starting position;
- step-by-step execution;
- breathing: when to inhale, exhale, and any bracing or breath-hold guidance;
- tempo and controlled range of motion;
- posture, joint alignment and stabilization;
- short coaching cues;
- common mistakes and how to correct them;
- safety cautions and equipment setup;
- easier regressions, harder progressions and variations.

Breathing and technique are exercise-specific. Do not copy one generic breathing rule across all exercises. Do not invent missing details. If a cue is uncertain or depends on load, training experience or medical context, label it accordingly and prefer conservative wording.

## Muscle mapping
Store primary, secondary and stabilizing muscles separately. Map them to canonical IDs in `catalogue/muscles.json`; retain original source labels separately during imports so mappings can be audited.

## Data and import rules
- Preserve the original provider, source record ID and source URL for every imported record.
- Merge duplicates by canonical exercise identity, not merely by similar names.
- Keep provider-specific media records; one exercise can have many assets from many providers.
- Keep English canonical names and IDs stable; add Persian and other translations as localized fields.
- Never mark an unavailable media mode as available.
- The JSON contract is defined in `schemas/exercise-v2.schema.json`.

## Current scope
The repository already contains an OpenGym-derived catalogue, an ExerciseDB import file, and a media-source index. This standard describes how those sources should be normalized together; it does not claim that every exercise already has all three media modes or all camera angles.
