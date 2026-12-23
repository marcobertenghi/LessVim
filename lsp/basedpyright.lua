-- Extends the basedpyright config shipped with nvim-lspconfig.
return {
  -- Blink v1 cannot merge shared completion data with each item's data.
  -- Ask basedpyright to send the full context needed to resolve documentation.
  capabilities = {
    textDocument = {
      completion = { completionList = { applyKindSupport = false } },
    },
  },
  settings = {
    basedpyright = {
      analysis = {
        -- basedpyright's default ("recommended") is extremely strict;
        -- "standard" matches regular pyright. Bump to "strict" if you like pain.
        typeCheckingMode = 'standard',
      },
    },
  },
}
