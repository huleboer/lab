# role_id, data/ in the path, and the rights of the file
exit_after_auth = false

auto_auth {
  method "approle" {
    config = {
      role_id_file_path                   = "role_id"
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
  perms       = "0600"
  contents    = "{{ with secret \"shop/data/app/web\" }}color={{ .Data.data.color }}{{ end }}\n"
}
