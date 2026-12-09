# Commit Git con messaggio generato da tgpt
function git-ac
    git add .

    set diff (git diff --cached)
    if test -z "$diff"
        echo "Nessuna modifica da includere nel commit."
        return
    end

    # Genera il messaggio con tgpt
    #set raw (echo $diff | ollama run mistral "Write a concise git commit message in English for this diff:" 2>/dev/null)
    set raw (echo $diff | tgpt "Write a concise git commit message in English for this diff:" )

    # Pulisce l’output: rimuove 'loading', righe vuote, spazi
    set msg (echo $raw | sed 's/.*Loading[[:space:]]*//' | sed 's/^[[:space:]]*//')



    if test $status -ne 0 -o -z "$msg"
        echo "⚠️ Generazione del messaggio non riuscita. Diff:"
        echo
        echo $diff
        echo
        read -P "Scrivi il messaggio del commit: " msg
    end

    while true
        echo
        echo "💡 Messaggio del commit proposto:"
        echo "\"$msg\""
        echo
        read -P "Confermi il commit? [Y/n/e] " choice

        switch (string lower -- $choice)
            case "" "y"
                git commit -m "$msg"
                echo "✅ Commit eseguito."
                break
            case "e"
                set tmp (mktemp)
                echo $msg > $tmp
                git commit --dry-run -m "$msg" > /dev/null 2>&1
                $EDITOR $tmp
                set msg (cat $tmp)
                rm $tmp
                # Torna al ciclo per chiedere di nuovo
            case "n" '*'
                echo "❌ Commit annullato."
                break
        end
    end
end
