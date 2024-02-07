source ./common.sh

while read file; do
  split_name=(${file//\// })
  split_length=${#split_name[@]}
  cd $dotfile_path
  for ((i = 0; i < $split_length - 1; i++)); do
    mkdir -p ${split_name[$i]}
    cd ${split_name[$i]}
  done
  file_name=${split_name[$split_length - 1]}
  cp $HOME/$file $file_name
done <./files.txt
