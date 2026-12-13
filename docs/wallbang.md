# Wallbang

`Sonuc` adds an opt-in wallbang toggle in the Combat tab. It works on the game's
own bullet raycast instead of sending crafted remotes, so the shot that reaches the
server still comes from the gun's normal code path.

## How it works

1. The script reuses the gun discovery already used by Silent Aim: it walks
   `PlayerGui.Home.hud.ActionArea.InputBegan` connections and reads the shoot
   function's upvalues (shoot at index 2, bullet at index 16). This identifies the
   live bullet function for the current GunController build.
2. A `__namecall` hook on the game metatable intercepts `Workspace:Raycast`.
   It is pass-through unless the call stack still contains that bullet function,
   so camera, ESP, Silent Aim target checks and any other raycast keep their
   original behaviour.
3. When the bullet raycast hits a non-character part, the hook re-casts with the
   same `RaycastParams` (cloned, so the caller's table is never mutated) and the
   struck parts added to the exclude list. If a character is found within
   6 obstacles and 25 studs of extra travel, that hit is returned to the gun.
   Otherwise the original result is returned unchanged.

Because the bullet function receives an ordinary `RaycastResult`, the gun builds
its usual `Hit`, `Distance` and `Cframe` payload for `ShootEvent`.

## Using it

- Toggle **Wallbang** in Combat. A gun must be equipped at least once so the
  bullet function can be found; otherwise the toggle reports
  "Gun function not found yet - equip a gun, then try again".
- Wallbang does not choose targets. It only lets a bullet that already travels
  toward an enemy continue through cover, so pair it with Silent Aim
  (with `Wall Check` off) or aim at the cover yourself.
- Disabling the toggle restores the `__namecall` it replaced. Throwing the script's
  Unload button also calls the same stop path. If another script hooks
  `__namecall` above ours, re-enabling chains onto that hook with a fresh wrapper
  instead of recursing, and disabling while it sits above us leaves it untouched
  and reports that in the notification.

## Limits

- Server-side validation is not modified. Prison Life computes damage from the
  shot payload, but if the current build adds a line-of-sight check on the
  server, no client-side change can bypass it. Confirm on the live game that a
  target behind a wall actually loses health.
- Only `Workspace:Raycast` is handled. Games or guns using `Ray`, `FindPartOnRay`,
  shape casts or projectile parts are unaffected.
- The two upvalue indexes (2 and 16) are the ones used by the existing Silent Aim
  module. If the GunController layout changes, discovery returns nil and
  wallbang stays off rather than guessing.
- Tested with a mocked executor only: gating, stack scoping, parameter cloning,
  penetration limits and hook restore. No Roblox play-test has been done.
