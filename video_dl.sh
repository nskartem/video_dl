#!/bin/bash

set -e

# Имя файла ссылок
links_file=$1
# Имя директории для хранения скачанных файлов
dir=$2

declare -A links

# Считываем строки из файла, внутри строки разделитель пробел (" ")
while IFS=' ' read -r link fname; do
    # Если строка начинается с "-", это субдиректория
    if [[ "$link" =~ ^- ]]; then
        # Убираем "-"
        prefix=${link:1}
        # Создаем директорию
        mkdir -p "$dir/$prefix"
        # Пропускаем итерацию (не добавляем элемент в массив)
        continue
    fi
    # Добавляем элемент в массив вида ссылка|полный путь к файлу
    links["$link"]="$dir/$prefix/$fname.mp4"
done < $links_file

# Для каждого элемента массива вызываем vsd, который скачивает и mux'ит видео
# Ассоциативный массив перебирается не по порядку, это не баг, так он работает в bash (перебор по хэшу)
for link in "${!links[@]}"; do
    echo "Saving $link to ${links[$link]}..."
    vsd save $link -o ${links[$link]}
    echo "Saved."
done