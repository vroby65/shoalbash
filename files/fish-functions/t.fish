# Generate and run Python scripts with Ollama.
function t
  argparse -n t 'y' -- $argv
  or return 1

  set -l auto_yes 0
  if set -q _flag_y
    set auto_yes 1
  end

  set -l base_prompt "Return only Python code in a single triple-backtick code block labeled python. Prefer subprocess. Include no comments, explanations, or text outside the block. The task follows."
  set -l prompt (string join " " $argv)

  if test -z "$prompt"
    echo -e "\033[1;31m[!] Missing prompt\033[0m"
    return 1
  end

  set -l full_prompt "$base_prompt $prompt"
  set -l ollama_args run qwen3-coder-next:cloud --nowordwrap
  set -l temp_root /tmp
  if set -q TMPDIR; and test -n "$TMPDIR"
    set temp_root "$TMPDIR"
  end
  set -l response_file (mktemp "$temp_root/ai_response_XXXX.txt")
  if test $auto_yes -eq 1
    set -a ollama_args --hidethinking
  end

  if test $auto_yes -eq 1
    echo "$full_prompt" | ollama $ollama_args > "$response_file"
  else
    echo "$full_prompt" | ollama $ollama_args | tee "$response_file"
  end
  echo -e "\n"

  set -l tmpfile (mktemp "$PWD/ai_script_XXXX.py")

  perl -pe 's/\e\[[0-9;?]*[ -\/]*[@-~]//g' "$response_file" | awk '
    BEGIN { in_code=0 }
    /^[[:space:]]*```/ {
      if (in_code == 0) { in_code=1; next }
      else { exit }
    }
    in_code { print }
  ' | sed '/^[[:space:]]*$/d' > "$tmpfile"

  rm -f "$response_file"

  # Provide a fallback for LOCALAPPDATA on Linux.
  sed -i "s/os.getenv('LOCALAPPDATA')/os.getenv('LOCALAPPDATA') or os.path.expanduser('~\/.config')/g" "$tmpfile"

  while true
    set -l choice
    if test $auto_yes -eq 1
      set choice "y"
    else
      read --prompt-str "Run the script? [Y/n/e] " choice
      if test -z "$choice"
        set choice "y"
      end
    end

    switch $choice
      case Y y
        echo -e "\033[1;34m🚀 Running the script...\033[0m"
        chmod +x "$tmpfile"
        runpy "$tmpfile"
        echo -e "\033[1;32m✅ Script finished.\033[0m"

        if test $auto_yes -eq 1
          rm -f "$tmpfile"
        else
          echo -e "File: \033[1;33m$tmpfile\033[0m"

          # Ask whether to save the script.
          read -l --prompt-str "Save the script? [y/N] " save_choice
          if test "$save_choice" = "y"
            read -l --prompt-str "Destination directory (default ./): " save_path
            if test -z "$save_path"
              set save_path $PWD
            end
            set save_path (string replace -r '^~' $HOME -- "$save_path")
            read -l --prompt-str "Filename (default ai_saved.py): " save_name
            if test -z "$save_name"
              set save_name "ai_saved.py"
            end
            set dest "$save_path/$save_name"
            cp "$tmpfile" "$dest"
            echo -e "\033[1;32m💾 Saved to $dest\033[0m"
          end
        end
        break

      case N n
        echo "Canceled."
        break

      case E e
        set -l editor $EDITOR
        if test -z "$editor"
          set editor micro
        end
        $editor "$tmpfile"

      case '*'
        echo "Invalid choice."
    end
  end
end
