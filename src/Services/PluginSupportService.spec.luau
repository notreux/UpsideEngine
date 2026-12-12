local PluginSupportService = require(script.Parent.PluginSupportService)
local sceneManager = require(script.Parent.SceneManager)
local scene = require(script.Parent.Parent.Classes.Public.Scene)
local physicalObject = require(script.Parent.Parent.Classes.Public.PhysicalObject)

local replicatedStorage = game:GetService("ReplicatedStorage")
local httpService = game:GetService("HttpService")

return function()
	describe(":LoadPluginContent()", function()
		it("should load the plugin content", function()
			PluginSupportService:LoadPluginContent()
		end)
	end)
	describe(":SavePluginContent()", function()
		it("should save the plugin content", function()
			PluginSupportService:SavePluginContent()
		end)
		it("should store only what a new object does not have, and load the object as it was", function()
			local previous = replicatedStorage:GetAttribute("UpsideEngineDB")
			local newScene = scene.new()
			local tile = physicalObject.new()
			tile:SetScene(newScene)
			tile.Mass = 12
			tile.Instance.Image = "rbxassetid://1"

			local sceneId, tileId = newScene.Id, tile.Id
			local anchored, zIndex = tile.Anchored, tile.Instance.ZIndex
			expect(PluginSupportService:SavePluginContent({ newScene })).to.equal(true)

			local json = replicatedStorage:GetAttribute("UpsideEngineDB")
			local stored = httpService:JSONDecode(json)[sceneId].Objects.Content[tileId]
			expect(stored.Mass).to.equal(12)
			expect(stored.Instance.Image).to.equal("rbxassetid://1")
			expect(stored.Anchored).to.equal(nil)
			expect(stored.Shader).to.equal(nil)
			expect(stored.Instance.ZIndex).to.equal(nil)

			PluginSupportService:LoadPluginContent(json)
			local loaded = sceneManager.Scenes[sceneId].Objects.Content[tileId]
			expect(loaded.Mass).to.equal(12)
			expect(loaded.Instance.Image).to.equal("rbxassetid://1")
			expect(loaded.Anchored).to.equal(anchored)
			expect(loaded.Instance.ZIndex).to.equal(zIndex)

			PluginSupportService:UnloadScene(sceneManager.Scenes[sceneId])
			replicatedStorage:SetAttribute("UpsideEngineDB", previous)
		end)
	end)
end
