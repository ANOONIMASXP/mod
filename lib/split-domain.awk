# 拆分归一化 domain.txt：||d^ -> ad；@@||[*.]d^[$…] -> white
function valid(d,   arr, n, i, lab, alldig) {
	if (length(d) > 253) return 0
	if (d ~ /[^a-z0-9.-]/) return 0
	if (d ~ /^\./ || d ~ /\.$/ || d ~ /\.\./) return 0
	n = split(d, arr, ".")
	if (n < 2) return 0
	alldig = 1
	for (i = 1; i <= n; i++) {
		lab = arr[i]
		if (length(lab) < 1 || length(lab) > 63) return 0
		if (lab ~ /^-/ || lab ~ /-$/) return 0
		if (lab !~ /^[0-9]+$/) alldig = 0
	}
	if (alldig) return 0
	return 1
}
BEGIN { bom = sprintf("%c%c%c", 239, 187, 191) }
{
	line = $0
	if (substr(line, 1, 3) == bom) line = substr(line, 4)
	gsub(/\r/, "", line)
	sub(/^[ \t]+/, "", line)
	sub(/[ \t]+$/, "", line)
	if (line == "") next
	c = substr(line, 1, 1)
	if (c == "!" || c == "#") next
	if (line ~ /^\[[^][]*\]$/) next
	if (substr(line, 1, 2) == "@@") {
		if (line !~ /^@@\|\|(\*\.)?[^|@]+\^(\$[^$]*)?$/) { print line > WBAD; next }
		d = line
		sub(/^@@\|\|/, "", d)
		sub(/^\*\./, "", d)
		sub(/\^.*$/, "", d)
		d = tolower(d)
		if (!valid(d)) { print line > WBAD; next }
		print d > WH
		next
	}
	if (line !~ /^\|\|[^|]+\^$/) { print line > BAD; next }
	d = line
	sub(/^\|\|/, "", d)
	sub(/\^$/, "", d)
	d = tolower(d)
	if (!valid(d)) { print line > BAD; next }
	print d > AD
}
