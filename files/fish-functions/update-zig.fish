function update-zig
    echo "🔍 Recupero ultima versione stabile di Zig..."
    set url (curl -s https://ziglang.org/download/index.json \
        | grep -oE 'https://[^"]*x86_64-linux-[0-9]+\.[0-9]+\.[0-9]+\.tar\.xz' \
        | head -n 1)

    if test -z "$url"
        echo "❌ Impossibile trovare una versione stabile."
        return 1
    end

    set filename (basename $url)
    echo "⬇️  Scarico $filename..."
    wget -q $url

    echo "📦 Estrazione archivio..."
    tar xf $filename

    set folder (string replace -r '\.tar\.xz$' '' $filename)
    echo "📂 Installo in /opt/zig..."
    sudo rm -rf /opt/zig
    sudo mv $folder /opt/zig

    if test -e /usr/local/bin/zig
        sudo rm /usr/local/bin/zig
    end
    sudo ln -s /opt/zig/zig /usr/local/bin/zig

    echo "✅ Zig aggiornato alla versione stabile:"
    zig version
end
