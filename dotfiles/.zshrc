# ~/.zshrc : 対話シェル用。setopt / autoload / zstyle / bindkey / alias はここ。
# 環境変数と PATH は .zprofile。

# ============================================================
# oh-my-zsh
# ============================================================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="ori"
# 巨大リポジトリで git の dirty 判定を速くする（未追跡ファイルを無視）
DISABLE_UNTRACKED_FILES_DIRTY="true"
# zsh-syntax-highlighting は必ず最後
plugins=(git zsh-syntax-highlighting zsh-autosuggestions)
source $ZSH/oh-my-zsh.sh
# ここより下は oh-my-zsh の設定を上書きする（compinit は oh-my-zsh が実行済み）

# ============================================================
# 履歴
# ============================================================
HISTFILE=$HOME/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt extended_history        # 実行時刻と所要時間も記録
setopt share_history           # 複数ペイン/タブで履歴を共有
setopt hist_ignore_all_dups    # 重複は古い方を消す
setopt hist_ignore_space       # 行頭スペースで履歴に残さない
setopt hist_reduce_blanks
setopt hist_verify             # !! を即実行せず行に展開して止める
setopt hist_no_store           # history コマンド自体は残さない
setopt hist_fcntl_lock

# ============================================================
# setopt
# ============================================================
# ディレクトリ
setopt auto_cd auto_pushd pushd_ignore_dups pushd_silent pushd_to_home cdable_vars
DIRSTACKSIZE=20

# 補完
setopt complete_in_word        # 単語の途中でも補完
setopt always_to_end           # 補完後カーソルを末尾へ
setopt auto_param_slash        # ディレクトリ補完で末尾に /
setopt list_packed             # 候補リストを詰めて表示
unsetopt menu_complete         # 1発目で勝手に確定しない

# グロブ
setopt extended_glob           # (#q) や ^foo が使える
setopt numeric_glob_sort       # file2 < file10 の順
setopt magic_equal_subst       # --out=~/foo の ~ を展開
setopt nonomatch               # マッチ0でもエラーにせず渡す

# 操作性
setopt interactive_comments no_flow_control no_beep long_list_jobs notify rc_quotes
setopt correct                 # コマンド名の打ち間違いを指摘
SPROMPT="correct: %F{red}%R%f -> %F{green}%r%f ? [Yes/No/Abort/Edit] => "

# 好みで有効化:
# setopt no_clobber            # > で上書き禁止（強制は >|）
# setopt glob_dots             # * がドットファイルにもマッチ（rm * が危険になる）

# ============================================================
# autoload（-U: alias 展開しない / -z: zsh 形式で読む）
# ============================================================
autoload -Uz add-zsh-hook
autoload -Uz colors && colors
autoload -Uz zmv               # 一括リネーム: zmv -n '(*).txt' '$1.md'
autoload -Uz zargs zcalc

# man より詳しい run-help（zsh は run-help を man に alias しているので外す）
(( ${+aliases[run-help]} )) && unalias run-help
autoload -Uz run-help run-help-git run-help-sudo run-help-openssl

# C-x C-e で $EDITOR にコマンドラインを持ち込む
autoload -Uz edit-command-line && zle -N edit-command-line

# C-w の単語境界を bash 風（/ や . で止まる）に
autoload -Uz select-word-style && select-word-style bash

# ============================================================
# zstyle（補完）
# ============================================================
zstyle ':completion:*' menu select
# 大小無視 -> 区切り部分一致 -> 中間一致 の3段フォールバック
zstyle ':completion:*' matcher-list \
  'm:{a-zA-Z}={A-Za-z}' \
  'r:|[._-]=* r:|=*' \
  'l:|=* r:|=*'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose yes
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' rehash true            # brew install 直後も補完に出る
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*:messages'     format '%F{cyan}%d%f'
zstyle ':completion:*:warnings'     format '%F{red}no matches: %d%f'

zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/compcache"
[[ -d ${XDG_CACHE_HOME:-$HOME/.cache}/zsh ]] || mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

zstyle ':completion:*:cd:*' ignore-parents parent pwd              # cd ../ で自分を出さない
zstyle ':completion:*:(rm|cp|mv|diff|kill):*' ignore-line other    # 既に書いた引数を除外
zstyle ':completion:*:*:*:*:processes' command 'ps -u $USER -o pid,user,%cpu,tty,cmd -w'
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:sudo:*' command-path /opt/homebrew/bin /opt/homebrew/sbin /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin
zstyle ':completion::complete:*' gain-privileges 1
# ssh/scp のホスト補完から不要な候補を消す
zstyle ':completion:*:(ssh|scp|sftp|rsync):*:hosts-host' ignored-patterns \
  '*.*' loopback localhost '127.0.0.*' '255.255.255.255' '::1' 'fe80::*'

# ============================================================
# bindkey
# ============================================================
bindkey -e
bindkey '^X^E' edit-command-line

# 途中まで打って ↑ でその前方一致だけを履歴検索
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^P'   up-line-or-beginning-search
bindkey '^N'   down-line-or-beginning-search

bindkey '^[[1;5C' forward-word       # iTerm2: Ctrl+Right
bindkey '^[[1;5D' backward-word      # iTerm2: Ctrl+Left
bindkey '^U'      backward-kill-line
bindkey '^[[3~'   delete-char

# ============================================================
# iTerm2 shell integration（マーク移動 / badge / imgcat / it2* コマンド）
# ============================================================
[[ -r $HOME/.iterm2_shell_integration.zsh ]] && source $HOME/.iterm2_shell_integration.zsh

# ============================================================
# ツール（compinit の後に読む必要があるもの）
# ============================================================
[[ -s $BUN_INSTALL/_bun ]] && source "$BUN_INSTALL/_bun"

# nvm は source に ~106ms かかるが、~/.nvm に node が1本も入っておらず
# 実際の node は /opt/homebrew/bin/node。なので nvm 初回実行時だけ読む。
nvm() {
  unfunction nvm
  [[ -s /opt/homebrew/opt/nvm/nvm.sh ]] && source /opt/homebrew/opt/nvm/nvm.sh
  [[ -s /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm ]] && \
    source /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm
  nvm "$@"
}

# ============================================================
# alias / 関数
# ============================================================
alias python='python3'
alias py='python3'
alias cls='clear'
alias reload='exec zsh -l'     # source ~/.zshrc は PATH と compinit が二重になる
alias allUpdate='brew update && brew upgrade --yes && brew cleanup'
alias spi='spicetify update && spicetify restore backup && spicetify apply'

allCleanup() {
  local d before after
  before=$(df -k / | awk 'NR==2{print $4}')
  for d in ~/Library/Caches ~/.pyenv/cache ~/.Trash ~/Library/Application\ Support/Claude/vm_bundles; do
    [[ -d $d ]] || continue
    echo "cleaning: $d"
    find "$d" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null
    echo "cleaned: $d"
  done
  after=$(df -k / | awk 'NR==2{print $4}')
  echo "freed: $(( (after - before) / 1024 )) MB"
}
export CLOUDSDK_PYTHON=/opt/homebrew/bin/python3
