bucket                      = "tofu-state"
region                      = "eu-north-1"
use_lockfile                = true
use_path_style              = true
skip_credentials_validation = true
skip_requesting_account_id  = true
skip_metadata_api_check     = true
endpoints                   = { s3 = "http://localhost:4566" }
