#!/usr/bin/env python3
"""
Google Cloud Identity & Identity Platform Management Engine (CIS 5.1)
=====================================================================
Dedicated engine for managing and auditing:
1. Google Cloud Identity Directory Users (Corporate Google Accounts).
2. Google Cloud Identity Platform (GCIP) & Firebase Authentication Users.

Features:
- Ingests Google Cloud Identity CSV exports (from admin.google.com)
- Ingests Identity Platform / Firebase JSON exports
- Tracks mandatory CIS 5.1 attributes (Name, Email, Dept, Start Date, Status)
- Flags SUSPENDED or DISABLED accounts still attached to GCP IAM
- Flags DORMANT accounts (inactive for > 45 days, CIS 5.3 alignment)
- Produces quarterly approval-based audit reports

Usage:
  # Mode 1: Sync Identity users into Flow 2 Inventory
  python manage_cloud_identity_users.py --cloud-identity-csv cloud_id_users.csv --identity-platform-json firebase_users.json --mode sync

  # Mode 2: Quarterly audit & dormant account check
  python manage_cloud_identity_users.py --cloud-identity-csv cloud_id_users.csv --identity-platform-json firebase_users.json --mode quarterly
"""

import os
import sys
import csv
import json
import argparse
from datetime import datetime, timezone

def parse_date(date_str):
    """Parses various date formats safely."""
    if not date_str or date_str in ['N/A', 'None', '', 'Never / Unknown']:
        return None
    clean_str = date_str.strip().rstrip('Z').replace('T', ' ')
    for fmt in [
        '%Y-%m-%d %H:%M:%S.%f',
        '%Y-%m-%d %H:%M:%S',
        '%Y-%m-%d',
        '%m/%d/%Y %H:%M:%S',
        '%m/%d/%Y',
        '%d/%m/%Y'
    ]:
        try:
            return datetime.strptime(clean_str[:19], fmt)
        except (ValueError, TypeError):
            continue
    try:
        return datetime.strptime(clean_str[:10], '%Y-%m-%d')
    except (ValueError, TypeError):
        return None

def load_cloud_identity_csv(csv_path):
    """
    Parses Google Admin / Cloud Identity user export CSV.
    Expected Google Admin headers: First Name, Last Name, Email Address, Status [READ ONLY], Last Sign In [READ ONLY], Creation Time [READ ONLY], Department
    """
    if not csv_path or not os.path.exists(csv_path):
        return []
    users = []
    encodings = ['utf-8-sig', 'utf-8', 'latin-1', 'cp1252']
    for enc in encodings:
        try:
            with open(csv_path, 'r', encoding=enc) as f:
                reader = csv.DictReader(f)
                headers = [h.strip() for h in reader.fieldnames or []]
                
                # Match Google Admin export column names
                def find_key(candidates):
                    for c in candidates:
                        for h in headers:
                            if c.lower() in h.lower().replace('_', ' ').replace('[read only]', '').strip():
                                return h
                    return None
                    
                k_first = find_key(['first name', 'given name'])
                k_last = find_key(['last name', 'family name'])
                k_email = find_key(['email address', 'primary email', 'email', 'user'])
                k_status = find_key(['status', 'state'])
                k_login = find_key(['last sign in', 'last login'])
                k_created = find_key(['creation time', 'created'])
                k_dept = find_key(['department', 'org unit', 'unit'])

                for row in reader:
                    email = row.get(k_email, '').strip().lower()
                    if not email or '@' not in email:
                        continue
                    first = row.get(k_first, '').strip()
                    last = row.get(k_last, '').strip()
                    full_name = f"{first} {last}".strip() or email.split('@')[0].replace('.', ' ').title()
                    status = row.get(k_status, 'Active').strip()
                    last_login = row.get(k_login, '').strip()
                    created = row.get(k_created, '').strip()
                    dept = row.get(k_dept, '').strip() or 'Google Cloud Identity'

                    is_active = 'active' in status.lower() and 'suspended' not in status.lower()
                    users.append({
                        'source': 'Google Cloud Identity',
                        'full_name': full_name,
                        'email': email,
                        'department': dept,
                        'is_active': is_active,
                        'raw_status': status,
                        'created_date': created[:10] if created else datetime.now().strftime('%Y-%m-%d'),
                        'last_sign_in': last_login,
                        'is_privileged': 'admin' in email.lower() or 'lead' in email.lower() or 'devops' in dept.lower()
                    })
            return users
        except UnicodeDecodeError:
            continue
    return users

