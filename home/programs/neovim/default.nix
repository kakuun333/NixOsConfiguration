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
    enable = true;
    opts.number = true;

    keymaps = [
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
