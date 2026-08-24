alias python='python3'
alias py='python3'
alias cls='clear'
alias allUpdate='brew update && brew upgrade --yes && brew cleanup'
allCleanup() {
  local d before after
  before=$(df -k / | awk 'NR==2{print $4}')
  for d in ~/Library/Caches ~/.pyenv/cache ~/.Trash; do
    [[ -d $d ]] || continue
    find "$d" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null
    echo "cleaned: $d"
  done
  after=$(df -k / | awk 'NR==2{print $4}')
  echo "freed: $(( (after - before) / 1024 )) MB"
}
alias reload='source ~/.zshrc'
local ZSH_DEBUG_CMD

# brew 　の場合
fpath=($(brew --prefix)/share/zsh/site-functions $fpath)

# brew じゃない
fpath=(~/.zsh/completion $fpath)

# 補完機能有効にする
autoload -U compinit
compinit -u

# 補完候補に色つける
autoload -U colors
colors
zstyle ':completion:*' list-colors "${LS_COLORS}"

# 単語の入力途中でもTab補完を有効化
setopt complete_in_word
# 補完候補をハイライト
zstyle ':completion:*:default' menu select=1
# キャッシュの利用による補完の高速化
zstyle ':completion::complete:*' use-cache true
# 大文字、小文字を区別せず補完する
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
# 補完リストの表示間隔を狭くする
setopt list_packed

# コマンドの打ち間違いを指摘してくれる
setopt correct
SPROMPT="correct: $RED%R$DEFAULT -> $GREEN%r$DEFAULT ? [Yes/No/Abort/Edit] => "

export PATH=/opt/homebrew/bin:$PATH
export VOLTA_HOME="$HOME/.volta"
export PATH="$VOLTA_HOME/bin:$PATH"
#eval "$(/opt/homebrew/bin/brew shellenv)"

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
export PATH="$HOME/.volta/bin:$PATH"
