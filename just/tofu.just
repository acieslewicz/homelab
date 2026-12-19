[private]
default:
    @just --list tofu

[doc("Initialize OpenTofu backend and providers")]
[working-directory('../opentofu')]
init *args:
    bws run -- 'TF_VAR_s3_endpoint="$s3_endpoint" TF_VAR_bws_access_token="$BWS_ACCESS_TOKEN" tofu init {{args}}'

[doc("Preview OpenTofu infrastructure changes")]
[working-directory('../opentofu')]
plan *args:
    bws run -- 'TF_VAR_s3_endpoint="$s3_endpoint" TF_VAR_bws_access_token="$BWS_ACCESS_TOKEN" tofu plan {{args}}'

[doc("Apply OpenTofu infrastructure changes")]
[working-directory('../opentofu')]
apply *args:
    bws run -- 'TF_VAR_s3_endpoint="$s3_endpoint" TF_VAR_bws_access_token="$BWS_ACCESS_TOKEN" tofu apply {{args}}'

[doc("Destroy OpenTofu-managed infrastructure")]
[working-directory('../opentofu')]
destroy *args:
    bws run -- 'TF_VAR_s3_endpoint="$s3_endpoint" TF_VAR_bws_access_token="$BWS_ACCESS_TOKEN" tofu destroy {{args}}'

[doc("Read OpenTofu outputs")]
[working-directory('../opentofu')]
output *args:
    @bws run -- 'TF_VAR_s3_endpoint="$s3_endpoint" TF_VAR_bws_access_token="$BWS_ACCESS_TOKEN" tofu output {{args}}'

[doc("Format OpenTofu files")]
[working-directory('../opentofu')]
fmt *args:
    tofu fmt {{args}}

[doc("Validate OpenTofu configuration")]
[working-directory('../opentofu')]
validate:
    tofu validate
