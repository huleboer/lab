# source this:  . ~/opentofu/11-trial/env.sh
export AWS_ENDPOINT_URL=http://localhost:4566 AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=eu-north-1
export AWS_PAGER="" TF_PLUGIN_CACHE_DIR=$HOME/.cache/tofu-plugins
mkdir -p "$TF_PLUGIN_CACHE_DIR"
