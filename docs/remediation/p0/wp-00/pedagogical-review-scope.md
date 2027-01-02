# WP-00 · Educational scope

**HOLD · All proposed units pending.** PED-01–04, REL-01, CI-01, AI-01, A11Y-01. Use the [audit inventory](../../../audits/p0-baseline/audit-report.md) and shipped arrays over historical README totals.

## Native review inventory by family

Review category | Assets and embedded sources to include
---|---
Objectives and knowledge | assets/knowledge/catalog.json (5 sources, 32 competencies, 3 articles), revisions and imported overrides, knowledge_catalog/coverage, coverage text and claims, RIS source snapshots and goal mappings
Curriculum and added practice | assets/curriculum and practice for grades 1–4, 80 goals, 400 tasks including 160 additions, 296 closed and 104 open. Numbers, choices, sequences, practical steps, writing, sourceTask links, visual codes, cards, worked solutions and self-review
Guided paths and connections | assets/paths math, german, links and bridges, previous/starter/focus/round links, examples, scaffolds, applications, reflection and transfer. learning_path, path_material_text, path_language_text variants, view material, figures and exercises
Rounds | assets/rounds.json, 120 math, 32 focused and 72 reading, sizes, themes, interests and foundations. round_task, round_visual_plan, math_story, topic displays, contextual stories, visuals and retry paths
Workshops | assets/workshops.json, 56 number and 105 provisional language tasks, four provisional workshop links, languageResources, competency graph, rules, number_task, language_task, token_order, workshop_task, material and workshop strings
Dart exploration and transfer | lib/model/discovery_tasks.dart, discovery_grade_1 through 4, discovery_extra and l10n/discovery_* parts. Science, English, travel, math, German, music, art, design and movement, 50 per grade per area including transfer. Pair, multiple, order, numeric, distractors, maps and instructions
Number foundations and generators | number_board, number_discovery and text, number_trail, dot_pattern, quantity_foundations, foundation_variety, math_guide early/later, grouping, exchange, number houses, subitizing, Dienes and story bridges. Include ranges, seeds, display variants and generated answers
Language and open production | language_foundations and content, reading/listening, storybook, free story, spelling_notebook and spelling_practice, user-derived examples, case, graphemes, accepted orders, normalization, open_task_review and prompts
Support and accessibility | lib/model/messages* and locale inputs, assets/help/tr_TR.json, help_translations, de-AT/tr-TR fallback, English items, lib/services/learning_companion.dart, companion text, hints, retry cues, narration, pronunciation, semantics, focus steps, alternative inputs and visual descriptions in lib/view
Experience and motivation | assets/story images, lesson and adventure scenes, world themes, dino, companion, rewards/shop, encouragement, learning_session, day plan, time and pauses, movement/number/picture/story break games and texts
Evidence and interpretation | Curriculum, discovery and round controllers, practice_catalog, routing, observation modes, answer_pattern and text, learning_progress, recap, report_overview, progress and archive views. Review feedback, adaptation, error attribution and every visible summary

Dart names refer to lib/model unless otherwise indicated. Trace tool/*.mjs authoring inputs to shipped output. Treat the browser prototype and external study instruments as separate scopes. Reconcile category coverage against all registered constructors, assets and rendered routes before relying on an exclusion.

## Proposed B review cards

Grade 2, Austrian German, single short session. Each row is an independent review unit with the shared dependencies below. Keys are current implementation values for **second-pass comparison only**. Reviewers receive a separate blind packet first.

ID and objective | Prompt/context and current key | Material, access and variation | Hint and explanation to check
---|---|---|---
curriculum:M2.01:1 · positional notation | Compose 5 hundreds, 0 tens and 6 ones, numeric 506 | Symbolic text, labeled numeric entry and spoken place names. Fixed values, test equivalent parsed forms, blank, malformed and wrong input | Empty tens place and zero wording, 500 + 6
curriculum:M2.01:2 · magnitude | Ascending order 36, 63, 67, 76 | Text tiles, named positions and non-drag selection with undo. Review attempt-seeded shuffle and forced first swap when already sorted, all 24 orders | Compare tens then units, explanation of 63 versus 67
curriculum:D2.03:1 · procedural comprehension | Bean planting instructions, action before watering, select “Die Bohne in die Erde drücken.” | Full heading, passage and three options in reading order, independent focus. Fixed choices, check alternative preceding actions | Sentence before “Gieße”, sequence in explanation
curriculum:D2.03:3 · key information | Plant care passage, identify topic word “Pflanze” among three choices | Full text and labeled choices with accessible selection. Fixed options, test capitalization and distractor cues | Object of care and topic explanation

For **each** ID bind exact asset record, goal and effective Austrian curriculum reference (including D2.03 mapping A2.04 where relevant), de-AT prompt, options, hint, feedback, retry and deterministic companion messages, labels, layout and semantics. No task-specific image or additional generated prompt in these records. Exclude decorative scenes unless reviewed. Verify OS locale changes cannot load other help. Bind `CurriculumTask.matches`, numeric parsing or exact chosen option/sequence, attempt handling, support flags and error patterns. Check incomplete, incorrect, assisted, retry and correct feedback. Allow pause and immediate exit. No stored observation, mastery, recommendation, rewards, report or reading-fluency inference. Record accommodation effects especially spoken text. Validate absence at sinks.

## WP-03 · Bind scope to promotion

- Reuse `tool/check_learning_release.py --review <fresh-private-directory>` for aufgaben.csv, abgleich.csv and SHA256SUMS. Supplement blind sheets with neutral option sets, unsolved tiles, actual rendered context and accessible equivalents. Keep hints, keys and ordered solutions separate until blind solutions are recorded. `tool/check_curriculum.py` compares RIS and catalog hashes and permits pending revision 1. Require independent in-scope mapping even if those checks pass.
- Preserve exported IDs and runtime taskId mapping. Suffixes are positional. Never compact arrays and silently turn D2.03:3 into :2. Freeze original coordinates, reject reordered or reused IDs pending explicit migration. Give embedded units stable family and variant IDs independent of display text.
- Create a versioned dependency manifest with canonical per-unit SHA-256, full asset provenance, referenced Dart rules, visuals, localization, generator parameters, policy and edges to downstream decisions. Record role, date, scope, result, exceptions and opaque private reference per digest. Unknown edges block promotion. Invalidate affected units and dependents on change, whole family for generator edits. Recheck layout for access and meaning. Preserve unchanged educational decisions on unrelated packaging edits.
- Use an explicit four-ID sequence through existing controllers. Restrict startIndex, selectGoal, next, restart, resume, openRoute, transfer and practice selection before creating any exercise. Reject discovery, other workshops, knowledge, storytelling, games, editor and deep navigation. Test all grades, stale drafts, invalid IDs, general menus, back stack, help and direct factories. Instrument render, semantics, scoring and writer boundaries. Require exact allowed set and no forbidden effects. Fail promotion for unclassified reachable additions, pending or stale decisions and bypassed checks.

## WP-04 · Independent review

Austrian primary teachers solve each blind version and map grade expectations and omissions. Language editor checks alternatives. Reconcile disagreements against abgleich.csv and actual interactions, documenting corrections and repeat review by digest. Verify all permutations and representative seeds, valid/invalid numeric boundaries and each distractor. Special education and psychology reviewers test load, accessible alternatives, help, retries, isolated error, pressure and opt-out. Rehearse delayed/transfer and report cases synthetically for any future claims. For B demonstrate they remain unavailable. Require independent physical accessibility results and no unresolved in-scope discrepancy before recommending a gate decision.
