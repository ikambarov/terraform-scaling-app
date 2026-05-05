resource "terraform_data" "bootstrap_dependencies" {
  input = var.bootstrap_dependency_ids
}

resource "terraform_data" "rds_dependencies" {
  input = var.rds_dependency_ids
}
