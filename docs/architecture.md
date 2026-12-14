# Local architecture

## Storage

All application data is stored with SharedPreferences:
- `nutrivision.auth.session`
- `nutrivision.auth.credentials`
- `nutrivision.<uid>.profile`
- `nutrivision.<uid>.meals`
- `nutrivision.<uid>.recipes`

No Firebase SDK or cloud backend is used.

## Provider graph

Local auth providers feed `currentUidProvider`. Profile, meal, and recipe providers
create local repositories keyed by that uid. Riverpod stream providers emit updates
after local writes.

## AI and networking

Gemini can use a compile-time `GEMINI_API_KEY`. `USE_FAKE_AI=true` provides
deterministic local demo data. Nutrition APIs remain optional external HTTP services
through Dio and do not persist server data outside the device cache.
