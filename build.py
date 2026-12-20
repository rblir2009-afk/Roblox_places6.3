#!/usr/bin/env python3
"""Package the editable Luau sources into a Studio command-bar installer."""
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sources = {
    'Config': 'Config.luau',
    'Map': 'Map.luau',
    'Monster': 'Monster.luau',
    'Server': 'Server.server.luau',
    'Client': 'Client.client.luau',
    'Animation': 'Animation.client.luau',
}
def quoted(text):
    level = '='
    while ']' + level + ']' in text:
        level += '='
    return '[' + level + '[' + text + ']' + level + ']'

out = ['-- Paste the entire file into the Roblox Studio command bar in EDIT mode.\n', 'local source = {}\n']
for name, path in sources.items():
    out.append('source.' + name + ' = ' + quoted((ROOT / 'src' / path).read_text(encoding='utf-8')) + '\n')
out.append('''
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
for _, spec in ipairs({{ReplicatedStorage, "Silence"}, {ServerScriptService, "SilenceModules"}, {ServerScriptService, "SilenceServer"}, {StarterPlayer.StarterPlayerScripts, "SilenceClient"}, {StarterPlayer.StarterPlayerScripts, "SilenceAnimation"}}) do local item = spec[1]:FindFirstChild(spec[2]); if item then item:Destroy() end end
local shared = Instance.new("Folder"); shared.Name = "Silence"; shared.Parent = ReplicatedStorage
local action = Instance.new("RemoteEvent"); action.Name = "Action"; action.Parent = shared
local state = Instance.new("StringValue"); state.Name = "State"; state.Value = "Загрузка..."; state.Parent = shared
local function scriptObject(class, name, text, parent)
 local s = Instance.new(class); s.Name = name; s.Source = text; s.Parent = parent; return s
end
scriptObject("ModuleScript", "Config", source.Config, shared)
local modules = Instance.new("Folder"); modules.Name = "SilenceModules"; modules.Parent = ServerScriptService
scriptObject("ModuleScript", "Map", source.Map, modules)
scriptObject("ModuleScript", "Monster", source.Monster, modules)
scriptObject("Script", "SilenceServer", source.Server, ServerScriptService)
scriptObject("LocalScript", "SilenceClient", source.Client, StarterPlayer.StarterPlayerScripts)
scriptObject("LocalScript", "SilenceAnimation", source.Animation, StarterPlayer.StarterPlayerScripts)
print("ПАЛАТА ТИШИНЫ установлена. Сохраните место и запустите Play для проверки.")
''')
(ROOT / 'Installer.luau').write_text(''.join(out), encoding='utf-8')
