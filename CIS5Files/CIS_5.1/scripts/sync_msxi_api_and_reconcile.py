#!/usr/bin/env python3
"""
MSXI API Sync & Offboarding Governance Engine (CIS 5.1)
======================================================
Integrates with the MSXI Entra ID API [username, mail] to:
1. Ingest corporate users into CIS 5.1 inventory (Normal Sync).
2. Compare live GCP IAM & Cloud SQL users against MSXI API (Quarterly Sync).
3. Detect disabled/removed users and generate an Approval-Based Offboarding Report.

Usage:
  # Normal Mode: Ingest from JSON file or API
  python sync_msxi_api_and_reconcile.py --api-file msxi_export.json --mode sync

  # Quarterly Mode: Reconcile against GCP IAM & Cloud SQL
  python sync_msxi_api_and_reconcile.py --api-file msxi_export.json --gcp gcp_iam.txt --sql-users sql_users.txt --mode quarterly
"""

import os
import sys
import csv
import json
import argparse
import urllib.request
import urllib.error
from datetime import datetime

def fetch_msxi_users(api_url=None, api_key=None, api_file=None):
    """Fetches user list [username, mail] from MSXI API or a local JSON file."""
    if api_file:
        if not os.path.exists(api_file):
            raise FileNotFoundError(f"API JSON file not found: {api_file}")
        with open(api_file, 'r', encoding='utf-8') as f:
            data = json.load(f)
    elif api_url:
        req = urllib.request.Request(api_url)
        if api_key:
            req.add_header('Authorization', f'Bearer {api_key}')
            req.add_header('X-API-Key', api_key)
        req.add_header('Accept', 'application/json')
        try:
            with urllib.request.urlopen(req) as resp:
                data = json.loads(resp.read().decode('utf-8'))
        except urllib.error.URLError as e:
            raise ConnectionError(f"Failed to connect to MSXI API: {e}")
    else:
        raise ValueError("Must provide either --api-file or --api-url")

    # Normalize structure to list of dicts: {'username': ..., 'mail': ...}
    normalized = []
    if isinstance(data, list):
        for item in data:
            if isinstance(item, dict):
                u = item.get('username') or item.get('userPrincipalName') or item.get('name') or ''
                m = item.get('mail') or item.get('email') or item.get('userPrincipalName') or ''
                if m or u:
                    normalized.append({'username': str(u).strip(), 'mail': str(m).strip().lower()})
            elif isinstance(item, list) and len(item) >= 2:
                normalized.append({'username': str(item[0]).strip(), 'mail': str(item[1]).strip().lower()})
    elif isinstance(data, dict):
        users_list = data.get('users') or data.get('value') or []
        for item in users_list:
            u = item.get('username') or item.get('displayName') or ''
            m = item.get('mail') or item.get('userPrincipalName') or ''
            if m or u:
                normalized.append({'username': str(u).strip(), 'mail': str(m).strip().lower()})

    print(f"[MSXI API] Successfully ingested {len(normalized)} users from MSXI.")
    return normalized

def load_text_list(filepath):
    """Loads a set of cleaned email/username strings from a file."""
    if not filepath or not os.path.exists(filepath):
        return set()
    items = set()
    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
        for line in f:
            clean = line.strip().replace('user:', '').replace('serviceAccount:', '')
            if clean and not clean.startswith('#'):
                items.add(clean.lower())
    return items

