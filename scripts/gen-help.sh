#!/bin/sh
# Generate DM42-compatible .htm help files from .hp42s source comments.
# Usage:
#   gen-help.sh solar/solar.hp42s tenon/tenon.hp42s > help/dm42fnhelp.htm
#   gen-help.sh --merge scripts/dm42help.orig.htm build/build.hp42s ... > help/dm42help.htm
#
# Extracts function documentation from @ comment blocks delimited by
# @ ---- lines. Ignores decorative @ ==== lines and file headers.
#
# DM42 help viewer supports a minimal HTML subset:
#   <h1>-<h4> <p> <b> <i> <code> <pre> <hr> <ul> <li> <table> <tr> <td> <a>

set -e

merge_base=""
if [ "$1" = "--merge" ]; then
    merge_base="$2"
    shift 2
fi

emit_toc_links() {
    first=1
    for src in "$@"; do
        suite=$(basename "$(dirname "$src")")
        if [ "$first" = 1 ]; then
            first=0
        else
            printf ', '
        fi
        printf '<a href="#dm42fn_%s">%s</a>' "$suite" "$suite"
    done
}

emit_body() {
    echo '<h2 id="dm42fn">dm42fn Function Library</h2>'
    for src in "$@"; do
        suite=$(basename "$(dirname "$src")")
        suite_emitted=0
        in_func=0
        func_started=0

        while IFS= read -r line; do
            line=$(printf '%s' "$line" | tr -d '\r')

            case "$line" in
                "@ ="*)
                    ;;
                "@ -"*)
                    if [ "$in_func" = 1 ]; then
                        if [ "$func_started" = 1 ]; then
                            echo "</pre>"
                            func_started=0
                        fi
                        in_func=0
                    else
                        in_func=1
                    fi
                    ;;
                "@ "*)
                    if [ "$in_func" = 1 ]; then
                        text="${line#@ }"
                        if [ "$func_started" = 0 ]; then
                            if [ "$suite_emitted" = 0 ]; then
                                printf '<h3 id="dm42fn_%s">%s</h3>\n' "$suite" "$suite"
                                suite_emitted=1
                            fi
                            echo "<h4>${text}</h4>"
                            echo "<pre>"
                            func_started=1
                        else
                            echo "${text}"
                        fi
                    fi
                    ;;
                "LBL "*)
                    if [ "$func_started" = 1 ]; then
                        echo "</pre>"
                        func_started=0
                    fi
                    in_func=0
                    ;;
            esac
        done < "$src"

        if [ "$func_started" = 1 ]; then
            echo "</pre>"
        fi
        echo '<a href="#Home">Contents</a>'
        echo "<hr>"
    done
}

if [ -n "$merge_base" ]; then
    toc_links=$(emit_toc_links "$@")
    toc_item="			<li><a href=\"#dm42fn\">dm42fn Function Library</a> (${toc_links})</li>"
    body_tmp=$(mktemp)
    trap 'rm -f "$body_tmp"' EXIT
    emit_body "$@" > "$body_tmp"

    awk -v toc_item="$toc_item" -v body_file="$body_tmp" '
        /<h2 id="Home">Contents<\/h2>/ { in_home = 1 }
        in_home && /<ul>/ {
            print
            print toc_item
            in_home = 0
            next
        }
        /<\/body><\/html>/ {
            while ((getline line < body_file) > 0) print line
            close(body_file)
            print "<a href=\"#Top\">Top</a>"
            print
            next
        }
        { print }
    ' "$merge_base"
else
    cat <<'HEADER'
<!DOCTYPE html>
<html lang="en"><head>
<meta http-equiv="content-type" content="text/html; charset=UTF-8">
<title>dm42fn Function Library</title>
</head><body>
<h1 id="Top">dm42fn &mdash; Function Library</h1>
<h2 id="Home">Contents</h2>
<ul>
HEADER
    for src in "$@"; do
        suite=$(basename "$(dirname "$src")")
        printf '<li><a href="#dm42fn_%s">%s</a></li>\n' "$suite" "$suite"
    done
    echo "</ul>"
    echo "<hr>"
    emit_body "$@"
    echo '<a href="#Top">Top</a>'
    echo "</body></html>"
fi
