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
