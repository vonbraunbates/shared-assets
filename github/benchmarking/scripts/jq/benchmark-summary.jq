def duration:
    if .startedAt and .completedAt then
        (.completedAt | fromdateiso8601) - (.startedAt | fromdateiso8601)
    else "N/A" end;

.jobs[] | select(.databaseId == $id)
| ["Job", .name],
  ["Conclusion", (.conclusion // "N/A")],
  ["Total job duration (s)", duration],
  ["Container preparation (s)",
    ([.steps[] | select(.name | test("pull down action image|build container for action"; "i")) | duration]
     | if length > 0 and all(.[]; type == "number") then add else "N/A" end)],
  ["MegaLinter duration (s)", ([.steps[] | select(.name == "MegaLinter") | duration] | first // "N/A")]
| @tsv
