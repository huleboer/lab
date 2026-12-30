disable_mlock = true
api_addr      = "http://127.0.0.1:8400"
cluster_addr  = "http://127.0.0.1:8401" # Raft needs it

storage "raft" {
  path    = "data" # a folder that exists
  node_id = "trial"
}

listener "tcp" {
  address         = "127.0.0.1:8400"
  cluster_address = "127.0.0.1:8401"
  tls_disable     = true # or a certificate; only because it listens on 127.0.0.1
}

# OpenBao only: audit devices are in the file, not in the API
# audit "file" "file" {
#   options = { file_path = "audit.log" }
# }
