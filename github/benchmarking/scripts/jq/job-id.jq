[.jobs[] | select(.name == $name) | .databaseId] | if length == 1 then .[0] elif length == 0 then empty else error("Multiple matching jobs") end
