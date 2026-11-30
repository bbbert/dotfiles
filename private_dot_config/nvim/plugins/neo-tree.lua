return {
  -- Neo-tree
  {
    "nvim-neo-tree/neo-tree.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    cmd = "Neotree",
    init = function()
      vim.g.neo_tree_remove_legacy_commands = 1
    end,
    config = function()
      vim.api.nvim_create_autocmd("FocusGained", {
        callback = function()
          local ok, events = pcall(require, "neo-tree.events")
          if ok then
            events.fire_event(events.GIT_EVENT)
          end
        end,
      })

      require("neo-tree").setup({
        commands = {
          copy_path = function(state)
            local node = state.tree:get_node()
            if not node then
              return
            end

            local path = node.path or node:get_id()
            if not path or path == "" then
              return
            end

            require("clipboard").copy(path)
            vim.notify("Copied " .. path)
          end,
        },
        window = {
          width = 32,
          mappings = {
            ["<space>"] = "toggle_node",
            ["<2-LeftMouse>"] = "open",
            ["<CR>"] = "open",
            ["o"] = "open",
            ["S"] = "open_split",
            ["s"] = "open_vsplit",
            ["t"] = "open_tabnew",
            ["C"] = "close_node",
            ["a"] = "add",
            ["A"] = "add_directory",
            ["d"] = "delete",
            ["r"] = "rename",
            ["y"] = "copy_to_clipboard",
            ["Y"] = { "copy_path", desc = "Copy path to clipboard" },
            ["x"] = "cut_to_clipboard",
            ["p"] = "paste_from_clipboard",
            ["P"] = function(state)
              local manager = require("neo-tree.sources.manager")
              local renderer = require("neo-tree.ui.renderer")
              local utils = require("neo-tree.utils")
              local node = state.tree:get_node()
              if not node then
                return
              end
              local node_path = node:get_id()
              local node_parent_path, _ = utils.split_path(node_path)
              if not utils.is_subpath(state.path, node_parent_path) then
                state.path = node_parent_path
                manager.navigate(state, node_parent_path, node_parent_path)
              else
                renderer.focus_node(state, node_parent_path)
              end
            end,
            ["c"] = "copy",
            ["m"] = "move",
            ["q"] = "close_window",
            ["R"] = "refresh",
          },
        },
        filesystem = {
          use_libuv_file_watcher = true,
          follow_current_file = { enabled = true },
        },
      })
    end,
    lazy = true,
    keys = {
      { "<Leader>nn", "<Cmd>Neotree toggle<CR>", mode = "n" },
      { "<Leader>nf", "<Cmd>Neotree reveal_force_cwd<CR>", mode = "n" },
      { "<Leader>ng", "<Cmd>Neotree toggle git_status right<CR>", mode = "n" },
      { "<Leader>nb", "<Cmd>Neotree toggle buffers<CR>", mode = "n" },
    },
  },
}
