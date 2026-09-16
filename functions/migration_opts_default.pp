function peadm::migration_opts_default () {
  {
    # activity/classifier/orchestrator/rbac databases are covered by the
    # 'config' scope restore below (puppet-backup's own bundled DB restore),
    # and its built-in certname migration (triggered whenever the restore
    # certname differs from the backup certname) rewrites puppet.conf,
    # pe.conf, user_data.conf, and the classifier's PE Master/PE Infrastructure
    # Agent/PE Agent node groups for the new primary - more thorough than
    # peadm's own transform_classification_groups subtree swap, and it
    # preserves unrelated puppet.conf [main] settings (e.g. strict_variables,
    # include_legacy_facts) instead of overwriting the file. Leaving these
    # false here skips peadm's own redundant/narrower classifier merge task
    # and activity/orchestrator/rbac pg_restore for a migration, mirroring
    # the same pattern recovery_opts_default() already uses.
    'activity'     => false,
    'ca'           => true,
    'classifier'   => false,
    # Restore the PE codedir (all deployed environments, not just PE's own
    # `enterprise` environment) so a migrated primary has working code in
    # every environment immediately, without depending on Code Manager/r10k
    # completing a fresh deploy before the first agent run.
    'code'         => true,
    # Config scope backs up/restores puppet.conf, pe.conf, user_data.conf, and
    # the activity/classifier/orchestrator/rbac databases. See above for why
    # this is now enabled for migrations.
    'config'       => true,
    'orchestrator' => false,
    # puppetdb scope's own database restore is peadm's own remote-host-aware
    # pg_restore (see restore.pp), not puppet-backup's built-in restore_database
    # (which is Unix-socket/local-only and cannot target a separate XL
    # primary_postgresql_host/replica_postgresql_host). Keep this true.
    'puppetdb'     => true,
    'rbac'         => false,
  }
}
