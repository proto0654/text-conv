# text-conv в readline: правка слова под курсором без буфера обмена.
#
#   Ctrl+F2        раскладка слова под курсором (ghbdtn -> привет)
#   Ctrl+F1        регистр слова под курсором   (Привет -> пРИВЕТ)
#   Ctrl+F3        раскладка ВСЕЙ строки ввода (--all; её жмёт herdr-хоткей)
#
# Клавиши приходят как ESC[1;5Q, ESC[1;5P и ESC[1;5R (см. `herdr pane send-keys ...`).
# Shift+F1 не используем: терминалы превращают Shift+F-клавиши в F13–F24,
# а herdr держит F13 за переключение воркспейса.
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

_text_conv_all() {
    local mode=$1 out rc
    out=$(printf '%s' "$READLINE_LINE" | "$_text_conv_bin" "$mode" --buffer --point "$READLINE_POINT" --all --switch 2>/dev/null)
    rc=$?
    (( rc == 0 )) || return 0
    READLINE_LINE=$out
}

bind -m emacs-standard -x '"\e[1;5Q": _text_conv_buffer layout'
bind -m emacs-standard -x '"\e[1;5P": _text_conv_buffer case'
# herdr pane send-keys ctrl+f3 присылает \e[13;5~ (проверено cat -v в панели)
bind -m emacs-standard -x '"\e[13;5~": _text_conv_all layout'
