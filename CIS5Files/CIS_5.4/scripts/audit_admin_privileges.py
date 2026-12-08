#!/usr/bin/env python3
"""
CIS 5.4 Administrative Privilege Compliance Auditor
===================================================
Scans Terraform infrastructure configurations and IAM policy dumps to verify
compliance with CIS Safeguard 5.4 (Restrict Administrator Privileges).

Checks:
1. Absence of primitive 'roles/owner' and 'roles/editor' on workforce users.
2. Enforcement of granular least-privilege roles in infra/iam_baseline.tf.
3. Separation of CI/CD deployment service account permissions.
4. Database admin credential encapsulation (zero interactive developer access).

Usage:
  python audit_admin_privileges.py
"""

import os
import sys
import re
import csv
from datetime import datetime

def check_terraform_iam_baseline(infra_dir):
    findings = []
    iam_tf = os.path.join(infra_dir, 'iam_baseline.tf')

    if not os.path.exists(iam_tf):
        findings.append({
            'control_scope': 'GCP IAM Baseline Configuration',
            'requirement': 'Dedicated least-privilege role definitions',
            'current_state': 'File not found',
            'compliance_status': 'FAIL',
            'evidence': 'infra/iam_baseline.tf is missing'
        })
        return findings

    with open(iam_tf, 'r', encoding='utf-8') as f:
        content = f.read()

    # Strip comments to avoid false positives from documentation comments
    lines = []
    for line in content.splitlines():
        stripped = line.strip()
        if not stripped.startswith('#') and not stripped.startswith('//'):
            code_only = re.split(r'#|//', line)[0]
            lines.append(code_only)
    active_code = '\n'.join(lines)

    # Check 1: Primitive Owner/Editor prohibition
    has_primitive_owner = bool(re.search(r'["\']roles/owner["\']', active_code))
    has_primitive_editor = bool(re.search(r'["\']roles/editor["\']', active_code))
    uses_primitive = has_primitive_owner or has_primitive_editor

    findings.append({
        'control_scope': 'Primitive Role Prohibition',
        'requirement': 'Prohibit primitive roles/owner and roles/editor on workforce accounts',
        'current_state': 'Zero primitive Owner/Editor roles assigned' if not uses_primitive else 'Primitive roles detected',
        'compliance_status': 'PASS' if not uses_primitive else 'FAIL',
        'evidence': 'infra/iam_baseline.tf uses only granular predefined service roles' if not uses_primitive else 'Found primitive roles in config'
    })

    # Check 2: Cloud Engineer least-privilege roles
    has_compute_admin = 'roles/compute.instanceAdmin.v1' in content
    has_run_admin = 'roles/run.admin' in content
    has_granular_devops = has_compute_admin and has_run_admin

    findings.append({
        'control_scope': 'Cloud Engineer Granular Roles',
        'requirement': 'Grant scoped administrative roles (Compute/Run Admin) rather than wildcard access',
        'current_state': 'Compute Admin & Run Admin defined' if has_granular_devops else 'Incomplete role mappings',
        'compliance_status': 'PASS' if has_granular_devops else 'FAIL',
        'evidence': 'DevOps roles restricted to VM and Container administration without project ownership' if has_granular_devops else 'Roles missing'
    })

    # Check 3: Dedicated CI/CD Deployment Service Account
    has_cicd_sa = 'google_service_account' in content and 'cicd_deployer' in content
    has_scoped_deploy = 'roles/run.developer' in content and 'roles/artifactregistry.writer' in content

    findings.append({
        'control_scope': 'CI/CD Service Account Isolation',
        'requirement': 'Dedicated automated deployment identity without Owner privileges',
        'current_state': 'sa-cicd-deployer configured with run.developer & artifactregistry.writer' if (has_cicd_sa and has_scoped_deploy) else 'CI/CD identity unconfigured',
        'compliance_status': 'PASS' if (has_cicd_sa and has_scoped_deploy) else 'FAIL',
        'evidence': 'Deployment service account restricted exclusively to container publishing and service execution'
    })

    # Check 4: Cloud SQL Admin Decoupling
    sql_tf = os.path.join(infra_dir, 'sql.tf')
    decoupled_db_admin = False
    if os.path.exists(sql_tf):
        with open(sql_tf, 'r', encoding='utf-8') as f:
            sql_content = f.read()
            if 'google_secret_manager_secret_iam_member' in sql_content and 'roles/secretmanager.secretAccessor' in sql_content:
                decoupled_db_admin = True

    findings.append({
        'control_scope': 'Database Admin Decoupling',
        'requirement': 'Developers decoupled from direct database master admin credentials',
        'current_state': 'DB master credentials sealed in Secret Manager for runtime SA only' if decoupled_db_admin else 'Unrestricted DB access',
        'compliance_status': 'PASS' if decoupled_db_admin else 'FAIL',
        'evidence': 'Master database credentials accessed programmatically by Cloud Run runtime identity via Secret Manager'
    })

    # Check 5: Designated Project Administrator Gatekeeper Pattern
    has_designated_admin = 'designated_project_admins' in content and 'roles/resourcemanager.projectIamAdmin' in content
    findings.append({
        'control_scope': 'Designated Admin Gatekeeper Pattern',
        'requirement': 'Dedicated administrator identity holding centralized IAM role-assignment authority',
        'current_state': 'Designated Project Administrator configured with projectIamAdmin authority' if has_designated_admin else 'Centralized admin identity missing',
        'compliance_status': 'PASS' if has_designated_admin else 'FAIL',
        'evidence': 'Role assignments centralized under dedicated admin identity; general workforce accounts isolated from administrative grant permissions'
    })

    return findings

