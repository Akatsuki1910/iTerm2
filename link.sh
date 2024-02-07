source ./common.sh

while read file; do
  ln -f $dotfile_path/$file $HOME/$file
done <./files.txt
