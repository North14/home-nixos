vim.opt.shell = 'bash'
vim.opt.guifont = 'DejaVuSansMonoNerdFont 11'

-- Keep vim-plug as the plugin manager used by the original configuration.
vim.fn['plug#begin']()
vim.cmd [[
  Plug 'tpope/vim-fugitive'
  Plug 'prettier/vim-prettier', { 'do': 'yarn install' }
  Plug 'neoclide/coc.nvim', { 'branch': 'release' }
  Plug 'neanias/everforest-nvim'
  Plug 'ap/vim-css-color'
  Plug 'junegunn/fzf'
  Plug 'junegunn/fzf.vim'
  Plug 'jmcantrell/vim-virtualenv'
  Plug 'tpope/vim-sensible'
  Plug 'tpope/vim-vinegar'
  Plug 'tpope/vim-surround'
  Plug 'lervag/vimtex'
  Plug 'jiangmiao/auto-pairs'
  Plug 'godlygeek/tabular'
  Plug 'milanglacier/minuet-ai.nvim'
  Plug 'olimorris/codecompanion.nvim'
  Plug 'nvim-lua/plenary.nvim'
  Plug 'nvim-treesitter/nvim-treesitter'
]]
vim.fn['plug#end']()

vim.cmd.colorscheme('everforest')

vim.opt.autoindent = true
vim.opt.wrap = false
vim.opt.backspace = { 'indent', 'eol', 'start' }
vim.opt.ruler = true
vim.opt.relativenumber = true
vim.opt.number = true
vim.opt.numberwidth = 5
vim.opt.cursorline = true
vim.opt.ignorecase = true
vim.opt.incsearch = true
vim.opt.updatetime = 300
vim.opt.hidden = true
vim.opt.expandtab = true
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.list = true
vim.opt.listchars = { eol = '$', tab = '>-', trail = '~' }

vim.cmd('syntax on')
vim.cmd('filetype plugin indent on')

-- Keep temporary files in the same secure cache location as init.vim.
local cache = vim.env.XDG_CACHE_HOME or (vim.env.HOME .. '/.cache')
vim.opt.undodir = cache .. '/vim/undo//'
vim.opt.backupdir = cache .. '/vim/backup//'
vim.opt.directory = cache .. '/vim/swap//'

vim.g.tex_flavor = 'latex'
vim.g.vimtex_view_method = 'zathura'
vim.g.vimtex_compiler_method = 'tectonic'
vim.g.vimtex_compiler_tectonic = {
  options = { '-Z="shell-escape"', '--keep-logs' },
}

-- Run the current file with F7.
vim.keymap.set('n', '<F7>', ':w<cr>:!clear;"%:p"<cr>', { remap = true })
if vim.fn.has('gui_running') == 1 then
  vim.cmd('map <S-Insert> <MiddleMouse>')
  vim.cmd('map! <S-Insert> <MiddleMouse>')
end

vim.g.webdevicons_enable_ctrlp = 1
vim.keymap.set('n', '<C-p>', ':FZF -m<cr>', { silent = true })
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>')

vim.g['prettier#config#tab_width'] = '2'
vim.g['prettier#config#use_tabs'] = 'false'
vim.api.nvim_create_user_command('Prettier', 'CocCommand prettier.formatFile', {})

local function check_back_space()
  local col = vim.fn.col('.') - 1
  return col == 0 or vim.fn.getline('.'):sub(col, col):match('%s') ~= nil
end

vim.keymap.set('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then
    return vim.api.nvim_replace_termcodes('<C-n>', true, false, true)
  elseif check_back_space() then
    return vim.api.nvim_replace_termcodes('<Tab>', true, false, true)
  end
  return vim.fn['coc#refresh']()
end, { silent = true, expr = true })
vim.keymap.set('i', '<S-Tab>', function()
  local key = vim.fn.pumvisible() == 1 and '<C-p>' or '<C-h>'
  return vim.api.nvim_replace_termcodes(key, true, false, true)
end, { expr = true })

