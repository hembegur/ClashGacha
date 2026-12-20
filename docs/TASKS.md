Goals:
1. MatchService: handles initializing a new match, setting up map, load players loadouts, customization, monitor ingame troops, state of the game,etc
2. TroopClass: Root class for troop, can then be inherited by for example "RangedTroop" or "MeleeTroop" 
3. TroopService: Handling ingame troops. work with MatchService

Finished tasks:
+ Create game service: initialize test map only
+ Move test map into ReplicatedStorage/Models/Maps. create a default r6 blocky rig "TestDummy" into ReplicatedStorage/Models/Troops
+ Create simple TroopService, TroopClass with the TestDummy. Give it pathfinding, and similar logic, stats like in 
TroopStats.md. Ignore the Stats tied to special mechanics for now, jus tmake it simple first for testing.
+ Give Troop pathfinding diagonal movement. Make every service inside a folder named after it (still at the same position) so we can put stuff related to that service there. Separate pathfinding logic into another file.
+ Stores Troop in the server as data only and render the rig client sided only, make our own simple networking module based on roblox remote event and unreliable remote event to test the position updating performance first before trying to use any networking library like bytenet max.
    
Tasks to do now: 
+ Implement troop colision, make it similar to clashroyale colision, take into account weight stat

