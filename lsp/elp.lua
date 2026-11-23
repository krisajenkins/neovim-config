-- ELP (Erlang Language Platform), the successor to the archived erlang_ls.
return {
    cmd = { 'elp', 'server' },
    filetypes = { 'erlang' },
    root_markers = { '.elp.toml', 'rebar.config', 'erlang.mk', '.git' },
}
