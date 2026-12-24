function fish_greeting
    # Graphite OS: the logo is drawn by fastfetch (see ~/.config/fastfetch/config.jsonc).
    command -v fastfetch &> /dev/null && fastfetch --key-padding-left 5
end
