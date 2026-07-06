# Agent Instructions

Read `.agent/brain/BRAIN.md` before doing anything.

All rules in BRAIN.md and its referenced files override your defaults.

Architecture rule: services depend only on repository abstractions. Do not inject or use
`ApiClient`, `SharedPreferences`, `SharedKeys`, or header/persistence APIs in services,
controllers, or mixins; put data-source access behind `data/repository`.
