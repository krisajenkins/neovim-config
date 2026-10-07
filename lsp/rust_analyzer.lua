return {
    cmd = { 'rust-analyzer' },
    filetypes = { 'rust' },
    -- Root at the workspace (Cargo.lock), not the nearest crate, so a
    -- multi-crate workspace gets one server rather than one per crate.
    root_markers = { { 'Cargo.lock', 'rust-project.json' }, 'Cargo.toml' },
}