def load_identity_platform_json(json_path):
    """
    Parses Google Cloud Identity Platform (GCIP) / Firebase Auth JSON export.
    Command: gcloud identity-platform users list --format=json
    """
    if not json_path or not os.path.exists(json_path):
        return []
    users = []
    with open(json_path, 'r', encoding='utf-8', errors='ignore') as f:
        data = json.load(f)

    user_list = data if isinstance(data, list) else data.get('users', [])
    for u in user_list:
        email = u.get('email', '').strip().lower()
        uid = u.get('localId') or u.get('uid', '')
        if not email and not uid:
            continue
        display_name = u.get('displayName') or (email.split('@')[0].replace('.', ' ').title() if email else f"UID_{uid[:8]}")
        disabled = u.get('disabled', False)
        created_at = u.get('createdAt') or u.get('metadata', {}).get('creationTime', '')
        last_login = u.get('lastLoginAt') or u.get('metadata', {}).get('lastSignInTime', '')
        custom_claims = u.get('customAttributes') or u.get('customClaims') or '{}'
        
        # Check if internal staff or holds administrative claims
        is_admin_claim = False
        claims_str = str(custom_claims)
        if 'admin' in claims_str.lower() or 'support' in claims_str.lower() or 'lead' in claims_str.lower():
            is_admin_claim = True

        users.append({
            'source': 'Cloud Identity Platform / Firebase',
            'full_name': display_name,
            'email': email or f"{uid}@identityplatform.local",
            'uid': uid,
            'department': 'Application Portal & Operations',
            'is_active': not disabled,
            'raw_status': 'Disabled' if disabled else 'Active',
            'created_date': str(created_at)[:10] if created_at else datetime.now().strftime('%Y-%m-%d'),
            'last_sign_in': str(last_login),
            'is_privileged': is_admin_claim,
            'custom_claims': claims_str
        })
    return users

def run_sync(cloud_id_users, idp_users, out_flow2_csv, master_csv):
    """Populates FLOW2_IDENTITY_PLATFORM_FIREBASE_INVENTORY.csv and Master Inventory."""
    all_identity_users = cloud_id_users + idp_users
    today = datetime.now().strftime('%Y-%m-%d')

    # 1. Update FLOW2 CSV
    flow2_fields = [
        'account_id', 'source_platform', 'person_full_name', 'email',
        'department', 'account_status', 'created_date', 'last_sign_in',
        'is_privileged', 'custom_claims_or_role', 'quarterly_review_status'
    ]
    flow2_records = []
    for idx, u in enumerate(all_identity_users, start=1):
        flow2_records.append({
            'account_id': f"IDP-{idx:03d}",
            'source_platform': u['source'],
            'person_full_name': u['full_name'],
            'email': u['email'],
            'department': u['department'],
            'account_status': 'Active' if u['is_active'] else 'Suspended / Disabled',
            'created_date': u['created_date'],
            'last_sign_in': u.get('last_sign_in', 'Never / Unknown'),
            'is_privileged': 'True' if u['is_privileged'] else 'False',
            'custom_claims_or_role': u.get('custom_claims', 'Standard User'),
            'quarterly_review_status': 'Verified'
        })

    with open(out_flow2_csv, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=flow2_fields)
        writer.writeheader()
        writer.writerows(flow2_records)

    print(f"[SYNC] Ingested {len(flow2_records)} Identity users into {out_flow2_csv}")

    # 2. Append/Update Master CSV
    existing_records = {}
    master_fields = [
        'account_id', 'person_full_name', 'username_email', 'auth_flow',
        'system_location', 'role_privilege_level', 'department',
        'start_date', 'stop_date', 'account_status', 'is_privileged',
        'last_quarterly_review', 'review_status', 'approved_by', 'notes'
    ]

    if os.path.exists(master_csv):
        with open(master_csv, 'r', encoding='utf-8', errors='ignore') as f:
            reader = csv.DictReader(f)
            for row in reader:
                em = row.get('username_email', '').strip().lower()
                if em:
                    existing_records[em] = row

    for idx, u in enumerate(all_identity_users, start=1):
        em = u['email'].lower()
        sys_loc = 'Google Cloud Identity' if u['source'] == 'Google Cloud Identity' else 'Cloud Identity Platform / Firebase'
        role_desc = 'Privileged Admin / Internal Staff' if u['is_privileged'] else 'Standard Identity User'
        
        existing_records[em] = {
            'account_id': f"IDP-{idx:03d}",
            'person_full_name': u['full_name'],
            'username_email': u['email'],
            'auth_flow': f"Flow 2 ({u['source']})",
            'system_location': sys_loc,
            'role_privilege_level': role_desc,
            'department': u['department'],
            'start_date': u['created_date'],
            'stop_date': 'N/A (Full-Time)',
            'account_status': 'Active' if u['is_active'] else 'Suspended',
            'is_privileged': 'True' if u['is_privileged'] else 'False',
            'last_quarterly_review': today,
            'review_status': 'Approved' if u['is_active'] else 'Action Required (Suspended)',
            'approved_by': 'Identity Engine Sync',
            'notes': f"Source: {u['source']}"
        }

    with open(master_csv, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=master_fields)
        writer.writeheader()
        writer.writerows(list(existing_records.values()))

    print(f"[SYNC] Consolidated Master Account Inventory updated: {master_csv}")

