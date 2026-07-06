# Checklist: home-upcoming-events-banner

> **Status:** 7/7 files done
> **Pattern:** registered customer events API -> home service -> home controller mixin -> reminder banner
> **Correct pattern:** endpoint in `Endpoints`, repo returns `ApiResult<Response>`, service returns plain event models, controller owns loading/list state

---

### ~~lib/core/utils/endpoints.dart~~ ✅
- [x] Add `customerUpcomingEvents` endpoint

---

### ~~lib/features/home/data/model/customer_event_model.dart~~ ✅
- [x] Add tolerant customer event model parser for upcoming events

---

### ~~lib/features/home/data/repository/home_repo.dart + home_repo_impl.dart~~ ✅
- [x] Add `getUpcomingEvents` contract and implementation

---

### ~~lib/features/home/domain/service/home_service.dart + home_service_impl.dart~~ ✅
- [x] Add `getUpcomingEvents` returning plain event models and skip guest/anonymous users

---

### ~~lib/features/home/presentation/mixin/home_events_mixin.dart~~ ✅
- [x] Add focused upcoming event state/load logic

---

### ~~lib/features/home/presentation/controller/home_controller.dart~~ ✅
- [x] Compose events mixin and load events with home

---

### ~~lib/features/home/presentation/widgets/reminder_banner.dart + home.dart~~ ✅
- [x] Render dynamic event cards below search and hide banner when empty
