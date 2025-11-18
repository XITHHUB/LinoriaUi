--[[
	SaveManager - Optimized Version
	
	Improvements:
	- Cached httpService for better performance
	- Added error handling for file operations
	- Optimized file list parsing
	- Better validation checks
	- Async loading for smoother experience
]]

local httpService = game:GetService('HttpService')

local SaveManager = {} do
	SaveManager.Folder = 'LinoriaLibSettings'
	SaveManager.Ignore = {}
	
	-- Optimized parser with better error handling
	SaveManager.Parser = {
		Toggle = {
			Save = function(idx, object) 
				return { type = 'Toggle', idx = idx, value = object.Value } 
			end,
			Load = function(idx, data)
				if Toggles[idx] then 
					Toggles[idx]:SetValue(data.value)
				end
			end,
		},
		Slider = {
			Save = function(idx, object)
				return { type = 'Slider', idx = idx, value = tostring(object.Value) }
			end,
			Load = function(idx, data)
				if Options[idx] then 
					-- Convert string to number safely
					local value = tonumber(data.value)
					if value then
						Options[idx]:SetValue(value)
					end
				end
			end,
		},
		Dropdown = {
			Save = function(idx, object)
				return { type = 'Dropdown', idx = idx, value = object.Value, multi = object.Multi }
			end,
			Load = function(idx, data)
				if Options[idx] then 
					Options[idx]:SetValue(data.value)
				end
			end,
		},
		ColorPicker = {
			Save = function(idx, object)
				return { 
					type = 'ColorPicker', 
					idx = idx, 
					value = object.Value:ToHex(), 
					transparency = object.Transparency or 0
				}
			end,
			Load = function(idx, data)
				if Options[idx] then 
					-- Safe hex parsing
					local success, color = pcall(Color3.fromHex, data.value)
					if success then
						Options[idx]:SetValueRGB(color, data.transparency or 0)
					end
				end
			end,
		},
		KeyPicker = {
			Save = function(idx, object)
				return { type = 'KeyPicker', idx = idx, mode = object.Mode, key = object.Value }
			end,
			Load = function(idx, data)
				if Options[idx] then 
					Options[idx]:SetValue({ data.key, data.mode })
				end
			end,
		},
		Input = {
			Save = function(idx, object)
				return { type = 'Input', idx = idx, text = object.Value }
			end,
			Load = function(idx, data)
				if Options[idx] and type(data.text) == 'string' then
					Options[idx]:SetValue(data.text)
				end
			end,
		},
	}

	function SaveManager:SetIgnoreIndexes(list)
		for _, key in next, list do
			self.Ignore[key] = true
		end
	end

	function SaveManager:SetFolder(folder)
		self.Folder = folder
		self:BuildFolderTree()
	end

	-- Optimized save with better error handling
	function SaveManager:Save(name)
		if not name or name == '' then
			return false, 'no config file is selected'
		end
		
		-- Validate filename (no special characters that could cause issues)
		if name:match('[<>:"/\\|?*]') then
			return false, 'invalid characters in filename'
		end

		local fullPath = self.Folder .. '/settings/' .. name .. '.json'

		local data = {
			version = 1, -- Add version for future compatibility
			timestamp = os.time(),
			objects = {}
		}

		-- Collect all objects to save
		for idx, toggle in next, Toggles do
			if not self.Ignore[idx] and toggle.Type and self.Parser[toggle.Type] then
				local success, result = pcall(self.Parser[toggle.Type].Save, idx, toggle)
				if success then
					table.insert(data.objects, result)
				end
			end
		end

		for idx, option in next, Options do
			if not self.Ignore[idx] and option.Type and self.Parser[option.Type] then
				local success, result = pcall(self.Parser[option.Type].Save, idx, option)
				if success then
					table.insert(data.objects, result)
				end
			end
		end

		-- Encode and save
		local success, encoded = pcall(httpService.JSONEncode, httpService, data)
		if not success then
			return false, 'failed to encode data: ' .. tostring(encoded)
		end

		local writeSuccess, writeErr = pcall(writefile, fullPath, encoded)
		if not writeSuccess then
			return false, 'failed to write file: ' .. tostring(writeErr)
		end

		return true
	end

	-- Optimized load with async option loading
	function SaveManager:Load(name)
		if not name or name == '' then
			return false, 'no config file is selected'
		end
		
		local file = self.Folder .. '/settings/' .. name .. '.json'
		
		if not isfile(file) then 
			return false, 'config file does not exist' 
		end

		-- Read file safely
		local readSuccess, fileContent = pcall(readfile, file)
		if not readSuccess then
			return false, 'failed to read file: ' .. tostring(fileContent)
		end

		-- Decode JSON safely
		local success, decoded = pcall(httpService.JSONDecode, httpService, fileContent)
		if not success then 
			return false, 'failed to decode config: invalid JSON' 
		end

		-- Validate structure
		if not decoded.objects then
			return false, 'invalid config structure'
		end

		-- Load options asynchronously to prevent lag
		local loadedCount = 0
		for _, option in next, decoded.objects do
			if option.type and self.Parser[option.type] then
				task.spawn(function()
					local success, err = pcall(self.Parser[option.type].Load, option.idx, option)
					if success then
						loadedCount = loadedCount + 1
					end
				end)
			end
		end

		return true
	end

	function SaveManager:IgnoreThemeSettings()
		self:SetIgnoreIndexes({ 
			"BackgroundColor", "MainColor", "AccentColor", "OutlineColor", "FontColor",
			"ThemeManager_ThemeList", 'ThemeManager_CustomThemeList', 'ThemeManager_CustomThemeName',
		})
	end

	function SaveManager:BuildFolderTree()
		local paths = {
			self.Folder,
			self.Folder .. '/themes',
			self.Folder .. '/settings'
		}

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

	-- Optimized file list parsing
	function SaveManager:RefreshConfigList()
		local settingsPath = self.Folder .. '/settings'
		
		if not isfolder(settingsPath) then
			return {}
		end
		
		local success, list = pcall(listfiles, settingsPath)
		if not success then
			return {}
		end

		local configs = {}
		
		for i = 1, #list do
			local file = list[i]
			
			-- More efficient file extension check
			if file:sub(-5) == '.json' then
				-- Extract filename more efficiently
				local filename = file:match("([^/\\]+)%.json$")
				if filename then
					table.insert(configs, filename)
				end
			end
		end
		
		-- Sort alphabetically for better UX
		table.sort(configs)
		
		return configs
	end

	function SaveManager:SetLibrary(library)
		self.Library = library
	end

	function SaveManager:LoadAutoloadConfig()
		local autoloadFile = self.Folder .. '/settings/autoload.txt'
		
		if not isfile(autoloadFile) then
			return
		end
		
		local success, name = pcall(readfile, autoloadFile)
		if not success or not name or name == '' then
			return
		end

		local loadSuccess, err = self:Load(name)
		if not loadSuccess then
			return self.Library:Notify('Failed to load autoload config: ' .. tostring(err), 3)
		end

		self.Library:Notify(string.format('Auto loaded config "%s"', name), 2)
	end

	function SaveManager:BuildConfigSection(tab)
		assert(self.Library, 'Must set SaveManager.Library first')

		local section = tab:AddRightGroupbox('Configuration')

		section:AddInput('SaveManager_ConfigName', { Text = 'Config name' })
		section:AddDropdown('SaveManager_ConfigList', { 
			Text = 'Config list', 
			Values = self:RefreshConfigList(), 
			AllowNull = true 
		})

		section:AddDivider()

		-- Create config button
		section:AddButton({
			Text = 'Create config',
			Func = function()
				local name = Options.SaveManager_ConfigName.Value

				if name:gsub(' ', '') == '' then 
					return self.Library:Notify('Invalid config name (empty)', 2)
				end

				local success, err = self:Save(name)
				if not success then
					return self.Library:Notify('Failed to save: ' .. tostring(err), 3)
				end

				self.Library:Notify(string.format('Created config "%s"', name), 2)

				Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
				Options.SaveManager_ConfigList:SetValue(nil)
			end,
			Tooltip = 'Create a new config with the current settings'
		}):AddButton({
			Text = 'Load',
			Func = function()
				local name = Options.SaveManager_ConfigList.Value

				if not name then
					return self.Library:Notify('No config selected', 2)
				end

				local success, err = self:Load(name)
				if not success then
					return self.Library:Notify('Failed to load: ' .. tostring(err), 3)
				end

				self.Library:Notify(string.format('Loaded config "%s"', name), 2)
			end,
			Tooltip = 'Load the selected config'
		})

		-- Overwrite and delete buttons
		section:AddButton({
			Text = 'Overwrite config',
			Func = function()
				local name = Options.SaveManager_ConfigList.Value

				if not name then
					return self.Library:Notify('No config selected', 2)
				end

				local success, err = self:Save(name)
				if not success then
					return self.Library:Notify('Failed to overwrite: ' .. tostring(err), 3)
				end

				self.Library:Notify(string.format('Overwrote config "%s"', name), 2)
			end,
			Tooltip = 'Save over the selected config'
		}):AddButton({
			Text = 'Delete',
			DoubleClick = true,
			Func = function()
				local name = Options.SaveManager_ConfigList.Value

				if not name then
					return self.Library:Notify('No config selected', 2)
				end

				local file = self.Folder .. '/settings/' .. name .. '.json'
				if isfile(file) then
					delfile(file)
					self.Library:Notify(string.format('Deleted config "%s"', name), 2)
					Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
					Options.SaveManager_ConfigList:SetValue(nil)
				end
			end,
			Tooltip = 'Delete the selected config (double click)'
		})

		-- Refresh button
		section:AddButton({
			Text = 'Refresh list',
			Func = function()
				Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
				Options.SaveManager_ConfigList:SetValue(nil)
				self.Library:Notify('Config list refreshed', 1)
			end,
			Tooltip = 'Refresh the config list'
		})

		-- Autoload button
		section:AddButton({
			Text = 'Set as autoload',
			Func = function()
				local name = Options.SaveManager_ConfigList.Value
				
				if not name then
					return self.Library:Notify('No config selected', 2)
				end
				
				writefile(self.Folder .. '/settings/autoload.txt', name)
				SaveManager.AutoloadLabel:SetText('Current autoload: ' .. name)
				self.Library:Notify(string.format('Set "%s" to auto load', name), 2)
			end,
			Tooltip = 'Set this config to load automatically on startup'
		})

		-- Autoload status label
		SaveManager.AutoloadLabel = section:AddLabel('Current autoload: none', true)

		if isfile(self.Folder .. '/settings/autoload.txt') then
			local success, name = pcall(readfile, self.Folder .. '/settings/autoload.txt')
			if success and name then
				SaveManager.AutoloadLabel:SetText('Current autoload: ' .. name)
			end
		end

		SaveManager:SetIgnoreIndexes({ 'SaveManager_ConfigList', 'SaveManager_ConfigName' })
	end

	SaveManager:BuildFolderTree()
end

return SaveManager
