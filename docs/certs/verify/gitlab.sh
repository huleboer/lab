#!/bin/bash
# gitlab.sh - check the GitLab CI/CD + Duo exercises (docs/certs/gitlab.md) on gitlab1.
# Read-only: one gitlab-rails runner pass (no API token needed). Rails boot takes ~20s.
#   mklab ssh gitlab root@gitlab1 'bash -s' < docs/certs/verify/gitlab.sh
command -v gitlab-rails >/dev/null || { echo "gitlab-rails not found - run on gitlab1"; exit 1; }

gitlab-rails runner - <<'RUBY'
pass = 0; fail = 0
def ck(label, cond); if cond; puts "PASS  #{label}"; else puts "FAIL  #{label}"; end; end
proj = Project.find_by_full_path('lab/app')
ck("group lab",                 Group.find_by_full_path('lab').present?)
ck("project lab/app",           proj.present?)
ck("default branch protected",  proj && proj.protected_branches.any?) rescue ck("default branch protected", false)
ck("MR approvals required",     (proj && proj.approvals_before_merge.to_i > 0) || (proj && defined?(ApprovalProjectRule) && ApprovalProjectRule.where(project: proj).any?)) rescue ck("MR approvals required", false)
ck("instance runner registered", Ci::Runner.count > 0)
ck("a pipeline succeeded",      proj && proj.all_pipelines.where(status: 'success').any?) rescue ck("a pipeline succeeded", false)
ck("container registry enabled", proj && proj.container_registry_enabled) rescue ck("container registry enabled", false)
lic = (License.current rescue nil)
ck("Duo-capable licence active", lic && (lic.plan == 'ultimate' || lic.plan == 'premium')) rescue ck("Duo-capable licence active", false)
puts "----"
puts "(Duo features are UI-driven; this only confirms the licence plan.)"
RUBY
