-- StarterGui > MenuGui > ToggleButton > LocalScript

local button = script.Parent
local menu = button.Parent:WaitForChild("MenuFrame")
local overlay = button.Parent:WaitForChild("Overlay")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- RemoteEvents
local buySeedEvent = ReplicatedStorage:WaitForChild("BuySeedEvent")
local buyGearEvent = ReplicatedStorage:WaitForChild("BuyGearEvent")

-- Trạng thái
local isOpen = false
local autoBuyEnabled = {}
local autoBuyDelay = 3

-- Tween config
local tweenOpenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out) 
local tweenCloseInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local openPos = UDim2.new(1,0,0,0)
local closePos = UDim2.new(1.3,0,0,0)

local openOverlay = { BackgroundTransparency = 0.4 }
local closeOverlay = { BackgroundTransparency = 1 }

local menuTitle = menu:WaitForChild("MenuTitle")

------------------------------------------------
-- DANH SÁCH SHOP
------------------------------------------------
local seeds = {"Carrot", "Tomato", "Pumpkin", "Corn", "Sunflower"}
local gears = {"Watering Can", "Shovel", "Hoe", "Fertilizer", "Scythe"}

------------------------------------------------
-- HÌNH ẢNH MENU (banner/logo)
------------------------------------------------
local menuImage = Instance.new("ImageLabel")
menuImage.Size = UDim2.new(0.25, 0, 0.25, 0)
menuImage.Position = UDim2.new(0.35, 0, 0.02, 0)
menuImage.BackgroundTransparency = 1
menuImage.Image = "rbxassetid://6031075939" -- thay bằng banner/logo
menuImage.Parent = menu
menuImage.Visible = false

------------------------------------------------
-- HÀM HOVER
------------------------------------------------
local function setHover(btn)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(120,120,120)}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(70,70,70)}):Play()
	end)
end

------------------------------------------------
-- NÚT TAB SEED SHOP + GEAR SHOP
------------------------------------------------
local seedTab = Instance.new("TextButton")
seedTab.Size = UDim2.new(0.8,0,0,40)
seedTab.Position = UDim2.new(0.1,0,0.25,0)
seedTab.BackgroundColor3 = Color3.fromRGB(80,80,80)
seedTab.TextColor3 = Color3.new(1,1,1)
seedTab.Font = Enum.Font.SourceSansBold
seedTab.TextScaled = true
seedTab.Text = "   Seed Shop"
seedTab.Visible = false
seedTab.Parent = menu
setHover(seedTab)

local seedIcon = Instance.new("ImageLabel")
seedIcon.Size = UDim2.new(0,28,0,28)
seedIcon.Position = UDim2.new(0,8,0.5,-14)
seedIcon.BackgroundTransparency = 1
seedIcon.Image = "rbxassetid://6023426945"
seedIcon.Parent = seedTab

local gearTab = Instance.new("TextButton")
gearTab.Size = UDim2.new(0.8,0,0,40)
gearTab.Position = UDim2.new(0.1,0,0.35,0)
gearTab.BackgroundColor3 = Color3.fromRGB(80,80,80)
gearTab.TextColor3 = Color3.new(1,1,1)
gearTab.Font = Enum.Font.SourceSansBold
gearTab.TextScaled = true
gearTab.Text = "   Gear Shop"
gearTab.Visible = false
gearTab.Parent = menu
setHover(gearTab)

local gearIcon = Instance.new("ImageLabel")
gearIcon.Size = UDim2.new(0,28,0,28)
gearIcon.Position = UDim2.new(0,8,0.5,-14)
gearIcon.BackgroundTransparency = 1
gearIcon.Image = "rbxassetid://6031280882"
gearIcon.Parent = gearTab

------------------------------------------------
-- NÚT AUTOBUY TẤT CẢ
------------------------------------------------
local toggleAllBtn = Instance.new("TextButton")
toggleAllBtn.Size = UDim2.new(0.8,0,0,40)
toggleAllBtn.Position = UDim2.new(0.1,0,0.45,0)
toggleAllBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
toggleAllBtn.TextColor3 = Color3.new(1,1,1)
toggleAllBtn.Font = Enum.Font.SourceSansBold
toggleAllBtn.TextScaled = true
toggleAllBtn.Text = "🔁 AutoBuy Tất Cả"
toggleAllBtn.Visible = false
toggleAllBtn.Parent = menu
setHover(toggleAllBtn)

------------------------------------------------
-- DELAY BOX
------------------------------------------------
local delayBox = Instance.new("TextBox")
delayBox.Size = UDim2.new(0.6,0,0,35)
delayBox.Position = UDim2.new(0.2,0,0.55,0)
delayBox.BackgroundColor3 = Color3.fromRGB(100,100,100)
delayBox.TextColor3 = Color3.new(1,1,1)
delayBox.Font = Enum.Font.SourceSans
delayBox.TextScaled = true
delayBox.PlaceholderText = "Delay giây (mặc định: 3)"
delayBox.Visible = false
delayBox.Parent = menu

delayBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		local val = tonumber(delayBox.Text)
		if val and val > 0 then
			autoBuyDelay = val
			print("⏳ Delay AutoBuy đổi thành "..autoBuyDelay.." giây")
		else
			print("⚠️ Nhập số hợp lệ!")
		end
	end
end)

------------------------------------------------
-- NÚT CON AUTOBUY
------------------------------------------------
local function createAutoBuyButtons(list, parentBtn, event)
	local buttons = {}
	local open = false

	parentBtn.MouseButton1Click:Connect(function()
		open = not open
		if open then
			for i, item in ipairs(list) do
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.new(0.7,0,0,30)
				btn.Position = parentBtn.Position + UDim2.new(0.05,0,0.1*i,0)
				btn.BackgroundColor3 = Color3.fromRGB(70,70,70)
				btn.TextColor3 = Color3.new(1,1,1)
				btn.Font = Enum.Font.SourceSans
				btn.TextScaled = true
				btn.Text = "AutoBuy " .. item
				btn.Parent = menu
				btn.Visible = true
				setHover(btn)

				btn.MouseButton1Click:Connect(function()
					autoBuyEnabled[item] = not autoBuyEnabled[item]
					if autoBuyEnabled[item] then
						print("✅ AutoBuy "..item.." BẬT")
						task.spawn(function()
							while autoBuyEnabled[item] do
								event:FireServer(item)
								task.wait(autoBuyDelay)
							end
						end)
					else
						print("❌ AutoBuy "..item.." TẮT")
					end
				end)

				table.insert(buttons, btn)
			end
		else
			for _, btn in ipairs(buttons) do
				btn:Destroy()
			end
			buttons = {}
		end
	end)
end

createAutoBuyButtons(seeds, seedTab, buySeedEvent)
createAutoBuyButtons(gears, gearTab, buyGearEvent)

------------------------------------------------
-- TOGGLE ALL AUTOBUY
------------------------------------------------
toggleAllBtn.MouseButton1Click:Connect(function()
	if next(autoBuyEnabled) ~= nil then
		autoBuyEnabled = {}
		print("❌ Đã tắt toàn bộ AutoBuy")
	else
		for _, seed in ipairs(seeds) do
			autoBuyEnabled[seed] = true
			task.spawn(function()
				while autoBuyEnabled[seed] do
					buySeedEvent:FireServer(seed)
					task.wait(autoBuyDelay)
				end
			end)
		end
		for _, gear in ipairs(gears) do
			autoBuyEnabled[gear] = true
			task.spawn(function()
				while autoBuyEnabled[gear] do
					buyGearEvent:FireServer(gear)
					task.wait(autoBuyDelay)
				end
			end)
		end
		print("✅ Đã bật AutoBuy tất cả Seed & Gear")
	end
end)

------------------------------------------------
-- ANIMATION
------------------------------------------------
local function animateTitle()
	menuTitle.Visible = true
	menuTitle.TextTransparency = 1
	menuTitle.Position = UDim2.new(0,0,-0.1,0)
	TweenService:Create(menuTitle, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0,
		Position = UDim2.new(0,0,0,0)
	}):Play()
end

local function animateButtons()
	seedTab.Visible = true
	gearTab.Visible = true
	toggleAllBtn.Visible = true
	delayBox.Visible = true
	menuImage.Visible = true
end

local function hideContent()
	menuTitle.Visible = false
	seedTab.Visible = false
	gearTab.Visible = false
	toggleAllBtn.Visible = false
	delayBox.Visible = false
	menuImage.Visible = false
end

local function openMenu()
	if isOpen then return end
	isOpen = true
	menu.Visible = true
	overlay.Visible = true
	TweenService:Create(menu, tweenOpenInfo, {Position = openPos}):Play()
	TweenService:Create(overlay, tweenCloseInfo, openOverlay):Play()
	button.Text = "Đóng Menu"
	animateTitle()
	animateButtons()
end

local function closeMenu()
	if not isOpen then return end
	isOpen = false
	local tweenMenu = TweenService:Create(menu, tweenCloseInfo, {Position = closePos})
	local tweenOverlay = TweenService:Create(overlay, tweenCloseInfo, closeOverlay)
	tweenMenu:Play()
	tweenOverlay:Play()
	tweenMenu.Completed:Wait()
	menu.Visible = false
	overlay.Visible = false
	button.Text = "Mở Menu"
	hideContent()
end

button.MouseButton1Click:Connect(function()
	if isOpen then closeMenu() else openMenu() end
end)

UIS.InputBegan:Connect(function(input,gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.M then
		if isOpen then closeMenu() else openMenu() end
	end
end)

overlay.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and isOpen then
		closeMenu()
	end
end)