filetype plugin indent on
syntax on

" Colors: jellybeans with a transparent background
let g:jellybeans_overrides = {
\    'background': { 'ctermbg': 'none', '256ctermbg': 'none' },
\}
if has('termguicolors') && &termguicolors
    let g:jellybeans_overrides['background']['guibg'] = 'none'
    let g:jellybeans_use_lowcolor_black = 1
endif
colorscheme jellybeans

" General
set clipboard^=unnamed
set number relativenumber
set showcmd showmode wildmenu
set undofile

" Search
set incsearch hlsearch ignorecase smartcase

" Scrolling and splits
set scrolloff=5 sidescrolloff=5
set splitbelow splitright

" Indentation
set expandtab shiftwidth=4 softtabstop=4 tabstop=4
set autoindent smartindent

" Cursor: beam in insert, underline in replace, block in normal
let &t_SI = "\e[6 q"
let &t_SR = "\e[4 q"
let &t_EI = "\e[2 q"

" Mappings
" kj leaves insert mode; Space clears search highlight
inoremap kj <Esc>
nnoremap <Space> :noh<CR>

" Keep the cursor centered on half-page scrolls and search jumps
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv

" ,ban in shell scripts inserts an echo banner
autocmd FileType sh inoremap ,ban echo "****************************************************************"<CR>echo "                "<CR>echo "****************************************************************"<Esc>k$hi
