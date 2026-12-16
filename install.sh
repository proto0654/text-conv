#!/usr/bin/env bash
# Установка text-conv в ~/.local/bin (или в каталог из первого аргумента).
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
target=${1:-$HOME/.local/bin}

for dep in python3 wtype wl-copy wl-paste; do
  command -v "$dep" >/dev/null || {
    echo "Не хватает: $dep" >&2
    echo "Arch: sudo pacman -S --needed python wtype wl-clipboard" >&2
    exit 1
  }
done

mkdir -p "$target"
install -m 755 "$here/text-conv" "$target/text-conv"
install -m 755 "$here/integrations/text-conv-pane" "$target/text-conv-pane"
echo "Установлено: $target/text-conv, $target/text-conv-pane"

case ":$PATH:" in
  *":$target:"*) ;;
  *) echo "Внимание: $target нет в PATH — используйте полный путь в биндингах." ;;
esac

cat <<EOF

Добавьте в ~/.config/hypr/bindings.lua (Shift — при отпускании, Ctrl — при
нажатии; для обеих комбинаций действуют точные модификаторы):

  o.bind("SHIFT + PAUSE", "Сменить раскладку выделенного", "$target/text-conv layout", { release = true })
  o.bind("SHIFT + BREAK", "Сменить раскладку выделенного", "$target/text-conv layout", { release = true })
  o.bind("CTRL + code:127", "Инвертировать регистр выделенного", "$target/text-conv case")
  o.bind("CTRL + code:419", "Инвертировать регистр выделенного", "$target/text-conv case")
  o.bind("CTRL + SHIFT + F1", "Сменить раскладку всего ввода (TUI herdr)", "$target/text-conv-pane")

В терминале эти биндинги не работают (выделение там не редактируется). Для TUI:

  bash:   source $here/integrations/readline.bash   (добавить в ~/.bashrc)
          Ctrl+F2 — раскладка слова под курсором, Ctrl+F1 — регистр
  Hermes: git apply $here/integrations/hermes-tui-keys.patch
          в ~/.hermes/hermes-agent, затем перезапустить CLI

Затем: hyprctl reload && hyprctl configerrors
EOF
