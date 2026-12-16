#!/usr/bin/env bash
# --print-query: Enter on a typed name with no match still returns it (last line).
out=$(cat ~/.tmux-cht-languages ~/.tmux-cht-command | fzf --print-query)
[[ $? -eq 130 ]] && exit 0
selected=$(tail -n1 <<<"$out")
if [[ -z $selected ]]; then
  exit 0
fi

# Unknown entries are remembered as commands; move them to ~/.tmux-cht-languages by hand if needed.
if ! grep -qsxF "$selected" ~/.tmux-cht-languages ~/.tmux-cht-command; then
  echo "$selected" >>~/.tmux-cht-command
fi

read -rp "Enter Query: " query

if grep -qsxF "$selected" ~/.tmux-cht-languages; then
  query=$(echo "$query" | tr ' ' '+')
  tmux neww bash -c "echo \"curl cht.sh/$selected/$query/\" & curl cht.sh/$selected/$query | less -r"
else
  tmux neww bash -c "curl -s cht.sh/$selected~$query | less -r"
fi
