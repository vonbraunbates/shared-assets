BEGIN { FS = "\t" }
tolower($2) ~ /megalinter/ && $2 ~ /^Pull / {
    if ($3 ~ /##\[command\].*docker pull /)
        printf "attempt\t%s\t%s\n", $2, $3
    else if ($3 ~ /Digest: sha256:/)
        printf "digest\t%s\t%s\n", $2, $3
}
