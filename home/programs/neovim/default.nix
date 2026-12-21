{ inputs, ... }:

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

    plugins = {
      codediff.enable = true;
      lualine.enable = true;
      telescope.enable = true;
    };
  };
}
