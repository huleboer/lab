auto_auth {
  method "approle" {
    config = {
      role_id_file_path                   = "role_id"
      secret_id_file_path                 = "secret_id"
      remove_secret_id_file_after_reading = false # true is the default, and better: then nothing is left lying about
    }
  }

  sink "file" {
    config = {
      path = "token"
      mode = 0600
    }
  }
}

template_config {
  static_secret_render_interval = "10s"
}

template {
  destination = "app.env"
  perms       = "0600"
  command     = "date '+%T reloaded' >> reload.log" # in real life: systemctl reload app
  contents    = <<EOT
{{ with secret "secret/data/app/config" -}}
user={{ .Data.data.user }}
password={{ .Data.data.password }}
{{ end -}}
EOT
}
