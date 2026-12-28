-- Server entry. Builds the meshes and the map, then requires every service and starts them in order.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

Players.CharacterAutoLoads = false
PhysicsService:RegisterCollisionGroup("Actors")
PhysicsService:CollisionGroupSetCollidable("Actors", "Actors", false) -- fighters pass through each other instead of pushing

-- The client shows a loading screen while Loading is below 1.
workspace:SetAttribute("Loading", 0)
local kits = require(script.KitLoader).load(function(share) workspace:SetAttribute("Loading", share * 0.6) end)
local world = require(script.WorldBuilder).build(kits, function(share) workspace:SetAttribute("Loading", 0.6 + share * 0.39) end)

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
workspace:SetAttribute("Loading", 1)
if game:GetService("RunService"):IsStudio() then require(script.DevTools)(world) end
