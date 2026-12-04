# Troubleshooting: symptom → cause

Run scripts/logs.fish --Short SHORT first. Linux log locations are under Steam's Proton
compatdata/1133870 prefix, in drive_c/users/steamuser/AppData/Roaming/SpaceEngineers2.

| Symptom | Likely cause | Fix |
|---|---|---|
| No plugin log file | Plugin did not load, or Steam/Proton dropped the launch argument | Check the newest game log for "Plugin NOT loaded"; keep the full -plugins:path argument as one quoted shell argument |
| Two plugin log files per run | Normal: bootstrapper then game process | Read the newest log. Do not bind ports, pipes, or files in the constructor |
| Black screen at main menu | Avalonia objects created too early, AllocConsole, or Harmony patching in the constructor | Create UI on the UI thread, log to file, and install patches lazily |
| TCP port already in use | Both startup processes bound the port | Start the listener lazily after VRageCore.HasValue and set ExclusiveAddressUse |
| Build error: file locked by SpaceEngineers2 | Game holds the deployed DLL | Build to bin/Debug and deploy a copy to bin/Deploy. Close the game before redeploying |
| Feature X is OFF | Required game hook or member changed | Run scripts/api-search.fish --Game2Dir PATH --Type REGEX or --Text REGEX; run scripts/compat-check.fish |
| MissingFieldException or MissingMethodException | Compiled code touches a game member whose type or signature changed | Use Bind.ReadAs<T>(obj, "Member") for unstable members, or rebuild against the installed game |
| Feature switched OFF mid-game | The plugin hook threw an exception | Use the logged exception and stack trace to fix the hook |
| Build error: game code outside the Game adapter | A non-Game file uses a game namespace | Move game-facing code into Game/ and pass plain data to the rest of the plugin |
| Patch installs but never fires | Wrong overload, inlined method, or hook attached to the other scene | Log once inside the patch; inspect the decompiled call site and client/server ownership |
| PATCH TARGET MISSING | Game update renamed or moved the target | Search with api-search.fish --Type or --Text |
| Game freezes | Unbudgeted engine-thread work | Slice loops to about 8 ms per tick and resume from a cursor |
| Server component reads null on client | Component is server-only | Read it from Sessions.Server |
| Action from server session does nothing | Some network operations need the client session | Call with the client session's entity |
| Writing a value has no effect | The value was snapshotted into native/Havok state | Apply at creation, then respawn or reload |
| Character spins or input sticks | Injected ControlData.Rotation delta persists | Withdraw the delta on the next tick |
| Ship sinks at 9.8 m/s² while hovering | GravityMultiplier trap | Hover through CustomGravity, not thrust force |
| Image is blank or striped | Avalonia bitmap layout issue | Use packed Width*4 stride, RGBA order, fill before assigning Source, and create a new bitmap per update |
| Plugin stops loading after Steam update | Compiled against a different game build | Rebuild with run-game.fish and inspect compat-check.fish |
| Game launches but plugin is not loaded under Proton | Proton configuration does not pass or support plugin loading | Confirm Steam's launch argument and inspect the newest Proton game log; report the setup as unsupported if injection still fails |

## Debugging technique

When a picture looks wrong, split the pipeline: dump raw data to a file from inside the game,
render it with a small standalone tool using the same source file, and dump the final buffer.
That separates bad input data from renderer or display problems. Count silent failures such as
NaN and empty results separately from exceptions.
