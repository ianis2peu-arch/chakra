-- Server entry. Requires every service, builds the map if the place has none, then starts them in order.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

Players.CharacterAutoLoads = false
PhysicsService:RegisterCollisionGroup("Actors")
PhysicsService:CollisionGroupSetCollidable("Actors", "Actors", false) -- fighters pass through each other instead of pushing

local world = workspace:FindFirstChild("World") or require(script.WorldBuilder).build()

local CombatService = require(script.CombatService)
local DataService = require(script.DataService)
local EnemyService = require(script.EnemyService)
local MissionService = require(script.MissionService)
local PlayerService = require(script.PlayerService)

CombatService.setMap({ world, workspace.Terrain })
CombatService.SparringRing = world.Markers.SparringRing
DataService.start()
CombatService.start()
EnemyService.start(world)
MissionService.start(world)
PlayerService.start(world)
if game:GetService("RunService"):IsStudio() then require(script.DevTools)(world) end
