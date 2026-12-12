local ReactiveLabel = require(script.Parent.ReactiveLabel)
local TextTag = require(script.Parent.TextTag)

local function shownLetters(label)
	local shown = 0
	for _, descendant in label.Instance:GetDescendants() do
		if descendant:IsA("TextLabel") and descendant.TextTransparency == 0 then
			shown += 1
		end
	end

	return shown
end

return function()
	describe("ReactiveLabel", function()
		it("should initialize with default properties", function()
			local label = ReactiveLabel.new()
			expect(label.Text).to.equal("")
			expect(label.Font).to.equal(Enum.Font.Arial)
			expect(label.FontSize).to.equal(32)
			expect(label.TextTransparency).to.equal(0)
			expect(label.Instance.Size).to.equal(UDim2.new(0, 400, 0, 400))
		end)

		it("should render text with typewriter effect", function()
			local label = ReactiveLabel.new()
			label.Text = "Hello"
			task.defer(function()
				label:Render()
				task.wait(1)
				local children = label.Instance.Frame:GetChildren()
				expect(#children).to.equal(6)
			end)
		end)

		it("should show a word at once when its tag is displayed by word", function()
			local byWord = TextTag.new()
			byWord:SetTagName("wholeword")
			byWord.DisplayMode = "word"

			local byLetter = TextTag.new()
			byLetter:SetTagName("eachletter")

			-- Letter by letter each word would take more than a second
			local word = ReactiveLabel.new()
			word.CharactersPerSecond = 4
			word.Text = "<wholeword>Hello</wholeword>"

			local letters = ReactiveLabel.new()
			letters.CharactersPerSecond = 4
			letters.Text = "<eachletter>Hello</eachletter>"

			-- Render shows what comes first and waits before going on
			task.spawn(word.Render, word)
			task.spawn(letters.Render, letters)

			local shownByWord, shownByLetter = shownLetters(word), shownLetters(letters)
			byWord:Destroy()
			byLetter:Destroy()

			expect(shownByWord).to.equal(5)
			expect(shownByLetter).to.equal(1)
		end)
	end)
end
