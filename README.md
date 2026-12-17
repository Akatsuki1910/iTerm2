# iTerms2

最初

```sh
sh setup.sh
```

dotfiles をセット

```sh
sh link.sh
```

dotfiles を持ってくる

```sh
sh from-copy.sh
```

フォント入れる

```sh
https://github.com/powerline/fonts/blob/master/SourceCodePro/Source%20Code%20Pro%20for%20Powerline.otf
```

リンクされてないやついないかチェック

```sh
find dotfiles -type f -exec stat -f '%l  %N' {} \;
```

homebrewの移動

```sh
# 元のPCでこれを実行
brew bundle dump --global
# 新しいPCでこれを実行
brew bundle --global
```
