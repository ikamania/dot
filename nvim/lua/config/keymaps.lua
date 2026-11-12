-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("n", "-", function()
  require("oil").open()
end, { desc = "Open Oil" })

-- code-runner
vim.keymap.set("n", "<F4>", "<cmd>RunCode<cr>", { desc = "Run Code" })

-- theme change
vim.keymap.set("n", "<leader>ut", function()
  local gruvbox = require("gruvbox")

  if vim.o.background == "dark" then
    vim.o.background = "light"
    gruvbox.setup({ transparent_mode = false })
  else
    vim.o.background = "dark"
    gruvbox.setup({ transparent_mode = true })
  end

  vim.cmd.colorscheme("gruvbox")
end, { desc = "Toggle Light/Dark Theme" })

-- Saved command manager
local commands_file = vim.fn.stdpath("data") .. "/saved_commands.json"

local function load_commands()
  local file = io.open(commands_file, "r")
  if not file then
    return {}
  end

  local content = file:read("*a")
  file:close()

  local ok, result = pcall(vim.json.decode, content)
  return ok and result or {}
end

local function save_commands(commands)
  local file = io.open(commands_file, "w")
  if not file then
    return
  end

  file:write(vim.json.encode(commands))
  file:close()
end

local function add_command()
  vim.ui.input({ prompt = "Command name: " }, function(name)
    if not name or name == "" then
      return
    end

    vim.ui.input({ prompt = "Command: " }, function(command)
      if not command or command == "" then
        return
      end

      local commands = load_commands()
      commands[name] = command
      save_commands(commands)

      vim.notify("Saved command: " .. name)
    end)
  end)
end

local function run_command()
  local commands = load_commands()
  local names = vim.tbl_keys(commands)

  if #names == 0 then
    vim.notify("No saved commands", vim.log.levels.WARN)
    return
  end

  table.sort(names)

  vim.ui.select(names, {
    prompt = "Select command:",
    format_item = function(name)
      return name .. " → " .. commands[name]
    end,
  }, function(choice)
    if not choice then
      return
    end

    vim.cmd("botright 15new")
    vim.fn.termopen({ "sh", "-c", commands[choice] })
    vim.cmd("startinsert")
  end)
end

local function delete_command()
  local commands = load_commands()
  local names = vim.tbl_keys(commands)

  if #names == 0 then
    return
  end

  vim.ui.select(names, {
    prompt = "Delete command:",
  }, function(choice)
    if not choice then
      return
    end

    commands[choice] = nil
    save_commands(commands)

    vim.notify("Deleted: " .. choice)
  end)
end

-- Keymaps
vim.keymap.set("n", "<leader>rc", add_command, {
  desc = "Create saved command",
})

vim.keymap.set("n", "<leader>rr", run_command, {
  desc = "Run saved command",
})

vim.keymap.set("n", "<leader>rd", delete_command, {
  desc = "Delete saved command",
})
