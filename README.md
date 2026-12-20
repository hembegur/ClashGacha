# ClashGacha

## Run locally

1. Run `rokit install` to install the pinned Rojo and Wally versions.
2. Run `wally install` when you add or update a package in `wally.toml`.
3. Run `rojo serve` from the repo root. Open ClashGacha in Roblox Studio and connect to the server from the Rojo plugin.
4. Press **Play** in Studio to check your changes.

Run `rojo build -o ClashGacha.rbxlx` to generate a standalone place file for local testing. For editors with Luau language server support, run `rojo sourcemap --watch --output sourcemap.json` in a separate terminal to keep the Studio instance map current.

## Test a match

Press **Play** in Studio and focus the game viewport. Hover over a bank or bridge and press **F** for a red North troop or **G** for a blue South troop. Place one of each near the same bridge to watch a duel. The server accepts up to 32 active troops on walkable tiles.

Hold **Shift** with **F** or **G** to spawn a heavy test troop. Try **F** and **Shift+G** on the same tile. Both have a 1-stud collision radius. In open space, the weight-1 troop moves three times as far as the weight-3 troop when they separate. You can inspect each rig's `Weight` attribute in the client view.

The server clones `ReplicatedStorage.Models.Maps.GrayTestArena` and simulates each troop as data. [Pathfinding](src/server/Services/TroopService/Pathfinding.luau) uses eight-way A* routing with diagonal corner checks. Troops pursue nearby enemies and despawn at zero health or on reaching the opposite end of their lane. Edit the prototype stats in [TroopClass](src/server/Services/TroopService/TroopClass.luau).

### Check movement replication

[TroopNetwork](src/shared/Modules/TroopNetwork.luau) sends initial state, spawns, health changes, and removals through a reliable `RemoteEvent`. While troops are active, an `UnreliableRemoteEvent` sends full position and facing updates at a target of 15 Hz. Clients discard stale frames and interpolate between poses.

In Studio's **Client** view, select `Workspace.Troops` to inspect `MotionUpdatesPerSecond` and `MotionBufferBytesPerSecond`. The latter measures received motion buffers before transport overhead or compression. Each troop adds 20 bytes per update. The rigs exist only on clients.

The arena, dummy, and player spawn are stored as Rojo assets under `assets/`. To keep Studio model edits across builds, export the edited template back to its corresponding `.rbxm` file.

## Source layout

| Folder | What goes here |
| --- | --- |
| `src/server/Services` | Server-owned systems such as inventory, rewards, and persistence |
| `src/server/Modules` | Classes and helpers used only on the server |
| `src/client/Controllers` | Client systems for UI, input, and presentation |
| `src/client/Modules` | Classes and helpers used only on the client |
| `src/shared/Modules` | Classes, helper functions, and public types used by both sides |

Rojo syncs `src/server` to `ServerScriptService.Server`, `src/client` to `StarterPlayer.StarterPlayerScripts.Client`, and `src/shared` to `ReplicatedStorage.Shared`. Because shared modules replicate to clients, keep authoritative state and reward logic in `src/server`.

## Add a module

1. Create a PascalCase `.luau` file in the folder that owns the code and add `--!strict`. Rojo turns plain `.luau` files into ModuleScripts.
2. Use a class with `.new(...)` for objects with their own state or resources. Keep stateless helpers as functions. Export any types callers need from the module that defines them.
3. Put each service in `src/server/Services/<ServiceName>/init.luau` alongside its supporting modules. Rojo exposes the folder as a ModuleScript named after the service. Require services and controllers from the relevant entry script or owning service, pass dependencies into `.new(...)`, then call `:Start()`.
4. Give objects that own connections or other resources a `:Destroy()` method. Call it when the owner tears down the object.

[`ConnectionGroup`](src/shared/Modules/ConnectionGroup.luau) is a small class you can use or copy when writing your own modules. In an object that owns event connections, create a group in the constructor, add connections when you subscribe, and destroy the group during cleanup.

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Modules = Shared:WaitForChild("Modules")
local ConnectionGroup = require(Modules:WaitForChild("ConnectionGroup"))

local connections = ConnectionGroup.new()
local ready = Instance.new("BindableEvent")
connections:Add(ready.Event:Connect(function()
	print("Ready")
end))

-- When the owner is done:
connections:Destroy()
ready:Destroy()
```
