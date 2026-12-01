# Select an AWS SSO profile and export it as AWS_PROFILE (see scripts/aws-sso).
aws-sso() {
  local profile
  profile="$(command aws-sso "$@")" || return
  export AWS_PROFILE="$profile"
  echo "AWS_PROFILE=$AWS_PROFILE"
}
