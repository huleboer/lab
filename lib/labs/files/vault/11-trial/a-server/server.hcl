# Somebody wrote this in a hurry. It doesn't start.
disable_mlock = true
api_addr      = "http://127.0.0.1:8400"

storage "raft" {
  path    = "/srv/trial-data"
  node_id = "trial"
}

listener "tcp" {
  address         = "127.0.0.1:8400"
  cluster_address = "127.0.0.1:8401"
}