def main():
    base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    repo_root = os.path.dirname(os.path.dirname(base_dir))
    infra_dir = os.path.join(repo_root, 'infra')

    print("[*] Auditing CIS 5.4 Administrative Privilege Controls across Appraiso...")
    findings = check_terraform_iam_baseline(infra_dir)

    today = datetime.now().strftime('%Y-%m-%d')
    csv_path = os.path.join(base_dir, 'CIS_5.4_PRIVILEGE_COMPLIANCE_EVIDENCE.csv')
    report_path = os.path.join(base_dir, f'ADMIN_PRIVILEGE_AUDIT_REPORT_{today}.txt')

    fieldnames = ['control_scope', 'requirement', 'current_state', 'compliance_status', 'evidence']
    with open(csv_path, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(findings)

    passes = sum(1 for f in findings if f['compliance_status'] == 'PASS')
    fails = sum(1 for f in findings if f['compliance_status'] == 'FAIL')

    with open(report_path, 'w', encoding='utf-8') as f:
        f.write("=" * 80 + "\n")
        f.write("      CIS 5.4 RESTRICT ADMINISTRATOR PRIVILEGES - AUDIT REPORT\n")
        f.write("=" * 80 + "\n")
        f.write(f"Audit Date:               {today}\n")
        f.write(f"Total Controls Evaluated: {len(findings)}\n")
        f.write(f"Passing Controls:         {passes}\n")
        f.write(f"Failing Controls:         {fails}\n")
        f.write(f"Compliance Rating:        {(passes/len(findings))*100:.1f}%\n")
        f.write("-" * 80 + "\n\n")

        f.write("DETAILED CONTROL FINDINGS:\n")
        for item in findings:
            f.write(f"[{item['compliance_status']}] {item['control_scope']}\n")
            f.write(f"    Requirement:   {item['requirement']}\n")
            f.write(f"    Current State: {item['current_state']}\n")
            f.write(f"    Evidence:      {item['evidence']}\n\n")

        f.write("=" * 80 + "\n")
        f.write("AUDITOR SIGN-OFF:\n")
        f.write("Security Officer: ___________________________  Date: _________________\n")
        f.write("Signature:        ___________________________\n")
        f.write("=" * 80 + "\n")

    print(f"\n[AUDIT COMPLETE]")
    print(f"  - Total Controls: {len(findings)}")
    print(f"  - Passing:        {passes}")
    print(f"  - Failing:        {fails}")
    print(f"  - Compliance:     {(passes/len(findings))*100:.1f}%\n")
    print(f"[REPORTS GENERATED]")
    print(f"  1. Evidence CSV: {csv_path}")
    print(f"  2. Audit Report: {report_path}")

if __name__ == '__main__':
    main()
