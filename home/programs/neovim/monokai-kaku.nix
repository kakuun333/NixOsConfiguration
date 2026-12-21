{ lib, ... }:

let
  # MonokaiKaku palette from highlights.lua.
  colors = {
    bg = "#272822";
    fg = "#f8f8f2";
    fg_alt = "#f8f8f0";

    cursorline = "#3e3d32";
    selection = "#575959";
    gutter = "#272822";
    guide = "#464741";
    search = "#5f5f00";

    comment = "#75715e";
    keyword = "#f92672";
    string = "#e6db74";
    number = "#ae81ff";
    func_call = "#a6e22e";
    func_decl = "#a6e22e";
    class = "#4ec9b0";
    variable = "#96d3f3";
    parameter = "#fd971f";
    global = "#ff7373";
    macro = "#c4baff";
    enum_member = "#cdedb5";
    operator = "#f92672";
    overloaded_operator = "#ff5ea7";

    error = "#ff6767";
    warn = "#f4bf75";
    info = "#66d9ef";
    hint = "#a6e22e";
  };

  diagnosticIcons = lib.nixvim.toRawKeys {
    "vim.diagnostic.severity.ERROR" = "";
    "vim.diagnostic.severity.WARN" = "";
    "vim.diagnostic.severity.INFO" = "";
    "vim.diagnostic.severity.HINT" = "󰌵";
  };

  diagnosticSettings = {
    virtual_text = {
      prefix = lib.nixvim.mkRaw ''
        function(diagnostic)
          local icons = ${lib.nixvim.toLuaObject diagnosticIcons}
          return icons[diagnostic.severity] or "●"
        end
      '';
      spacing = 4;
      source = "if_many";
    };
    virtual_lines = false;
    signs.text = diagnosticIcons;
    underline = true;
    update_in_insert = false;
    severity_sort = true;
  };

  highlightGroups = {
    # Editor UI
    Normal = { fg = colors.fg; bg = colors.bg; };
    NormalNC = { fg = colors.fg; bg = colors.bg; };
    NormalFloat = { fg = colors.fg; bg = colors.bg; };
    FloatBorder = { fg = colors.guide; bg = colors.bg; };
    SignColumn = { fg = colors.fg; bg = colors.gutter; };
    EndOfBuffer = { fg = colors.bg; bg = colors.bg; };

    CursorLine = { bg = colors.cursorline; };
    CursorLineNr = { fg = colors.fg_alt; bg = colors.cursorline; bold = true; };
    LineNr = { fg = colors.fg; bg = colors.gutter; };

    Visual = { bg = colors.selection; };
    Search = { fg = colors.fg; bg = colors.search; };
    IncSearch = { fg = colors.bg; bg = colors.keyword; };
    CurSearch = { fg = colors.bg; bg = colors.keyword; };

    Whitespace = { fg = colors.guide; };
    NonText = { fg = colors.guide; };
    SpecialKey = { fg = colors.guide; };
    WinSeparator = { fg = colors.guide; bg = colors.bg; };

    Pmenu = { fg = colors.fg; bg = colors.cursorline; };
    PmenuSel = { fg = colors.bg; bg = colors.func_call; };
    PmenuSbar = { bg = colors.cursorline; };
    PmenuThumb = { bg = colors.guide; };

    # Vim syntax groups
    Comment = { fg = colors.comment; italic = true; };
    String = { fg = colors.string; };
    Character = { fg = colors.string; };
    Number = { fg = colors.number; };
    Boolean = { fg = colors.number; };
    Float = { fg = colors.number; };

    Keyword = { fg = colors.keyword; };
    Statement = { fg = colors.keyword; };
    Conditional = { fg = colors.keyword; };
    Repeat = { fg = colors.keyword; };
    Label = { fg = colors.keyword; };
    Exception = { fg = colors.keyword; };
    Operator = { fg = colors.operator; };

    Function = { fg = colors.func_call; };
    Identifier = { fg = colors.variable; };
    Type = { fg = colors.class; };
    Structure = { fg = colors.class; };
    Typedef = { fg = colors.func_call; italic = true; };
    StorageClass = { fg = colors.keyword; };

    PreProc = { fg = colors.keyword; };
    Include = { fg = colors.keyword; };
    Define = { fg = colors.keyword; };
    Macro = { fg = colors.macro; };

    Constant = { fg = colors.number; };
    Special = { fg = colors.number; };
    SpecialChar = { fg = colors.number; };
    Delimiter = { fg = colors.operator; };

    # Tree-sitter general groups
    "@comment" = { fg = colors.comment; italic = true; };
    "@comment.documentation" = { fg = colors.comment; italic = true; };
    "@string" = { fg = colors.string; };
    "@string.escape" = { fg = colors.number; };
    "@string.special" = { fg = colors.string; };
    "@character" = { fg = colors.string; };
    "@number" = { fg = colors.number; };
    "@boolean" = { fg = colors.keyword; };
    "@float" = { fg = colors.number; };

    "@keyword" = { fg = colors.keyword; };
    "@keyword.type" = { fg = colors.keyword; };
    "@keyword.function" = { fg = colors.keyword; };
    "@keyword.return" = { fg = colors.keyword; };
    "@keyword.conditional" = { fg = colors.keyword; };
    "@keyword.repeat" = { fg = colors.keyword; };
    "@keyword.operator" = { fg = colors.keyword; };
    "@keyword.import" = { fg = colors.keyword; };
    "@keyword.directive" = { fg = colors.keyword; };
    "@keyword.directive.define" = { fg = colors.keyword; };

    "@operator" = { fg = colors.operator; };
    "@punctuation.delimiter" = { fg = colors.operator; };
    "@punctuation.bracket" = { fg = colors.fg; };
    "@punctuation.special" = { fg = colors.operator; };

    "@function" = { fg = colors.func_decl; };
    "@function.call" = { fg = colors.func_call; };
    "@function.method" = { fg = colors.func_decl; };
    "@function.method.call" = { fg = colors.func_call; };
    "@function.builtin" = { fg = colors.func_call; italic = true; };
    "@function.macro" = { fg = colors.macro; };
    "@constructor" = { fg = colors.class; };

    "@type" = { fg = colors.class; };
    "@type.builtin" = { fg = colors.func_call; italic = true; };
    "@type.definition" = { fg = colors.func_call; italic = true; };
    "@module" = { fg = colors.fg; };
    "@namespace" = { fg = colors.fg; };

    "@variable" = { fg = colors.variable; };
    "@variable.builtin" = { fg = colors.parameter; italic = true; };
    "@variable.parameter" = { fg = colors.parameter; italic = true; };
    "@variable.member" = { fg = colors.variable; };
    "@property" = { fg = colors.variable; };
    "@field" = { fg = colors.variable; }; # older capture name

    "@constant" = { fg = colors.fg; };
    "@constant.builtin" = { fg = colors.number; };
    "@constant.macro" = { fg = colors.macro; };
    "@label" = { fg = colors.keyword; };
    "@attribute" = { fg = colors.keyword; };
    "@tag" = { fg = colors.keyword; };
    "@tag.attribute" = { fg = colors.func_decl; };
    "@tag.delimiter" = { fg = colors.operator; };

    # Tree-sitter C / C++ specific
    # @constant.builtin.cpp links to @constant.builtin
    "@constant.builtin.cpp" = { fg = colors.keyword; };
    "@type.cpp" = { fg = colors.class; };
    "@type.c" = { fg = colors.class; };
    "@type.builtin.cpp" = { fg = colors.keyword; italic = true; };
    "@type.builtin.c" = { fg = colors.func_call; italic = true; };
    "@variable.cpp" = { fg = colors.variable; };
    "@variable.c" = { fg = colors.variable; };
    "@variable.parameter.cpp" = { fg = colors.parameter; italic = true; };
    "@variable.parameter.c" = { fg = colors.parameter; italic = true; };
    "@variable.member.cpp" = { fg = colors.variable; };
    "@function.cpp" = { fg = colors.func_decl; };
    "@function.c" = { fg = colors.func_decl; };
    "@function.call.cpp" = { fg = colors.func_call; };
    "@function.call.c" = { fg = colors.func_call; };
    "@function.method.cpp" = { fg = colors.func_decl; };
    "@function.method.call.cpp" = { fg = colors.func_call; };
    "@function.macro.cpp" = { fg = colors.macro; };
    "@function.macro.c" = { fg = colors.macro; };
    "@constant.macro.cpp" = { fg = colors.macro; };
    "@constant.macro.c" = { fg = colors.macro; };
    "@keyword.directive.cpp" = { fg = colors.keyword; };
    "@keyword.directive.c" = { fg = colors.keyword; };
    "@keyword.cpp" = { fg = colors.keyword; };
    "@operator.cpp" = { fg = colors.operator; };
    "@operator.c" = { fg = colors.operator; };

    # LSP semantic tokens, especially clangd
    "@lsp.type.class" = { fg = colors.class; };
    "@lsp.type.struct" = { fg = colors.class; };
    "@lsp.type.enum" = { fg = colors.class; };
    "@lsp.type.enumMember" = { fg = colors.enum_member; };
    "@lsp.type.type" = { fg = colors.class; };
    "@lsp.type.typeParameter" = { fg = colors.class; };
    "@lsp.type.parameter" = { fg = colors.parameter; italic = true; };
    "@lsp.type.variable" = { fg = colors.variable; };
    "@lsp.type.property" = { fg = colors.variable; };
    "@lsp.type.function" = { fg = colors.func_call; };
    "@lsp.type.method" = { fg = colors.func_decl; };
    "@lsp.type.macro" = { fg = colors.macro; };
    "@lsp.type.namespace" = { fg = colors.fg; };
    "@lsp.type.operator" = { fg = colors.overloaded_operator; };

    "@lsp.type.class.cpp" = { fg = colors.class; };
    "@lsp.type.struct.cpp" = { fg = colors.class; };
    "@lsp.type.enum.cpp" = { fg = colors.class; };
    "@lsp.type.enumMember.cpp" = { fg = colors.enum_member; };
    "@lsp.type.type.cpp" = { fg = colors.class; };
    "@lsp.type.typeParameter.cpp" = { fg = colors.class; };
    "@lsp.type.parameter.cpp" = { fg = colors.parameter; italic = true; };
    "@lsp.type.variable.cpp" = { fg = colors.variable; };
    "@lsp.type.property.cpp" = { fg = colors.variable; };
    "@lsp.type.function.cpp" = { fg = colors.func_call; };
    "@lsp.type.method.cpp" = { fg = colors.func_decl; };
    "@lsp.type.macro.cpp" = { fg = colors.macro; };
    "@lsp.type.namespace.cpp" = { fg = colors.fg; };
    "@lsp.type.operator.cpp" = { fg = colors.overloaded_operator; };
    "@lsp.type.modifier.cpp" = { fg = colors.keyword; };

    # Common clangd semantic token modifiers
    "@lsp.typemod.function.declaration.cpp" = { fg = colors.func_decl; };
    "@lsp.typemod.method.declaration.cpp" = { fg = colors.func_decl; };
    "@lsp.typemod.variable.globalScope.cpp" = { fg = colors.global; italic = true; };
    "@lsp.typemod.variable.static.cpp" = { fg = colors.variable; italic = true; };
    "@lsp.typemod.property.static.cpp" = { fg = colors.variable; italic = true; };
    "@lsp.typemod.macro.defaultLibrary.cpp" = { fg = colors.macro; };
    "@lsp.typemod.type.defaultLibrary.cpp" = { fg = colors.class; };
    "@lsp.mod.deprecated" = { strikethrough = true; };

    # Diagnostics
    DiagnosticError = { fg = colors.error; };
    DiagnosticWarn = { fg = colors.warn; };
    DiagnosticInfo = { fg = colors.info; };
    DiagnosticHint = { fg = colors.hint; };
    DiagnosticVirtualTextError = { fg = colors.error; bg = "NONE"; };
    DiagnosticVirtualTextWarn = { fg = colors.warn; bg = "NONE"; };
    DiagnosticVirtualTextInfo = { fg = colors.info; bg = "NONE"; };
    DiagnosticVirtualTextHint = { fg = colors.hint; bg = "NONE"; };
    DiagnosticSignError = { fg = colors.error; bg = colors.gutter; };
    DiagnosticSignWarn = { fg = colors.warn; bg = colors.gutter; };
    DiagnosticSignInfo = { fg = colors.info; bg = colors.gutter; };
    DiagnosticSignHint = { fg = colors.hint; bg = colors.gutter; };
    DiagnosticUnderlineError = { sp = colors.error; undercurl = true; };
    DiagnosticUnderlineWarn = { sp = colors.warn; undercurl = true; };
    DiagnosticUnderlineInfo = { sp = colors.info; undercurl = true; };
    DiagnosticUnderlineHint = { sp = colors.hint; undercurl = true; };

    # Telescope / Trouble / nvim-tree nice defaults
    TelescopeNormal = { fg = colors.fg; bg = colors.bg; };
    TelescopeBorder = { fg = colors.guide; bg = colors.bg; };
    TelescopeSelection = { fg = colors.fg; bg = colors.cursorline; };
    TelescopeMatching = { fg = colors.string; bold = true; };
    TroubleNormal = { fg = colors.fg; bg = colors.bg; };
    NvimTreeNormal = { fg = colors.fg; bg = colors.bg; };
    NvimTreeFolderName = { fg = colors.func_call; };
    NvimTreeOpenedFolderName = { fg = colors.func_decl; bold = true; };
    NvimTreeGitDirty = { fg = colors.warn; };

    # Apply the file tree colors to the configured Neo-tree explorer.
    NeoTreeNormal.link = "Normal";
    NeoTreeNormalNC.link = "NormalNC";
    NeoTreeDirectoryName.fg = colors.func_call;
    NeoTreeRootName = { fg = colors.func_decl; bold = true; };
    NeoTreeGitModified.fg = colors.warn;
  };
in
{
  opts.termguicolors = true;
  highlightOverride = highlightGroups;
  diagnostic.settings = diagnosticSettings;

  autoGroups.MonokaiKakuHighlights.clear = true;
  autoCmd = [
    {
      event = [ "ColorScheme" ];
      group = "MonokaiKakuHighlights";
      desc = "Restore MonokaiKaku highlights and diagnostics";
      callback = lib.nixvim.mkRaw ''
        function()
          local highlights = ${lib.nixvim.toLuaObject highlightGroups}
          for group, attrs in pairs(highlights) do
            vim.api.nvim_set_hl(0, group, attrs)
          end
          vim.diagnostic.config(${lib.nixvim.toLuaObject diagnosticSettings})
        end
      '';
    }
  ];
}
