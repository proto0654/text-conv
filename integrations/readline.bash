# text-conv в readline: правка слова под курсором без буфера обмена.
#
#   Ctrl+Shift+F1  раскладка (ghbdtn -> привет)
#   Ctrl+F1        регистр   (Привет -> пРИВЕТ)
#
# Клавиши приходят как ESC[1;6P и ESC[1;5P (см. `herdr pane send-keys ...`).
# Подключение из ~/.bashrc:
#   [[ -r ~/Work/text-conv/integrations/readline.bash ]] && source ~/Work/text-conv/integrations/readline.bash

_text_conv_bin=${TEXT_CONV_BIN:-text-conv}

if ! command -v "$_text_conv_bin" >/dev/null 2>&1; then
    return 0
fi

# READLINE_POINT считается в символах: в байтовой локали индексы разъедутся.
case ${LC_ALL:-${LC_CTYPE:-$LANG}} in
    *UTF-8*|*utf8*|*UTF8*) ;;
    *) return 0 ;;
esac

_text_conv_buffer() {
    local mode=$1 out rc
    # строка уходит на stdin: без этого text-conv читал бы терминал и висел
    out=$(printf '%s' "$READLINE_LINE" | "$_text_conv_bin" "$mode" --buffer --point "$READLINE_POINT" --switch 2>/dev/null)
    rc=$?
    (( rc == 0 )) || return 0
    READLINE_LINE=$out
    # правка равной длины: курсор остаётся на месте, выделение readline не трогаем
}

bind -m emacs-standard -x '"\e[1;6P": _text_conv_buffer layout'
bind -m emacs-standard -x '"\e[1;5P": _text_conv_buffer case'
