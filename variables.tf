variable "automanage_configurations" {
  description = <<EOT
Map of automanage_configurations, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - automation_account_enabled
    - boot_diagnostics_enabled
    - defender_for_cloud_enabled
    - guest_configuration_enabled
    - log_analytics_enabled
    - status_change_alert_enabled
    - tags
    - antimalware (block):
        - exclusions (optional, block):
            - extensions (optional)
            - paths (optional)
            - processes (optional)
        - real_time_protection_enabled (optional)
        - scheduled_scan_day (optional)
        - scheduled_scan_enabled (optional)
        - scheduled_scan_time_in_minutes (optional)
        - scheduled_scan_type (optional)
    - azure_security_baseline (block):
        - assignment_type (optional)
    - backup (block):
        - instant_rp_retention_range_in_days (optional)
        - policy_name (optional)
        - retention_policy (optional, block):
            - daily_schedule (optional, block):
                - retention_duration (optional, block):
                    - count (optional)
                    - duration_type (optional)
                - retention_times (optional)
            - retention_policy_type (optional)
            - weekly_schedule (optional, block):
                - retention_duration (optional, block):
                    - count (optional)
                    - duration_type (optional)
                - retention_times (optional)
        - schedule_policy (optional, block):
            - schedule_policy_type (optional)
            - schedule_run_days (optional)
            - schedule_run_frequency (optional)
            - schedule_run_times (optional)
        - time_zone (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                    = string
    name                        = string
    resource_group_name         = string
    automation_account_enabled  = optional(bool)
    boot_diagnostics_enabled    = optional(bool)
    defender_for_cloud_enabled  = optional(bool)
    guest_configuration_enabled = optional(bool)
    log_analytics_enabled       = optional(bool)
    status_change_alert_enabled = optional(bool)
    tags                        = optional(map(string))
    antimalware = optional(object({
      exclusions = optional(object({
        extensions = optional(string)
        paths      = optional(string)
        processes  = optional(string)
      }))
      real_time_protection_enabled   = optional(bool)
      scheduled_scan_day             = optional(number)
      scheduled_scan_enabled         = optional(bool)
      scheduled_scan_time_in_minutes = optional(number)
      scheduled_scan_type            = optional(string)
    }))
    azure_security_baseline = optional(object({
      assignment_type = optional(string)
    }))
    backup = optional(object({
      instant_rp_retention_range_in_days = optional(number)
      policy_name                        = optional(string)
      retention_policy = optional(object({
        daily_schedule = optional(object({
          retention_duration = optional(object({
            count         = optional(number)
            duration_type = optional(string)
          }))
          retention_times = optional(list(string))
        }))
        retention_policy_type = optional(string)
        weekly_schedule = optional(object({
          retention_duration = optional(object({
            count         = optional(number)
            duration_type = optional(string)
          }))
          retention_times = optional(list(string))
        }))
      }))
      schedule_policy = optional(object({
        schedule_policy_type   = optional(string)
        schedule_run_days      = optional(list(string))
        schedule_run_frequency = optional(string)
        schedule_run_times     = optional(list(string))
      }))
      time_zone = optional(string)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.antimalware == null || (v.antimalware.scheduled_scan_type == null || (contains(["Quick", "Full"], v.antimalware.scheduled_scan_type)))
      )
    ])
    error_message = "must be one of: Quick, Full"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.antimalware == null || (v.antimalware.scheduled_scan_day == null || (contains([0, 1, 2, 3, 4, 5, 6, 7, 8], v.antimalware.scheduled_scan_day)))
      )
    ])
    error_message = "must be one of: 0, 1, 2, 3, 4, 5, 6, 7, 8"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.antimalware == null || (v.antimalware.scheduled_scan_time_in_minutes == null || (v.antimalware.scheduled_scan_time_in_minutes >= 0 && v.antimalware.scheduled_scan_time_in_minutes <= 1439))
      )
    ])
    error_message = "must be between 0 and 1439"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.azure_security_baseline == null || (v.azure_security_baseline.assignment_type == null || (contains(["ApplyAndAutoCorrect", "ApplyAndMonitor", "Audit", "DeployAndAutoCorrect"], v.azure_security_baseline.assignment_type)))
      )
    ])
    error_message = "must be one of: ApplyAndAutoCorrect, ApplyAndMonitor, Audit, DeployAndAutoCorrect"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.policy_name == null || (can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{2,149}$", v.backup.policy_name))))
      )
    ])
    error_message = "Policy name must be 3 - 150 characters long, begin with an alphanumeric character, and only contain alphanumeric characters and hyphens."
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.instant_rp_retention_range_in_days == null || (v.backup.instant_rp_retention_range_in_days >= 1 && v.backup.instant_rp_retention_range_in_days <= 5))
      )
    ])
    error_message = "must be between 1 and 5"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.schedule_policy == null || (v.backup.schedule_policy.schedule_run_frequency == null || (contains(["Daily", "Weekly"], v.backup.schedule_policy.schedule_run_frequency))))
      )
    ])
    error_message = "must be one of: Daily, Weekly"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.schedule_policy == null || (v.backup.schedule_policy.schedule_run_times == null || (alltrue([for x in v.backup.schedule_policy.schedule_run_times : can(regex("^([01][0-9]|[2][0-3]):([03][0])$", x))]))))
      )
    ])
    error_message = "Time of day must match the format HH:mm where HH is 00-23 and mm is 00 or 30"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.schedule_policy == null || (v.backup.schedule_policy.schedule_run_days == null || (alltrue([for x in v.backup.schedule_policy.schedule_run_days : contains(["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"], x)]))))
      )
    ])
    error_message = "must be one of: Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.schedule_policy == null || (v.backup.schedule_policy.schedule_policy_type == null || (contains(["SimpleSchedulePolicy"], v.backup.schedule_policy.schedule_policy_type))))
      )
    ])
    error_message = "must be one of: SimpleSchedulePolicy"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.retention_policy == null || (v.backup.retention_policy.retention_policy_type == null || (contains(["LongTermRetentionPolicy"], v.backup.retention_policy.retention_policy_type))))
      )
    ])
    error_message = "must be one of: LongTermRetentionPolicy"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.retention_policy == null || (v.backup.retention_policy.daily_schedule == null || (v.backup.retention_policy.daily_schedule.retention_times == null || (alltrue([for x in v.backup.retention_policy.daily_schedule.retention_times : can(regex("^([01][0-9]|[2][0-3]):([03][0])$", x))])))))
      )
    ])
    error_message = "Time of day must match the format HH:mm where HH is 00-23 and mm is 00 or 30"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.retention_policy == null || (v.backup.retention_policy.daily_schedule == null || (v.backup.retention_policy.daily_schedule.retention_duration == null || (v.backup.retention_policy.daily_schedule.retention_duration.count == null || (v.backup.retention_policy.daily_schedule.retention_duration.count >= 7 && v.backup.retention_policy.daily_schedule.retention_duration.count <= 9999)))))
      )
    ])
    error_message = "must be between 7 and 9999"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.retention_policy == null || (v.backup.retention_policy.daily_schedule == null || (v.backup.retention_policy.daily_schedule.retention_duration == null || (v.backup.retention_policy.daily_schedule.retention_duration.duration_type == null || (contains(["Days"], v.backup.retention_policy.daily_schedule.retention_duration.duration_type))))))
      )
    ])
    error_message = "must be one of: Days"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.retention_policy == null || (v.backup.retention_policy.weekly_schedule == null || (v.backup.retention_policy.weekly_schedule.retention_times == null || (alltrue([for x in v.backup.retention_policy.weekly_schedule.retention_times : can(regex("^([01][0-9]|[2][0-3]):([03][0])$", x))])))))
      )
    ])
    error_message = "Time of day must match the format HH:mm where HH is 00-23 and mm is 00 or 30"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.retention_policy == null || (v.backup.retention_policy.weekly_schedule == null || (v.backup.retention_policy.weekly_schedule.retention_duration == null || (v.backup.retention_policy.weekly_schedule.retention_duration.count == null || (v.backup.retention_policy.weekly_schedule.retention_duration.count >= 1 && v.backup.retention_policy.weekly_schedule.retention_duration.count <= 5163)))))
      )
    ])
    error_message = "must be between 1 and 5163"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.backup == null || (v.backup.retention_policy == null || (v.backup.retention_policy.weekly_schedule == null || (v.backup.retention_policy.weekly_schedule.retention_duration == null || (v.backup.retention_policy.weekly_schedule.retention_duration.duration_type == null || (contains(["Weeks"], v.backup.retention_policy.weekly_schedule.retention_duration.duration_type))))))
      )
    ])
    error_message = "must be one of: Weeks"
  }
  validation {
    condition = alltrue([
      for k, v in var.automanage_configurations : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

