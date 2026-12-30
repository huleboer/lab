# The agent runs, but out.env never comes.
exit_after_auth = false

auto_auth {
  method "approle" {
    config = {
      role_id_file_path                   = "roleid"
      secret_id_file_path                 = "secret_id"
      remove_secret_id_file_after_reading = false
    }
  }
}

template_config {
  static_secret_render_interval = "5s"
}

template {
  destination = "out.env"
  contents    = "{{ with secret \"shop/app/web\" }}color={{ .Data.data.color }}{{ end }}\n"
}
