{ inputs, pkgs, ... }:

let
  markdownPreviewVersion = "0.3.1";
  markdownPreviewServer = pkgs.fetchurl {
    url = "https://github.com/sammaji/markdown-preview.nvim/releases/download/v${markdownPreviewVersion}/markdown-preview-linux.tar.gz";
    hash = "sha256-hZeeHa3VHbUaXGZvavmo2RIOmMGvML1/1P8RgG94Y2Q=";
  };
in
{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    imports = [ ./monokai-kaku.nix ];

    enable = true;
    opts = {
      mouse = "a";
      number = true;
    };

    keymaps = [
      {
        mode = "n";
        key = "<C-b>";
        action = "<cmd>Neotree show last toggle<CR>";
        options.desc = "Toggle file explorer";
      }
      {
        mode = "n";
        key = "<C-S-e>";
        action = "<cmd>Neotree focus filesystem reveal<CR>";
        options.desc = "Reveal file in explorer";
      }
      {
        mode = "n";
        key = "<C-p>";
        action = "<cmd>Telescope find_files<CR>";
        options.desc = "Quick open file";
      }
    ];

    extraConfigLua = ''
      local codex_buffer

      vim.keymap.set("n", "<Space>aa", function()
        if codex_buffer and not vim.api.nvim_buf_is_valid(codex_buffer) then
          codex_buffer = nil
        end

        local window = codex_buffer and vim.fn.bufwinid(codex_buffer) or -1
        if window ~= -1 then
          if vim.fn.winlayout()[1] == "leaf" then
            vim.api.nvim_win_set_buf(window, vim.api.nvim_create_buf(true, false))
          else
            vim.api.nvim_win_hide(window)
          end
          return
        end

        if codex_buffer and vim.fn.jobwait({ vim.b[codex_buffer].terminal_job_id }, 0)[1] ~= -1 then
          vim.api.nvim_buf_delete(codex_buffer, {})
          codex_buffer = nil
        end

        if not codex_buffer and vim.fn.executable("codex") == 0 then
          vim.notify("Codex CLI was not found on PATH", vim.log.levels.ERROR)
          return
        end

        local buffer = codex_buffer or vim.api.nvim_create_buf(false, true)
        vim.api.nvim_open_win(buffer, true, {
          split = "right",
          win = -1,
          width = math.floor(vim.o.columns * 0.4),
        })

        if not codex_buffer then
          vim.cmd.terminal("codex")
          codex_buffer = vim.api.nvim_get_current_buf()
          vim.bo[codex_buffer].bufhidden = "hide"
          vim.bo[codex_buffer].buflisted = false
        end

        vim.cmd.startinsert()
      end, { desc = "Toggle Codex terminal" })
    '';

    lsp.servers.nil_ls.enable = true;

    plugins = {
      codediff.enable = true;
      lspconfig.enable = true;
      lualine.enable = true;
      render-markdown = {
        enable = true;
        settings.latex.enabled = false;
      };
      telescope.enable = true;
      web-devicons.enable = true;

      treesitter = {
        enable = true;
        highlight.enable = true;
      };

      neo-tree = {
        enable = true;
        settings = {
          close_if_last_window = true;
          sort_case_insensitive = true;

          source_selector = {
            winbar = true;
            tabs_layout = "start";
            sources = [
              {
                source = "filesystem";
                display_name = " Files ";
              }
              {
                source = "buffers";
                display_name = " Open Editors ";
              }
              {
                source = "git_status";
                display_name = " Changes ";
              }
            ];
          };

          window = {
            position = "left";
            width = 34;
            mappings = {
              "<C-b>" = "none";
              "<Left>" = "close_node";
              "<Right>" = "open";
              P = {
                command = "toggle_preview";
                config.use_float = false;
              };
            };
          };

          filesystem = {
            follow_current_file = {
              enabled = true;
              leave_dirs_open = true;
            };
            group_empty_dirs = true;
            use_libuv_file_watcher = true;
            filtered_items = {
              hide_dotfiles = false;
              never_show = [ ".git" ];
            };
            window.mappings = {
              "<F2>" = "rename";
              "<Del>" = "trash";
              "<C-c>" = "copy_to_clipboard";
              "<C-x>" = "cut_to_clipboard";
              "<C-v>" = "paste_from_clipboard";
            };
          };
        };
      };

      markdown-preview = {
        enable = true;
        package = pkgs.vimUtils.buildVimPlugin {
          pname = "markdown-preview-sammaji";
          version = markdownPreviewVersion;
          src = pkgs.fetchFromGitHub {
            owner = "sammaji";
            repo = "markdown-preview.nvim";
            rev = "89c74770e585bf0bd9863892b1e6c3a98a0e610a";
            hash = "sha256-NLGxPchS3GDul//4v81IQdr7lMNwAif7HJGKnWVmRSg=";
          };
          postInstall = ''
            mkdir -p "$out/app/bin"
            tar -xzf ${markdownPreviewServer} -C "$out/app/bin" markdown-preview-linux
            chmod +x "$out/app/bin/markdown-preview-linux"
          '';
          nvimRequireCheck = "markdown-preview";
        };
        settings.preview_options.front_matter = "panel";
      };
    };
  };
}
