function update-zig
    echo "🔍 Checking for the latest stable Zig release..."
    set url (curl -s https://ziglang.org/download/index.json \
        | grep -oE 'https://[^"]*x86_64-linux-[0-9]+\.[0-9]+\.[0-9]+\.tar\.xz' \
        | head -n 1)

    if test -z "$url"
        echo "❌ Could not find a stable release."
        return 1
    end

    set filename (basename $url)
    echo "⬇️  Downloading $filename..."
    wget -q $url

    echo "📦 Extracting the archive..."
    tar xf $filename

    set folder (string replace -r '\.tar\.xz$' '' $filename)
    echo "📂 Installing in /opt/zig..."
    sudo rm -rf /opt/zig
    sudo mv $folder /opt/zig

    if test -e /usr/local/bin/zig
        sudo rm /usr/local/bin/zig
    end
    sudo ln -s /opt/zig/zig /usr/local/bin/zig

    echo "✅ Installed Zig version:"
    zig version
end
