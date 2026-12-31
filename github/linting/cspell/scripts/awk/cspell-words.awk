# Extract unknown words from CSpell diagnostic messages.

/Unknown word \(/ {
    word = $0
    sub(/^.*Unknown word \(/, "", word)
    sub(/\).*$/, "", word)

    if (length(word) > 0)
        print word
}
