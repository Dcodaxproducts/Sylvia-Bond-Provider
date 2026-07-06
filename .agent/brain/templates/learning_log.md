# Learning Log

> Project-specific corrections and lessons.
> Add only lessons from this project.
> If a lesson becomes a global working rule, update startup_repo `skills/` directly.

| Date | Area | Lesson |
|------|------|--------|
| 2026-06-24 | Settings API | Keep settings repo map-only and service-parser-only, even for profile/business forms. Do not let service/controller touch `ApiClient`, persistence, or Flutter form primitives. |
| 2026-06-24 | Provider business info | Treat provider approval/status/verification fields as read-only response state; never send them in provider PATCH bodies. |
