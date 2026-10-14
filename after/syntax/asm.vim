" ---------------------------------------------------------------------------
" after/syntax/asm.vim
"
" Purpose: make Neovim highlight AArch64 GNU-as source files (.S) correctly.
"
" Background: the stock asm/gas syntax files treat EVERY '#' as the start of
" a comment, because that is true for x86 GNU as and several other targets.
" On AArch64 that is wrong in two ways:
"   1. '#define', '#include', '#if' ... are C-preprocessor directives
"      (the capital .S extension means gcc runs cpp over the file first).
"   2. '#' inside an instruction marks an immediate: 'mov x0, #1'.
"
" This file is sourced AFTER the stock syntax, so anything we define here
" takes priority over the stock rules when both match at the same position.
" ---------------------------------------------------------------------------

" Remove the stock comment groups. 'silent!' suppresses the error if a group
" with that name does not exist in whichever syntax file got loaded
" (asm.vim names it asmComment, gas.vim uses gasComment).
silent! syntax clear asmComment
silent! syntax clear gasComment

" AArch64 comment style 1: '//' to end of line.
" 'contains=@Spell' lets spellcheck work inside comments if you enable it.
syntax match asmComment "//.*" contains=@Spell

" AArch64 comment style 2: C-style block comments, may span several lines.
syntax region asmComment start="/\*" end="\*/" contains=@Spell

" AArch64 comment style 3: '#' ONLY when it is the first non-blank character
" on the line AND is followed by whitespace or end of line. Requiring that
" trailing space keeps '#define' / '#include' out of this rule.
" Note that '#' mid-line (an immediate) is deliberately NOT matched here.
syntax match asmComment "^\s*#\(\s.*\)\=$" contains=@Spell

" C-preprocessor directives. '^\s*' lets them be indented. '\>' is a word
" boundary so '#define' matches but '#definefoo' would not. '.*' extends the
" highlight to end of line so the macro name and body are highlighted too.
" This rule is defined AFTER the comment rules, so it wins any tie.
syntax match asmPreProc "^\s*#\s*\(include\|define\|undef\|ifdef\|ifndef\|if\|elif\|else\|endif\|pragma\|error\|warning\|line\)\>.*"

" Immediate operands, e.g. '#16' or '#0xff' or '#-1'. Optional, but gives the
" immediates a number color instead of leaving them as plain text.
syntax match asmImmediate "#-\=\(0[xX]\x\+\|\d\+\)\>"

" Link our groups to the standard highlight groups so every colorscheme
" already knows how to color them. 'default' means a colorscheme or your own
" config can still override these links.
highlight default link asmComment   Comment
highlight default link asmPreProc   PreProc
highlight default link asmImmediate Number
