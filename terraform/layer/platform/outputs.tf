output "app_hostname" { value = module.appservice.default_hostname }
output "app_id" { value = module.appservice.app_id }
output "app_name" { value = module.appservice.app_name }
output "sql_server_fqdn" { value = module.sql.server_fqdn }
output "sql_database_name" { value = module.sql.database_name }
output "sql_admin_username" { value = "sqladmin" }
output "sql_admin_password" {
  value     = module.sql.admin_password
  sensitive = true
}
output "sql_connection_string" {
  value     = module.sql.connection_string
  sensitive = true
}
