Goals:
1. MatchService: handles initializing a new match, setting up map, load players loadouts, customization, monitor ingame troops, state of the game,etc
2. TroopClass: Root class for troop, can then be inherited by for example "RangedTroop" or "MeleeTroop" 
3. TroopService: Handling ingame troops. work with MatchService

tasks to do now:
1. Create game service: initialize test map only
2. Move test map into ReplicatedStorage/Models/Maps. create a default r6 blocky rig "TestDummy" into ReplicatedStorage/Models/Troops
3. Create simple TroopService, TroopClass with the TestDummy. Give it pathfinding, and similar logic, stats like in 
TroopStats.md. Ignore the Stats tied to special mechanics for now, jus tmake it simple first for testing.
    
note: 
imediately initialize a match when game start and make sure i can test the troops by pressing some keys to spawn them
before doing anything, recommend me how should i handle the towers and buildings, and list out packages on wally that is well mantained and used in good projects that you can use in this project. Also wat package should i use for my communication between server and client.