def run_normal_sync(msxi_users, master_csv_path):
    """Normal Sync: Updates the Master CIS 5.1 inventory with active MSXI users."""
    existing_records = {}
    fieldnames = [
        'account_id', 'person_full_name', 'username_email', 'auth_flow',
        'system_location', 'role_privilege_level', 'department',
        'start_date', 'stop_date', 'account_status', 'is_privileged',
        'last_quarterly_review', 'review_status', 'approved_by', 'notes'
    ]

    if os.path.exists(master_csv_path):
        with open(master_csv_path, 'r', encoding='utf-8', errors='ignore') as f:
            reader = csv.DictReader(f)
            for row in reader:
                email = row.get('username_email', '').strip().lower()
                if email:
                    existing_records[email] = row

    today = datetime.now().strftime('%Y-%m-%d')
    updated_records = []
    
    for idx, u in enumerate(msxi_users, start=1):
        email = u['mail'] or u['username'].lower()
        full_name = u['username'] if u['username'] else email.split('@')[0].replace('.', ' ').title()
        
        if email in existing_records:
            # Preserve existing metadata
            rec = existing_records[email]
            rec['account_status'] = 'Active'
            rec['last_quarterly_review'] = today
            updated_records.append(rec)
        else:
            # New account discovered from MSXI API
            updated_records.append({
                'account_id': f"MSXI-{idx:03d}",
                'person_full_name': full_name,
                'username_email': email,
                'auth_flow': 'Flow 1 (Entra ID Federated)',
                'system_location': 'GCP Console & Application',
                'role_privilege_level': 'Standard Corporate User',
                'department': 'Pending Verification',
                'start_date': today,
                'stop_date': 'N/A (Full-Time)',
                'account_status': 'Active',
                'is_privileged': 'False',
                'last_quarterly_review': today,
                'review_status': 'Approved',
                'approved_by': 'MSXI API Sync',
                'notes': 'Ingested via MSXI Entra API'
            })

    with open(master_csv_path, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(updated_records)

    print(f"[SUCCESS] Master Inventory updated with {len(updated_records)} active MSXI users.")
    print(f"[SAVED] {master_csv_path}")

def run_quarterly_sync(msxi_users, gcp_file, sql_file, outdir):
    """Quarterly Sync: Reconciles MSXI API vs GCP IAM vs Cloud SQL database users."""
    os.makedirs(outdir, exist_ok=True)
    today = datetime.now().strftime('%Y-%m-%d')
    quarter = f"Q{(datetime.now().month - 1)//3 + 1} {datetime.now().year}"

    msxi_emails = set(u['mail'] for u in msxi_users if u['mail'])
    gcp_principals = load_text_list(gcp_file)
    sql_users = load_text_list(sql_file)

    # 1. Filter human GCP users (ignore default service agents)
    human_gcp_users = set(
        u for u in gcp_principals 
        if '@' in u and not u.endswith('.gserviceaccount.com')
    )

    # 2. Identify Discrepancies
    gcp_ghosts = [u for u in human_gcp_users if u not in msxi_emails]
    sql_ghosts = [u for u in sql_users if u not in msxi_emails and u != 'appraiso_admin']

    # 3. Generate Approval-Based Action Report
    report_path = os.path.join(outdir, f"QUARTERLY_OFFBOARDING_APPROVAL_REPORT_{today}.txt")
    action_csv_path = os.path.join(outdir, "PENDING_APPROVAL_OFFBOARDING.csv")

    pending_actions = []
    for u in gcp_ghosts:
        pending_actions.append({
            'account_identifier': u,
            'system': 'GCP IAM / Console',
            'issue': 'Removed or Disabled in Entra ID (Not in MSXI API)',
            'action_required': 'Revoke GCP IAM Role Bindings',
            'approval_needed_from': 'Head of Engineering',
            'status': 'Pending Approval'
        })
    for u in sql_ghosts:
        pending_actions.append({
            'account_identifier': u,
            'system': 'Cloud SQL Database',
            'issue': 'Database login exists but user is inactive in Entra ID',
            'action_required': 'Drop / Disable Cloud SQL User (Requires DBA verification)',
            'approval_needed_from': 'Lead DBA / Engineering Lead',
            'status': 'Pending Approval'
        })

    with open(action_csv_path, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=['account_identifier', 'system', 'issue', 'action_required', 'approval_needed_from', 'status'])
        writer.writeheader()
        writer.writerows(pending_actions)

    with open(report_path, 'w', encoding='utf-8') as f:
        f.write("=" * 80 + "\n")
        f.write(f"     MSXI API RECONCILIATION & OFFBOARDING APPROVAL REPORT ({quarter})\n")
        f.write("=" * 80 + "\n")
        f.write(f"Execution Date:            {today}\n")
        f.write(f"Active Users in MSXI API:  {len(msxi_emails)}\n")
        f.write(f"Human Principals in GCP:   {len(human_gcp_users)}\n")
        f.write(f"Cloud SQL DB Logins:       {len(sql_users)}\n")
        f.write("-" * 80 + "\n")
        f.write(f"OFFBOARDING ACTION SUMMARY:\n")
        f.write(f"  • GCP Accounts Pending Removal:      {len(gcp_ghosts)}\n")
        f.write(f"  • Cloud SQL Accounts Pending Drop:   {len(sql_ghosts)}\n")
        f.write("-" * 80 + "\n\n")

        if pending_actions:
            f.write("ACCOUNTS REQUIRING REMOVAL APPROVAL:\n")
            for item in pending_actions:
                f.write(f"  - Target:   {item['account_identifier']}\n")
                f.write(f"    System:   {item['system']}\n")
                f.write(f"    Action:   {item['action_required']}\n")
                f.write(f"    Approver: {item['approval_needed_from']}\n\n")

            f.write("OFFBOARDING EMAIL TEMPLATE TO SEND TO APPROVERS:\n")
            f.write("--------------------------------------------------------------------------------\n")
            f.write("To: engineering-leads@appraiso.com, dba-team@appraiso.com\n")
            f.write(f"Subject: [APPROVAL REQUIRED] User Offboarding Review - {quarter}\n\n")
            f.write("Team,\n\n")
            f.write("Based on our latest MSXI Azure Entra ID sync, the following accounts are no longer\n")
            f.write("active in corporate directory, but retain access in GCP / Cloud SQL:\n\n")
            for item in pending_actions:
                f.write(f"  • {item['account_identifier']} on {item['system']}\n")
            f.write("\nPlease reply with your approval to drop these Cloud SQL logins and revoke GCP IAM\n")
            f.write("permissions to maintain CIS 5.1 compliance.\n\n")
            f.write("Regards,\nAppraiso Security & Identity Governance\n")
            f.write("--------------------------------------------------------------------------------\n")
        else:
            f.write("[PASS] 100% In Sync! All GCP and Cloud SQL users are active in MSXI Entra ID.\n")

        f.write("\n" + "=" * 80 + "\n")

    print(f"\n[QUARTERLY SUMMARY]:")
    print(f"  - Active MSXI Users: {len(msxi_emails)}")
    print(f"  - Flagged for GCP Removal:      {len(gcp_ghosts)}")
    print(f"  - Flagged for Cloud SQL Drop:   {len(sql_ghosts)}")
    print(f"\n[GENERATED REPORTS]:")
    print(f"  1. Approval Action Report: {report_path}")
    print(f"  2. Pending Approval CSV:   {action_csv_path}")

def main():
    parser = argparse.ArgumentParser(description="MSXI API Sync & Offboarding Engine (CIS 5.1)")
    parser.add_argument('--api-file', help="Path to local JSON file of MSXI API response")
    parser.add_argument('--api-url', help="URL of MSXI Entra ID API")
    parser.add_argument('--api-key', help="API Key or Bearer Token for MSXI API")
    parser.add_argument('--gcp', help="GCP IAM principals text dump (for quarterly mode)")
    parser.add_argument('--sql-users', help="Cloud SQL database users text dump (for quarterly mode)")
    parser.add_argument('--mode', choices=['sync', 'quarterly'], default='sync', help="Execution mode: normal 'sync' or 'quarterly'")
    parser.add_argument('--master-csv', default="CIS5Files/CIS_5.1/CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv", help="Master CSV path")
    parser.add_argument('--outdir', default="CIS5Files/CIS_5.1", help="Output directory")
    args = parser.parse_args()

    users = fetch_msxi_users(api_url=args.api_url, api_key=args.api_key, api_file=args.api_file)

    if args.mode == 'sync':
        run_normal_sync(users, args.master_csv)
    elif args.mode == 'quarterly':
        run_quarterly_sync(users, args.gcp, args.sql_users, args.outdir)

if __name__ == '__main__':
    main()