vim.keymap.set('n', 'K', function()
  if vim.fn.CocAction('hasProvider', 'hover') ~= 0 then
    vim.fn.CocActionAsync('doHover')
  else
    vim.cmd('!' .. vim.o.keywordprg .. ' ' .. vim.fn.expand('<cword>'))
  end
end, { silent = true })
vim.keymap.set('n', 'gd', '<Plug>(coc-definition)', { silent = true })
vim.keymap.set('n', 'gi', '<Plug>(coc-implementation)', { silent = true })
vim.keymap.set('n', 'gr', '<Plug>(coc-references)', { silent = true })

vim.opt.statusline = '%f%m%r%h%w [%{&ff}]%=[%03.3b/%02.2B] [POS=%04v]'
vim.opt.laststatus = 2

vim.fn['coc#add_extension'](
  'coc-json', 'coc-prettier', 'coc-html', 'coc-yaml', 'coc-css',
  'coc-tsserver', 'coc-eslint', 'coc-python', 'coc-markdownlint',
  'coc-marketplace', 'coc-emmet', 'coc-lists', 'coc-snippets', 'coc-go'
)

vim.cmd('highlight Normal ctermbg=NONE guibg=NONE')

local function get_secure_openrouter_key()
  if vim.g.minuet_openrouter_key and vim.g.minuet_openrouter_key ~= '' then
    return vim.g.minuet_openrouter_key
  end

  local handle = io.popen('secret-tool lookup service openrouter')
  if not handle then return '' end

  local result = handle:read('*a')
  handle:close()
  local clean_key = result:gsub('%s+', '')
  if clean_key ~= '' then
    vim.g.minuet_openrouter_key = clean_key
    return clean_key
  end

  vim.notify("Minuet: Couldn't pull OpenRouter token from secure storage.", vim.log.levels.ERROR)
  return ''
end

require('minuet').setup {
  provider = 'openai_compatible',
  notify = 'debug',
  request_timeout = 2.5,
  throttle = 1500,
  debounce = 600,
  provider_options = {
    openai_compatible = {
      name = 'OpenRouter-deepseek',
      end_point = 'https://openrouter.ai/api/v1/chat/completions',
      model = 'deepseek/deepseek-v4-flash',
      api_key = get_secure_openrouter_key,
      optional = {
        max_tokens = 128,
        top_p = 0.9,
        provider = { sort = 'throughput' },
        reasoning = { effort = 'none' },
      },
    },
  },
  virtualtext = {
    auto_trigger_ft = { '*' },
    keymap = {
      accept = '<A-A>',
      accept_line = '<A-a>',
      accept_n_lines = '<A-z>',
      prev = '<A-N>',
      next = '<A-n>',
      dismiss = '<A-e>',
    },
  },
  duet = {
    provider = 'openai_compatible',
    preview = { cursor = '@' },
    provider_options = {
      openai_compatible = {
        name = 'OpenRouter-deepseek',
        end_point = 'https://openrouter.ai/api/v1/chat/completions',
        model = 'moonshotai/kimi-k3',
        api_key = get_secure_openrouter_key,
        stream = true,
        optional = {
          top_p = 0.9,
          reasoning = { effort = 'none' },
          provider = { sort = 'throughput' },
        },
      },
    },
  },
}

vim.g.AutoPairsShortcutJump = ''
vim.g.AutoPairsShortcutToggle = ''
vim.keymap.set('n', '<A-p>', ':Minuet duet predict<CR>', { silent = true })
vim.keymap.set('n', '<A-a>', ':Minuet duet apply<CR>', { silent = true })
vim.keymap.set('n', '<A-d>', ':Minuet duet dismiss<CR>', { silent = true })

require('codecompanion').setup({
  adapters = {
    openrouter = function()
      return require('codecompanion.adapters').extend('openai', {
        name = 'openrouter',
        url = 'https://openrouter.ai/api/v1/chat/completions',
        env = { api_key = get_secure_openrouter_key },
        schema = {
          model = {
            default = 'deepseek/deepseek-v4-flash-0731',
            choices = { 'deepseek/deepseek-v4-flash-0731', 'openrouter/free' },
          },
        },
      })
    end,
    opencode = function()
      return require('codecompanion.adapters').extend('openai', {
        name = 'opencode',
        cmd = 'opencode acp',
      })
    end,
  },
  strategies = {
    chat = { adapter = 'opencode' },
    inline = { adapter = 'opencode' },
    agent = { adapter = 'opencode' },
  },
})
