# Wallbang resolver

`Sonuc` contains an opt-in, client-side `Workspace:Raycast` adapter. It is **disabled**
until the exact game build, controller and raycasting function are identified. The
repository does not establish those values or whether the server accepts hits through
walls. This feature does not change server validation, and a client-side hit is not
proof of damage.

Before executing `Sonuc`, supply `getgenv().NF_WallbangResolver` with these fields:

| Field | Value to record | Source |
| --- | --- | --- |
| `placeId` | Exact numeric `game.PlaceId` | Running target session |
| `placeVersion` | Exact numeric `game.PlaceVersion` | Same target session |
| `controllerPath` | Array of instance names starting under `game` and ending at the live gun controller script | Explorer in that build |
| `fireSource` | Exact string returned by `debug.info(f, "s")` | Inspected raycasting function `f` in that build |
| `resolveFireFunction` | Function accepting the controller instance and returning that same live function `f` | Runtime inspection of that build |
| `source` | Nonempty description of how those values were verified | Runtime inspection notes |

Do not replace missing values with guessed indexes. To locate `f`, inspect the equipped
gun controller and its input/shot callbacks; trace the exact function that executes
`workspace:Raycast` for a fired shot. Record its source and verify its identity is present
in the call stack while the raycast runs. Existing indices in `Sonuc` are **unverified**
for the current session. Verify `getcallingscript()` identifies the same controller and
that the executor exposes `getrawmetatable`, `setreadonly`, `isreadonly`,
`getnamecallmethod`, `getcallingscript` and `debug.info`.

The adapter only retries `Workspace:Raycast` calls from the verified script and function,
with an exclusion filter, and returns the original result if no character is found within
32 obstacles. It does not cover other ray APIs. Disable it in Combat or use Unload; if
another hook has since chained above it, it remains installed but inactive rather than
replacing that hook. A client restart removes such a remaining chain.

To verify, compare shots at a character with no wall and behind a wall, then check the
server-observed health change. Client tracers or a returned ray hit alone are insufficient.
