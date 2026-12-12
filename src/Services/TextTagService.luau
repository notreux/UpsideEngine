local BaseClass = require(script.Parent.Parent.Classes.Internal.BaseClass)
local TextTagService = {}
TextTagService.__index = TextTagService

function TextTagService.new()
	local self = BaseClass.new()
	self:SetClassName(script.Name)
	self.TextTags = {}

	return setmetatable(self, TextTagService)
end

--[[={
	@desc Registers a text tag, so the reactive labels can use it by its tag name
	@link void.link
}=]]
function TextTagService:AddTextTag(textTag: TextTag)
	self.TextTags[textTag.TagName] = textTag
end

--[[={
	@desc Removes a text tag from the registered ones
	@link void.link
}=]]
function TextTagService:RemoveTextTag(textTag: TextTag)
	self.TextTags[textTag.TagName] = nil
end

--[[={
	@desc This service stores the text tags which the reactive labels use to style and animate their text
	@about
		@TextTags {Dictionary<string, TextTag>} This dictionary stores the registered text tags by their tag name
}=]]

return setmetatable(TextTagService, BaseClass).new()
