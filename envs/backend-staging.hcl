# terraform init -backend-config=envs/backend-staging.hcl
# The bucket name is rendered by the CI/CD pipeline via Jinja2 before init runs.
# Locally, substitute the prefix manually e.g. "stagingcloudhesive-"
bucket         = "{{ os.environ['CAPITALRX_ENVIRONMENT_PREFIX'] -}}terraform-state.cap-rx.com"
key            = "services/connect/state.tfstate"
region         = "us-east-1"
dynamodb_table = "terraform-state-lock"
encrypt        = true
