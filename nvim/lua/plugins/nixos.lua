if vim.env.DOTS_NVIM_NIX ~= "1" then
  return {}
end

-- LazyVim enables servers from PATH when mason-lspconfig is absent.
return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  { "jay-babu/mason-nvim-dap.nvim", enabled = false },
}
