# Load shared API keys from ~/.config/api_keys.env
if test -f "$HOME/.config/api_keys.env"
    for line in (string match -rv '^\s*(#|$)' < "$HOME/.config/api_keys.env")
        set -l clean (string replace -r '^\s*export\s+' '' -- "$line")
        set -l kv (string split -m 1 '=' -- "$clean")
        if test (count $kv) -eq 2
            set -l key (string trim -- "$kv[1]")
            set -l val (string trim -- "$kv[2]")
            set val (string trim -c '"' -- "$val")
            set val (string trim -c "'" -- "$val")
            if test -n "$key"
                # @fish-lsp-disable-next-line 3003
                set -gx $key "$val"
            end
        end
    end
end
