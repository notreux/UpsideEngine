--!nonstrict
local httpService = game:GetService("HttpService")
local encoder = {}

local MAX_DEPTH = 128
local EXTENDED = "@"

-- Datatypes that have been stored since the first versions, as { datatype = "<type>", ... }
local encoders = {
	UDim2 = function(data)
		return {
			X = {
				Scale = data.X.Scale,
				Offset = data.X.Offset,
			},
			Y = {
				Scale = data.Y.Scale,
				Offset = data.Y.Offset,
			},
		}
	end,
	Vector2 = function(data)
		return {
			X = data.X,
			Y = data.Y,
		}
	end,
	Vector3 = function(data)
		return {
			X = data.X,
			Y = data.Y,
			Z = data.Y,
		}
	end,
	EnumItem = function(data)
		return {
			EnumType = tostring(data.EnumType),
			Name = data.Name,
		}
	end,
}

local decoders = {
	UDim2 = function(data)
		return UDim2.new(data.X.Scale, data.X.Offset, data.Y.Scale, data.Y.Offset)
	end,
	Vector2 = function(data)
		return Vector2.new(data.X, data.Y)
	end,
	Vector3 = function(data)
		return Vector3.new(data.X, data.Y)
	end,
	EnumItem = function(data: { EnumType: string, Name: string }): EnumItem
		local enum = Enum
		return enum[data.EnumType][data.Name]
	end,
}

-- Datatypes that were added later. The versions of the engine that came before them throw when they
-- find a "datatype" they don't know, and a scene saved by a newer plugin must still load in a game that
-- has an older engine, so these are stored as { ClassName = "@<type>", ... } instead: an old loader
-- takes that for an object of a class that does not exist, skips it and keeps the default value
local extendedEncoders = {
	Color3 = function(data)
		return {
			R = data.R,
			G = data.G,
			B = data.B,
		}
	end,
	UDim = function(data)
		return {
			Scale = data.Scale,
			Offset = data.Offset,
		}
	end,
	Rect = function(data)
		return {
			MinX = data.Min.X,
			MinY = data.Min.Y,
			MaxX = data.Max.X,
			MaxY = data.Max.Y,
		}
	end,
	NumberRange = function(data)
		return {
			Min = data.Min,
			Max = data.Max,
		}
	end,
	TweenInfo = function(data)
		return {
			Time = data.Time,
			EasingStyle = data.EasingStyle.Name,
			EasingDirection = data.EasingDirection.Name,
			RepeatCount = data.RepeatCount,
			Reverses = data.Reverses,
			DelayTime = data.DelayTime,
		}
	end,
}

local extendedDecoders = {
	Color3 = function(data)
		return Color3.new(data.R, data.G, data.B)
	end,
	UDim = function(data)
		return UDim.new(data.Scale, data.Offset)
	end,
	Rect = function(data)
		return Rect.new(data.MinX, data.MinY, data.MaxX, data.MaxY)
	end,
	NumberRange = function(data)
		return NumberRange.new(data.Min, data.Max)
	end,
	TweenInfo = function(data)
		return TweenInfo.new(
			data.Time,
			Enum.EasingStyle[data.EasingStyle],
			Enum.EasingDirection[data.EasingDirection],
			data.RepeatCount,
			data.Reverses,
			data.DelayTime
		)
	end,
	number = function(data)
		return if data.Value == "-inf" then -math.huge else math.huge
	end,
}

local function encode(data, depth)
	depth = depth or 0
	assert(depth <= MAX_DEPTH, "The data is nested too deep to be encoded, is a table inside of itself?")

	for index, value in next, data do
		local datatype = typeof(value)

		if datatype == "table" then
			encode(value, depth + 1)
		elseif datatype == "number" then
			-- JSON has no way to write these, and a document with one of them in it cannot be read back
			if value ~= value then
				data[index] = nil
			elseif value == math.huge or value == -math.huge then
				data[index] = {
					ClassName = EXTENDED .. datatype,
					Value = if value > 0 then "inf" else "-inf",
				}
			end
		elseif datatype ~= "string" and datatype ~= "boolean" then
			local recovered

			if encoders[datatype] then
				recovered = encode(encoders[datatype](value), depth + 1)
				recovered.datatype = datatype
			elseif extendedEncoders[datatype] then
				recovered = encode(extendedEncoders[datatype](value), depth + 1)
				recovered.ClassName = EXTENDED .. datatype
			end

			-- What cannot be stored is left out, it would be written as null anyway
			data[index] = recovered
		end
	end

	return data
end

local function decode(data)
	for index, value in next, data do
		if typeof(value) ~= "table" then
			continue
		end

		local className = value.ClassName
		local decoder = nil

		if value.datatype ~= nil then
			-- A datatype that is unknown or that cannot be built is dropped, so its default value is kept
			decoder = decoders[value.datatype] or false
		elseif typeof(className) == "string" and string.sub(className, 1, 1) == EXTENDED then
			decoder = extendedDecoders[string.sub(className, 2)]
		end

		if decoder == nil then
			decode(value)
			continue
		end

		local sucess, result
		if decoder then
			sucess, result = pcall(decoder, value)
		end

		data[index] = if sucess then result else nil
	end

	return data
end

function encoder.Encode(data)
	return httpService:JSONEncode(encode(data))
end

function encoder.Decode(data)
	local result = httpService:JSONDecode(data)
	if typeof(result) ~= "table" then
		return result
	end

	return decode(result)
end

return encoder
