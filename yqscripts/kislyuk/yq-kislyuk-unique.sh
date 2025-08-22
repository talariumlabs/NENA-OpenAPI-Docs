# all unique targets
yq -r '.. | select(type=="object" and has("$ref")) | .["$ref"]' $1 | sort -u
