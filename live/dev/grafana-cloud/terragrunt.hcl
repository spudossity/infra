include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "envcommon" {
  path = find_in_parent_folders("_envcommon/grafana-cloud.hcl")
}

inputs = {
  rules_paused = false
}
