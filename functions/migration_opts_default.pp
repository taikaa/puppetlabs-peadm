function peadm::migration_opts_default () {
  {
    # 'config' scope is intentionally left false (see below) - restore
    # activity/orchestrator/rbac via peadm's own separate database restore
    # and secrets copy instead, which 'config' scope would otherwise
    # duplicate.
    'activity'     => true,
    'ca'           => true,
    # peadm's own transform_classification_groups merge is used instead of
    # 'config' scope's built-in classifier certname substitution.
    # pe-backup-tools' update_pe_classification only rewrites specific
    # params on 'PE Master'/'PE Infrastructure Agent'/'PE Agent', and its
    # replica-array cleanup looks for a group literally named
    # 'PE HA Master' (class puppet_enterprise::profile::database, param
    # replica_hostnames) - peadm creates 'PE HA Replica' instead (class
    # puppet_enterprise::profile::primary_master_replica), so that specific
    # substitution never fires for peadm-managed clusters. Everything else
    # on every other node group would come through as a raw, unmerged copy
    # of the old backup's classifier data, unlike peadm's own transform,
    # which explicitly replaces the "PE Infrastructure" subtree with the
    # new primary's own captured classification.
    'classifier'   => true,
    # Restore the PE codedir (all deployed environments, not just PE's own
    # `enterprise` environment) so a migrated primary has working code in
    # every environment immediately, without depending on Code Manager/r10k
    # completing a fresh deploy before the first agent run.
    'code'         => true,
    # Left false: 'config' scope's file restore would be a literal, raw copy
    # of the old primary's /etc/puppetlabs, /opt/puppetlabs, pe.conf,
    # user_data.conf, and activity/classifier/orchestrator/rbac databases -
    # certname-migrated only for the narrow set of node groups/params noted
    # above, and it excludes the rbac/orchestrator secrets directories
    # entirely (those still need peadm's own separate secrets-copy steps,
    # which are gated on the 'rbac'/'orchestrator' keys below, not 'config').
    'config'       => false,
    'orchestrator' => true,
    # puppetdb scope's own database restore is peadm's own remote-host-aware
    # pg_restore (see restore.pp), not puppet-backup's built-in restore_database
    # (which is Unix-socket/local-only and cannot target a separate XL
    # primary_postgresql_host/replica_postgresql_host). Keep this true.
    'puppetdb'     => true,
    'rbac'         => true,
  }
}
