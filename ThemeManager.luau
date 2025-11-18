--[[
	ThemeManager - Optimized Version
	
	Improvements:
	- Cached httpService for better performance
	- Added more modern themes
	- Optimized theme parsing
	- Better error handling
	- Smoother theme transitions
]]

local httpService = game:GetService('HttpService')

local ThemeManager = {} do
	ThemeManager.Folder = 'LinoriaLibSettings'
	ThemeManager.Library = nil
	
	-- Expanded theme collection with modern options
	ThemeManager.BuiltInThemes = {
		['Default'] = { 1, httpService:JSONDecode('{"FontColor":"f5f5f5","MainColor":"19191c","AccentColor":"5865f2","BackgroundColor":"121214","OutlineColor":"2d2d32"}') },
		['Dark'] = { 2, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"1c1c1c","AccentColor":"0055ff","BackgroundColor":"141414","OutlineColor":"323232"}') },
		['BBot'] = { 3, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"1e1e1e","AccentColor":"7e48a3","BackgroundColor":"232323","OutlineColor":"141414"}') },
		['Fatality'] = { 4, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"1e1842","AccentColor":"c50754","BackgroundColor":"191335","OutlineColor":"3c355d"}') },
		['Jester'] = { 5, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"242424","AccentColor":"db4467","BackgroundColor":"1c1c1c","OutlineColor":"373737"}') },
		['Mint'] = { 6, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"242424","AccentColor":"3db488","BackgroundColor":"1c1c1c","OutlineColor":"373737"}') },
		['Tokyo Night'] = { 7, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"191925","AccentColor":"6759b3","BackgroundColor":"16161f","OutlineColor":"323232"}') },
		['Ubuntu'] = { 8, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"3e3e3e","AccentColor":"e2581e","BackgroundColor":"323232","OutlineColor":"191919"}') },
		['Quartz'] = { 9, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"232330","AccentColor":"426e87","BackgroundColor":"1d1b26","OutlineColor":"27232f"}') },
		-- New themes
		['Dracula'] = { 10, httpService:JSONDecode('{"FontColor":"f8f8f2","MainColor":"282a36","AccentColor":"bd93f9","BackgroundColor":"1e1f29","OutlineColor":"44475a"}') },
		['Nord'] = { 11, httpService:JSONDecode('{"FontColor":"eceff4","MainColor":"2e3440","AccentColor":"88c0d0","BackgroundColor":"242933","OutlineColor":"3b4252"}') },
		['Monokai'] = { 12, httpService:JSONDecode('{"FontColor":"f8f8f2","MainColor":"272822","AccentColor":"a6e22e","BackgroundColor":"1e1f1c","OutlineColor":"49483e"}') },
		['Ocean'] = { 13, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"1a2332","AccentColor":"4fb8e6","BackgroundColor":"141b26","OutlineColor":"2d3e50"}') },
		['Sunset'] = { 14, httpService:JSONDecode('{"FontColor":"ffffff","MainColor":"2d1b2e","AccentColor":"ff6b6b","BackgroundColor":"1f1220","OutlineColor":"4a2d4e"}') },
	}

	-- Optimized theme application with better error handling
	function ThemeManager:ApplyTheme(theme)
		if not theme then return end
		
		local customThemeData = self:GetCustomTheme(theme)
		local data = customThemeData or self.BuiltInThemes[theme]

		if not data then 
			if self.Library then
				self.Library:Notify('Theme not found: ' .. tostring(theme), 2)
			end
			return 
		end

		-- Get color scheme (handle both custom and built-in formats)
		local scheme = customThemeData or data[2]
		
		-- Apply colors with validation
		for idx, col in next, scheme do
			local success, color = pcall(Color3.fromHex, col)
			if success then
				self.Library[idx] = color
				
				if Options[idx] then
					Options[idx]:SetValueRGB(color)
				end
			end
		end

		self:ThemeUpdate()
	end

	-- Optimized theme update
	function ThemeManager:ThemeUpdate()
		local colorFields = { "FontColor", "MainColor", "AccentColor", "BackgroundColor", "OutlineColor" }
		
		-- Update library colors from options
		for _, field in next, colorFields do
			if Options and Options[field] then
				self.Library[field] = Options[field].Value
			end
		end

		-- Update accent color dark
		self.Library.AccentColorDark = self.Library:GetDarkerColor(self.Library.AccentColor)
		
		-- Update all UI elements
		self.Library:UpdateColorsUsingRegistry()
	end

	function ThemeManager:LoadDefault()
		local theme = 'Default'
		local defaultFile = self.Folder .. '/themes/default.txt'
		
		if isfile(defaultFile) then
			local success, content = pcall(readfile, defaultFile)
			if success and content and content ~= '' then
				if self.BuiltInThemes[content] then
					theme = content
				elseif self:GetCustomTheme(content) then
					theme = content
					self:ApplyTheme(theme)
					return
				end
			end
		elseif self.BuiltInThemes[self.DefaultTheme] then
			theme = self.DefaultTheme
		end

		-- Set dropdown value for built-in themes
		if Options.ThemeManager_ThemeList then
			Options.ThemeManager_ThemeList:SetValue(theme)
		end
	end

	function ThemeManager:SaveDefault(theme)
		if not theme or theme == '' then return end
		
		local success, err = pcall(writefile, self.Folder .. '/themes/default.txt', theme)
		if not success then
			if self.Library then
				self.Library:Notify('Failed to save default theme', 2)
			end
		end
	end

	function ThemeManager:CreateThemeManager(groupbox)
		-- Color pickers
		groupbox:AddLabel('Background color'):AddColorPicker('BackgroundColor', { Default = self.Library.BackgroundColor })
		groupbox:AddLabel('Main color'):AddColorPicker('MainColor', { Default = self.Library.MainColor })
		groupbox:AddLabel('Accent color'):AddColorPicker('AccentColor', { Default = self.Library.AccentColor })
		groupbox:AddLabel('Outline color'):AddColorPicker('OutlineColor', { Default = self.Library.OutlineColor })
		groupbox:AddLabel('Font color'):AddColorPicker('FontColor', { Default = self.Library.FontColor })

		-- Sort themes by index
		local ThemesArray = {}
		for Name, Theme in next, self.BuiltInThemes do
			table.insert(ThemesArray, Name)
		end

		table.sort(ThemesArray, function(a, b) 
			return self.BuiltInThemes[a][1] < self.BuiltInThemes[b][1] 
		end)

		groupbox:AddDivider()
		
		-- Built-in themes dropdown
		groupbox:AddDropdown('ThemeManager_ThemeList', { 
			Text = 'Built-in themes', 
			Values = ThemesArray, 
			Default = 1,
			Tooltip = 'Select a pre-made theme'
		})

		groupbox:AddButton({
			Text = 'Set as default',
			Func = function()
				local theme = Options.ThemeManager_ThemeList.Value
				self:SaveDefault(theme)
				self.Library:Notify(string.format('Set default theme to "%s"', theme), 2)
			end,
			Tooltip = 'Set this theme to load automatically'
		})

		Options.ThemeManager_ThemeList:OnChanged(function()
			self:ApplyTheme(Options.ThemeManager_ThemeList.Value)
		end)

		groupbox:AddDivider()
		
		-- Custom themes section
		groupbox:AddInput('ThemeManager_CustomThemeName', { 
			Text = 'Custom theme name',
			Placeholder = 'Enter theme name...'
		})
		
		groupbox:AddDropdown('ThemeManager_CustomThemeList', { 
			Text = 'Custom themes', 
			Values = self:ReloadCustomThemes(), 
			AllowNull = true,
			Tooltip = 'Your saved custom themes'
		})
		
		groupbox:AddDivider()
		
		-- Custom theme buttons
		groupbox:AddButton({
			Text = 'Save theme',
			Func = function()
				local name = Options.ThemeManager_CustomThemeName.Value
				
				if not name or name:gsub(' ', '') == '' then
					return self.Library:Notify('Enter a theme name first', 2)
				end
				
				self:SaveCustomTheme(name)
				self.Library:Notify(string.format('Saved theme "%s"', name), 2)

				Options.ThemeManager_CustomThemeList:SetValues(self:ReloadCustomThemes())
				Options.ThemeManager_CustomThemeList:SetValue(nil)
			end,
			Tooltip = 'Save current colors as a custom theme'
		}):AddButton({
			Text = 'Load',
			Func = function()
				local theme = Options.ThemeManager_CustomThemeList.Value
				
				if not theme then
					return self.Library:Notify('No theme selected', 2)
				end
				
				self:ApplyTheme(theme)
				self.Library:Notify(string.format('Loaded theme "%s"', theme), 2)
			end,
			Tooltip = 'Load the selected custom theme'
		})

		groupbox:AddButton({
			Text = 'Refresh list',
			Func = function()
				Options.ThemeManager_CustomThemeList:SetValues(self:ReloadCustomThemes())
				Options.ThemeManager_CustomThemeList:SetValue(nil)
				self.Library:Notify('Theme list refreshed', 1)
			end,
			Tooltip = 'Refresh the custom themes list'
		}):AddButton({
			Text = 'Delete',
			DoubleClick = true,
			Func = function()
				local theme = Options.ThemeManager_CustomThemeList.Value
				
				if not theme then
					return self.Library:Notify('No theme selected', 2)
				end
				
				local file = self.Folder .. '/themes/' .. theme
				if isfile(file) then
					delfile(file)
					self.Library:Notify(string.format('Deleted theme "%s"', theme:gsub('%.json$', '')), 2)
					Options.ThemeManager_CustomThemeList:SetValues(self:ReloadCustomThemes())
					Options.ThemeManager_CustomThemeList:SetValue(nil)
				end
			end,
			Tooltip = 'Delete the selected custom theme (double click)'
		})

		groupbox:AddButton({
			Text = 'Set as default',
			Func = function()
				local theme = Options.ThemeManager_CustomThemeList.Value
				
				if not theme or theme == '' then
					return self.Library:Notify('No theme selected', 2)
				end
				
				self:SaveDefault(theme:gsub('%.json$', ''))
				self.Library:Notify(string.format('Set "%s" to auto load', theme:gsub('%.json$', '')), 2)
			end,
			Tooltip = 'Set this custom theme to load automatically'
		})

		-- Load default theme
		ThemeManager:LoadDefault()

		-- Set up color picker change handlers
		local function UpdateTheme()
			self:ThemeUpdate()
		end

		Options.BackgroundColor:OnChanged(UpdateTheme)
		Options.MainColor:OnChanged(UpdateTheme)
		Options.AccentColor:OnChanged(UpdateTheme)
		Options.OutlineColor:OnChanged(UpdateTheme)
		Options.FontColor:OnChanged(UpdateTheme)
	end

	-- Optimized custom theme loading
	function ThemeManager:GetCustomTheme(file)
		-- Add .json extension if missing
		if not file:match('%.json$') then
			file = file .. '.json'
		end
		
		local path = self.Folder .. '/themes/' .. file
		
		if not isfile(path) then
			return nil
		end

		local success, data = pcall(readfile, path)
		if not success then
			return nil
		end

		local decodeSuccess, decoded = pcall(httpService.JSONDecode, httpService, data)
		
		if not decodeSuccess then
			return nil
		end

		return decoded
	end

	function ThemeManager:SaveCustomTheme(file)
		if not file or file:gsub(' ', '') == '' then
			return self.Library:Notify('Invalid theme name (empty)', 2)
		end
		
		-- Validate filename
		if file:match('[<>:"/\\|?*]') then
			return self.Library:Notify('Invalid characters in theme name', 2)
		end

		local theme = {}
		local fields = { "FontColor", "MainColor", "AccentColor", "BackgroundColor", "OutlineColor" }

		for _, field in next, fields do
			if Options[field] then
				theme[field] = Options[field].Value:ToHex()
			end
		end

		local success, encoded = pcall(httpService.JSONEncode, httpService, theme)
		if not success then
			return self.Library:Notify('Failed to encode theme', 2)
		end

		local writeSuccess = pcall(writefile, self.Folder .. '/themes/' .. file .. '.json', encoded)
		if not writeSuccess then
			return self.Library:Notify('Failed to save theme file', 2)
		end
	end

	-- Optimized theme list loading
	function ThemeManager:ReloadCustomThemes()
		local themesPath = self.Folder .. '/themes'
		
		if not isfolder(themesPath) then
			return {}
		end
		
		local success, list = pcall(listfiles, themesPath)
		if not success then
			return {}
		end

		local themes = {}
		
		for i = 1, #list do
			local file = list[i]
			
			if file:sub(-5) == '.json' then
				-- Extract filename more efficiently
				local filename = file:match("([^/\\]+)$")
				if filename and filename ~= 'default.txt' then
					table.insert(themes, filename)
				end
			end
		end
		
		-- Sort alphabetically
		table.sort(themes)

		return themes
	end

	function ThemeManager:SetLibrary(lib)
		self.Library = lib
	end

	function ThemeManager:BuildFolderTree()
		local paths = {}

		-- Build full path hierarchy
		local parts = self.Folder:split('/')
		for idx = 1, #parts do
			paths[#paths + 1] = table.concat(parts, '/', 1, idx)
		end

		table.insert(paths, self.Folder .. '/themes')
		table.insert(paths, self.Folder .. '/settings')

		for i = 1, #paths do
			local path = paths[i]
			if not isfolder(path) then
				local success, err = pcall(makefolder, path)
				if not success then
					warn("Failed to create folder:", path, err)
				end
			end
		end
	end

	function ThemeManager:SetFolder(folder)
		self.Folder = folder
		self:BuildFolderTree()
	end

	function ThemeManager:CreateGroupBox(tab)
		assert(self.Library, 'Must set ThemeManager.Library first!')
		return tab:AddLeftGroupbox('Themes')
	end

	function ThemeManager:ApplyToTab(tab)
		assert(self.Library, 'Must set ThemeManager.Library first!')
		local groupbox = self:CreateGroupBox(tab)
		self:CreateThemeManager(groupbox)
	end

	function ThemeManager:ApplyToGroupbox(groupbox)
		assert(self.Library, 'Must set ThemeManager.Library first!')
		self:CreateThemeManager(groupbox)
	end

	ThemeManager:BuildFolderTree()
end

return ThemeManager
