# ~/.zprofile : ログインシェルで1回だけ。環境変数と PATH 専用。
# setopt / autoload / zstyle / alias / 関数 は .zshrc へ。

# --- 配列の重複を自動排除（reload しても PATH が伸びない）---
typeset -U path PATH fpath FPATH manpath MANPATH

# --- Homebrew（brew shellenv は subprocess で ~18ms 使うので静的に展開）---
if [[ -d /opt/homebrew ]]; then
  export HOMEBREW_PREFIX=/opt/homebrew
  export HOMEBREW_CELLAR=/opt/homebrew/Cellar
  export HOMEBREW_REPOSITORY=/opt/homebrew
  export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
  [[ -z ${MANPATH-} ]] || export MANPATH=":${MANPATH#:}"
  path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# --- PATH（左が優先。元の .zprofile + .zshrc の解決順を維持）---
export VOLTA_HOME="$HOME/.volta"
export BUN_INSTALL="$HOME/.bun"
export NVM_DIR="$HOME/.nvm"
path=(
  $HOME/.local/bin
  $BUN_INSTALL/bin
  $HOME/.yarn/bin
  $HOME/.config/yarn/global/node_modules/.bin
  $HOME/.local/share/aquaproj-aqua/bin
  $VOLTA_HOME/bin
  $path
  $HOME/.pub-cache/bin
)

# --- 補完関数の探索パス（compinit より前に確定させる必要がある）---
fpath=($HOME/.zsh/completion $fpath)

# --- ロケール / エディタ / ページャ ---
export LANG=ja_JP.UTF-8
export EDITOR=vim
export VISUAL=$EDITOR
export PAGER=less
export LESS='-R -i -M -j.5'
export LESSHISTFILE=-

export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$HOME/.cache}
export XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_ENV_HINTS=1
export GPG_TTY=$TTY

# --- 外部ツール ---
[[ -r $HOME/.orbstack/shell/init.zsh ]] && source $HOME/.orbstack/shell/init.zsh
[[ -r $HOME/.local/bin/env ]] && source $HOME/.local/bin/env