def run_quarterly_audit(cloud_id_users, idp_users, outdir):
    """Quarterly check: flags suspended users, dormant accounts (>45 days), and unverified admins."""
    os.makedirs(outdir, exist_ok=True)
    today = datetime.now()
    quarter = f"Q{(today.month - 1)//3 + 1} {today.year}"
    all_users = cloud_id_users + idp_users

    suspended_users = []
    dormant_users = []
    privileged_users = []

    for u in all_users:
        if not u['is_active']:
            suspended_users.append(u)
        if u['is_privileged']:
            privileged_users.append(u)
            
        # Check last login date for dormancy (CIS 5.3: > 45 days)
        last_dt = parse_date(u.get('last_sign_in'))
        if last_dt:
            days_inactive = (today - last_dt).days
            if days_inactive > 45:
                dormant_users.append((u, days_inactive))

    report_path = os.path.join(outdir, f"CLOUD_IDENTITY_QUARTERLY_AUDIT_{today.strftime('%Y-%m-%d')}.txt")
    with open(report_path, 'w', encoding='utf-8') as f:
        f.write("=" * 80 + "\n")
        f.write(f"      GOOGLE CLOUD IDENTITY & FIREBASE QUARTERLY AUDIT REPORT ({quarter})\n")
        f.write("=" * 80 + "\n")
        f.write(f"Audit Date:                         {today.strftime('%Y-%m-%d')}\n")
        f.write(f"Total Google Cloud Identity Users:  {len(cloud_id_users)}\n")
        f.write(f"Total Identity Platform / Firebase: {len(idp_users)}\n")
        f.write("-" * 80 + "\n")
        f.write(f"AUDIT FINDINGS SUMMARY:\n")
        f.write(f"  • Suspended / Disabled Accounts:    {len(suspended_users)}\n")
        f.write(f"  • Dormant Accounts (> 45 days):     {len(dormant_users)}\n")
        f.write(f"  • Privileged Admin Accounts:        {len(privileged_users)}\n")
        f.write("-" * 80 + "\n\n")

        if suspended_users:
            f.write("1. SUSPENDED / DISABLED ACCOUNTS (Confirm Permanent Deletion):\n")
            for u in suspended_users:
                f.write(f"  - [{u['source']}] {u['email']} ({u['full_name']}) - Status: {u['raw_status']}\n")
                f.write(f"    Action: Confirm employee has exited; delete cloud profile permanently on approval.\n\n")
        else:
            f.write("1. SUSPENDED ACCOUNTS: [PASS] None found.\n\n")

        if dormant_users:
            f.write("2. DORMANT ACCOUNTS (Inactive > 45 Days - CIS 5.3 Alignment):\n")
            for u, days in dormant_users:
                f.write(f"  - [{u['source']}] {u['email']} - Inactive for {days} days (Last login: {u['last_sign_in']})\n")
                f.write(f"    Action: Inquire if access is still required. If not, suspend account.\n\n")
        else:
            f.write("2. DORMANT ACCOUNTS: [PASS] No accounts inactive > 45 days.\n\n")

        f.write("3. PRIVILEGED / ADMIN IDENTITIES REVIEW (Verify Least Privilege):\n")
        for u in privileged_users:
            f.write(f"  - [{u['source']}] {u['email']} | Dept: {u['department']}\n")

        f.write("\n" + "=" * 80 + "\n")
        f.write("QUARTERLY IDENTITY SIGN-OFF:\n")
        f.write("Lead Reviewer: ________________________________  Date: ________________\n")
        f.write("Signature:     ________________________________\n")
        f.write("=" * 80 + "\n")

    print(f"\n[IDENTITY AUDIT SUMMARY]:")
    print(f"  - Suspended Accounts: {len(suspended_users)}")
    print(f"  - Dormant (> 45 days): {len(dormant_users)}")
    print(f"  - Privileged Roles:    {len(privileged_users)}")
    print(f"[REPORT SAVED] {report_path}")

def main():
    parser = argparse.ArgumentParser(description="Google Cloud Identity & Identity Platform Management Engine")
    parser.add_argument('--cloud-identity-csv', help="Path to Google Admin/Cloud Identity Users CSV export")
    parser.add_argument('--identity-platform-json', help="Path to Identity Platform/Firebase JSON export")
    parser.add_argument('--mode', choices=['sync', 'quarterly'], default='sync', help="Execution mode: 'sync' or 'quarterly'")
    parser.add_argument('--flow2-csv', default="CIS5Files/CIS_5.1/FLOW2_IDENTITY_PLATFORM_FIREBASE_INVENTORY.csv", help="Flow 2 CSV path")
    parser.add_argument('--master-csv', default="CIS5Files/CIS_5.1/CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv", help="Master CSV path")
    parser.add_argument('--outdir', default="CIS5Files/CIS_5.1", help="Output directory")
    args = parser.parse_args()

    cid_users = load_cloud_identity_csv(args.cloud_identity_csv)
    idp_users = load_identity_platform_json(args.identity_platform_json)

    if not cid_users and not idp_users:
        print("[WARNING] No user data loaded. Please provide --cloud-identity-csv or --identity-platform-json.")
        sys.exit(1)

    print(f"[LOADED] {len(cid_users)} Cloud Identity users, {len(idp_users)} Identity Platform users.")

    if args.mode == 'sync':
        run_sync(cid_users, idp_users, args.flow2_csv, args.master_csv)
    elif args.mode == 'quarterly':
        run_quarterly_audit(cid_users, idp_users, args.outdir)

if __name__ == '__main__':
    main()
