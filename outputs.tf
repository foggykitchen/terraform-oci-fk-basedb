output "db_system_id" {
  description = "DB system OCID of this primary or standby."
  value       = local.db_system_id
}

output "database_id" {
  description = "Database OCID of this primary or standby, never the source database for standby."
  value       = local.database_id
}

output "db_home_id" {
  description = "DB Home OCID of this primary or standby."
  value       = data.oci_database_database.this.db_home_id
}

output "private_ips" {
  description = "Private IP addresses of the target DB system nodes; ordering follows the OCI node list."
  value       = data.oci_core_vnic.this[*].private_ip_address
}

output "connection_strings" {
  description = "Connection strings reported for the target database; a standby may have restricted access."
  value       = data.oci_database_database.this.connection_strings
}

output "state" {
  description = "Target database lifecycle state."
  value       = data.oci_database_database.this.state
}

output "pdb_connection_strings" {
  description = "Map of target PDB names to their provider-reported connection_strings lists; empty when no PDBs are returned."
  value = tomap({
    for pdb in data.oci_database_pluggable_databases.this.pluggable_databases : pdb.pdb_name => pdb.connection_strings
  })
}

output "pdb_default_service" {
  description = "Provider-reported pdb_default string of the first target PDB in OCI list order; null when no PDB or connection metadata is returned."
  value       = try(data.oci_database_pluggable_databases.this.pluggable_databases[0].connection_strings[0].pdb_default, null)
}

output "data_guard_association_id" {
  description = "Source-side Data Guard association OCID; null for PRIMARY."
  value       = local.is_primary ? null : oci_database_data_guard_association.this[0].id
}

output "peer_data_guard_association_id" {
  description = "Target-side Data Guard association OCID; null for PRIMARY."
  value       = local.is_primary ? null : oci_database_data_guard_association.this[0].peer_data_guard_association_id
}

output "data_guard_role" {
  description = "Observed role of the standby-side peer. Null when this module does not manage an association."
  value       = local.is_primary ? null : oci_database_data_guard_association.this[0].peer_role
}

output "standby_db_system_id" {
  description = "Association peer_db_system_id for pre-destroy inventory; null for PRIMARY. Verify the current database role before termination."
  value       = local.is_primary ? null : oci_database_data_guard_association.this[0].peer_db_system_id
}

output "standby_region_hint" {
  description = "Caller-supplied region of the standby, not provider-discovered. The caller must match it to oci.target. Null for PRIMARY or when omitted."
  value       = local.is_primary ? null : var.standby_region_hint
}
