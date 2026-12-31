.jobs[] | select(.databaseId == $id)
| .steps[]
| select(.startedAt != null and .completedAt != null)
| [.name, ((.completedAt | fromdateiso8601) - (.startedAt | fromdateiso8601)), .conclusion]
| @tsv
