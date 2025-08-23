yq -r '.. | select(type=="object" and has("$ref")) | .["$ref"]' "$1" \
| awk '!/^[[:space:]]*#/{ sub(/#.*/, ""); print }' | sort -u
