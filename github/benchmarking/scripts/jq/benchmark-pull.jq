# Preserve fractional seconds; only count digest confirmation after final attempt.
def epoch: capture("^(?<base>[0-9T:-]+)(?<frac>\\.[0-9]+)?Z") | ((.base + "Z") | fromdateiso8601) + ((.frac // "0") | tonumber);
def elapsed($a; $b): if $a == null or $b == null then "N/A" else (($b - $a)*1000 | round)/1000 end;
split("\n") | map(select(length > 0) | split("\t") | {kind: .[0], image: .[1], time: (.[2] | epoch)}) as $events
| [$events[] | select(.kind == "attempt")] as $attempts
| if ([$attempts[].image] | unique | length) > 1 then error("Multiple pull images") else . end
| ($attempts[-1].time // null) as $last
| ([$events[] | select(.kind == "digest" and .image == $attempts[-1].image and .time >= $last)] | first | .time) as $end
| ["Pull attempts", ($attempts | length)],
  ["Pull retries", ([0, ($attempts | length)-1] | max)],
  ["Successful pull duration (s)", elapsed($last; $end)],
  ["Total pull overhead (s)", elapsed($attempts[0].time; $end)],
  ["Retry overhead (s)", elapsed($attempts[0].time; $last)]
| @tsv
