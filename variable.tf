variable "envs" {
  description = "Map of environment names to settings. Provided in envs.tfvars"
  type = map(any)
  default = {}
}
