# Fill in what is missing (module 7). Start it in this folder: vault agent -config=agent.hcl
vault {
  # where is Vault? Leave this out, and the agent uses VAULT_ADDR and VAULT_CACERT
}

auto_auth {
  method "approle" {
    config = {
      # role_id_file_path, secret_id_file_path, remove_secret_id_file_after_reading
    }
  }

  # sink "file": keep the token in ./token, only for you
}

template_config {
  static_secret_render_interval = "10s" # how often a kv secret is read again; the default is 5 minutes
}

# template: secret/app/config to ./app.env, as user=... and password=...
