-- nixpkgs-fmt is archived upstream in favour of nixfmt; prefer nixfmt where
-- it's installed (see also the conform setup in lua/plugins/editing.lua).
vim.bo.formatprg = vim.fn.executable('nixfmt') == 1 and 'nixfmt' or 'nixpkgs-fmt'
