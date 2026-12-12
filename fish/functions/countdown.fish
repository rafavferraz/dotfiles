function countdown --description "Big coloured countdown: countdown 19:46 | 25m | 1h30m | \"2026-12-25 00:00\" [label]"
    if test (count $argv) -lt 1; or contains -- $argv[1] -h --help
        echo "usage: countdown <when> [label]"
        echo "  countdown 19:46                       today at 19:46 (tomorrow if already past)"
        echo "  countdown 25m | 90s | 1h30m           a duration from now"
        echo "  countdown \"2026-12-25 00:00\" Xmas     a date and time (local, or add +HHMM/-HHMM)"
        return 1
    end

    set -l when $argv[1]
    set -l now (date +%s)
    set -l target

    if string match -qr '^\d{1,2}:\d{2}$' -- $when
        set target (date -j -f "%H:%M:%S" "$when:00" +%s 2>/dev/null)
        and test $target -le $now; and set target (math $target + 86400)
    else if string match -qr '^(\d+h)?(\d+m)?(\d+s)?$' -- $when; and test -n "$when"
        set -l h (string match -r '(\d+)h' -- $when)[2]
        set -l m (string match -r '(\d+)m' -- $when)[2]
        set -l s (string match -r '(\d+)s' -- $when)[2]
        set target (math "$now + 0$h * 3600 + 0$m * 60 + 0$s")
    else
        set target (date -j -f "%Y-%m-%d %H:%M:%S %z" "$(string replace -r '^(\S+ \d{1,2}:\d{2})' '$1:00' -- $when)" +%s 2>/dev/null)
        or set target (date -j -f "%Y-%m-%d %H:%M:%S" "$when:00" +%s 2>/dev/null)
    end

    if test -z "$target"
        echo "countdown: couldn't understand '$when' (try 19:46, 25m or \"2026-12-25 00:00\")" >&2
        return 1
    end

    set -l label (date -r $target "+%a %b %d, %H:%M")
    test (count $argv) -ge 2; and set label "$argv[2..] · $label"

    # 5-row block font: glyphs for 0-9, then ":" at index 11
    set -l r1 "█████" "   ██" "█████" "█████" "██ ██" "█████" "█████" "█████" "█████" "█████" "   "
    set -l r2 "██ ██" "   ██" "   ██" "   ██" "██ ██" "██   " "██   " "   ██" "██ ██" "██ ██" " █ "
    set -l r3 "██ ██" "   ██" "█████" "█████" "█████" "█████" "█████" "   ██" "█████" "█████" "   "
    set -l r4 "██ ██" "   ██" "██   " "   ██" "   ██" "   ██" "██ ██" "   ██" "██ ██" "   ██" " █ "
    set -l r5 "█████" "   ██" "█████" "█████" "   ██" "█████" "█████" "   ██" "█████" "█████" "   "

    # restore the terminal on Ctrl+C (fish then cancels the function)
    function __countdown_restore --on-signal INT
        printf "\e[0m\e[?25h\e[?1049l"
        functions -e __countdown_restore
    end

    printf "\e[?1049h\e[?25l" # alternate screen, hide cursor

    while true
        set -l left (math "$target - $(date +%s)")
        test $left -le 0; and break

        set -l text (printf "%02d:%02d:%02d" (math -s0 "$left / 3600") (math -s0 "($left % 3600) / 60") (math "$left % 60"))

        # cyan > 1h, green > 10m, yellow > 1m, red in the last minute
        set -l c "\e[1;36m"
        test $left -le 3600; and set c "\e[1;32m"
        test $left -le 600; and set c "\e[1;33m"
        test $left -le 60; and set c "\e[1;31m"

        set -l chars (string split "" $text)
        set -l width (math (count $chars) "*" 6 - (count (string match ":" $chars)) "*" 2)
        set -l pad (string repeat -n (math -s0 "max(0, ($(tput cols) - $width) / 2)") " ")
        set -l top (math -s0 "max(1, ($(tput lines) - 9) / 2)")

        printf "\e[2J\e[%d;1H" $top
        printf "%s\e[2;35m⏳  %s\e[0m\n\n" $pad $label
        for row in r1 r2 r3 r4 r5
            set -l glyphs $$row
            set -l line ""
            for ch in $chars
                set -l i 11
                test "$ch" != ":"; and set i (math $ch + 1)
                set line "$line$glyphs[$i] "
            end
            printf "%s$c%s\e[0m\n" $pad $line
        end
        printf "\n%s\e[2mCtrl+C to quit\e[0m" $pad
        sleep 1
    end

    printf "\e[0m\e[?25h\e[?1049l"
    functions -e __countdown_restore
    printf "\n  \e[1;35m🎉  Time's up!  %s\e[0m\n\n" $label
    osascript -e "display notification \"$label\" with title \"Time's up!\" sound name \"Glass\""
end
