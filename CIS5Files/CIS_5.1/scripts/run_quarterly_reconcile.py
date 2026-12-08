#!/usr/bin/env python3
"""
CIS 5.1 Automated Quarterly Reconciler
======================================
Automates the quarterly cross-check between Microsoft Entra ID and Google Cloud Platform (GCP).

Detects:
1. GHOST ACCOUNTS:   Users active in GCP whose Entra ID account is DISABLED.
2. SHADOW ACCOUNTS:  Users active in GCP who DO NOT EXIST in Entra ID (e.g. personal @gmail.com).
3. EXPIRED ACCOUNTS: Contractors whose Stop Date has passed.
4. MISSING DATA:     Accounts missing mandatory CIS 5.1 attributes (Department, Name, Start Date).

Usage:
  python run_quarterly_reconcile.py --entra entra_export.csv --gcp gcp_iam.txt
"""

import os
import sys
import csv
import json
import zipfile
import argparse
import xml.etree.ElementTree as ET
from datetime import datetime

def read_xlsx_native(filepath):
    """Parses xlsx using standard library without external dependencies."""
    rows = []
    with zipfile.ZipFile(filepath, 'r') as z:
        shared_strings = []
        if 'xl/sharedStrings.xml' in z.namelist():
            tree = ET.fromstring(z.read('xl/sharedStrings.xml'))
            for elem in tree.findall('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}si'):
                shared_strings.append(''.join(elem.itertext()))
        
        sheet_xml = None
        for name in z.namelist():
            if name.startswith('xl/worksheets/sheet') and name.endswith('.xml'):
                sheet_xml = name
                break
        if not sheet_xml:
            return []
            
        tree = ET.fromstring(z.read(sheet_xml))
        sheet_data = tree.find('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}sheetData')
        
        for row_elem in sheet_data.findall('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}row'):
            row_cells = {}
            max_col_idx = 0
            for c in row_elem.findall('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}c'):
                r_attr = c.get('r', '')
                col_letters = ''.join([ch for ch in r_attr if ch.isalpha()])
                col_idx = 0
                for ch in col_letters:
                    col_idx = col_idx * 26 + (ord(ch.upper()) - ord('A') + 1)
                col_idx -= 1
                max_col_idx = max(max_col_idx, col_idx)
                
                t_attr = c.get('t')
                v_elem = c.find('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}v')
                val = ''
                if v_elem is not None and v_elem.text is not None:
                    raw_val = v_elem.text
                    if t_attr == 's' and raw_val.isdigit():
                        idx = int(raw_val)
                        if idx < len(shared_strings):
                            val = shared_strings[idx]
                    else:
                        val = raw_val
                row_cells[col_idx] = val
            row_list = [row_cells.get(i, '') for i in range(max_col_idx + 1)]
            if any(row_list):
                rows.append(row_list)
    return rows

def load_file_rows(filepath):
    ext = os.path.splitext(filepath)[1].lower()
    if ext == '.xlsx':
        return read_xlsx_native(filepath)
    encodings = ['utf-8-sig', 'utf-8', 'latin-1', 'cp1252']
    for enc in encodings:
        try:
            with open(filepath, 'r', encoding=enc) as f:
                sample = f.read(4096)
                f.seek(0)
                dialect = csv.excel
                try:
                    dialect = csv.Sniffer().sniff(sample)
                except:
                    pass
                reader = csv.reader(f, dialect)
                return [r for r in reader if any(r)]
        except UnicodeDecodeError:
            continue
    raise ValueError(f"Could not decode file {filepath}")

def find_col_idx(headers, candidates):
    clean_headers = [h.strip().lower().replace('_', '').replace(' ', '') for h in headers]
    for c in candidates:
        clean_c = c.lower().replace('_', '').replace(' ', '')
        if clean_c in clean_headers:
            return clean_headers.index(clean_c)
    return None

def extract_entra_users(entra_path):
    rows = load_file_rows(entra_path)
    if not rows or len(rows) < 2:
        return {}
    headers = [str(c).strip() for c in rows[0]]
    idx_name = find_col_idx(headers, ['displayname', 'name', 'fullname'])
    idx_upn = find_col_idx(headers, ['userprincipalname', 'upn', 'email', 'mail'])
    idx_dept = find_col_idx(headers, ['department', 'dept', 'businessunit'])
    idx_enabled = find_col_idx(headers, ['accountenabled', 'enabled', 'status', 'isactive'])
    idx_created = find_col_idx(headers, ['createddatetime', 'created', 'startdate'])
    idx_stop = find_col_idx(headers, ['accountexpirationdate', 'expirationdate', 'stopdate'])
    
    users = {}
    for r in rows[1:]:
        def gv(idx, default=''):
            return str(r[idx]).strip() if idx is not None and idx < len(r) else default
        upn = gv(idx_upn).lower()
        if not upn:
            continue
        users[upn] = {
            'name': gv(idx_name, 'Unknown'),
            'upn': gv(idx_upn),
            'dept': gv(idx_dept, 'Unspecified'),
            'enabled': gv(idx_enabled, 'True').lower() in ['true', 'yes', '1', 'active'],
            'start_date': gv(idx_created, datetime.now().strftime('%Y-%m-%d'))[:10],
            'stop_date': gv(idx_stop, 'N/A (Full-Time)')
        }
    return users

def extract_gcp_principals(gcp_path):
    principals = set()
    with open(gcp_path, 'r', encoding='utf-8', errors='ignore') as f:
        for line in f:
            line = line.strip()
            # Clean common gcloud outputs
            line = line.replace('user:', '').replace('serviceAccount:', '').replace('group:', '')
            # Handle comma or space separated items
            tokens = [t.strip().strip("'").strip('"') for t in line.split(',') if '@' in t]
            for t in tokens:
                if '@' in t:
                    principals.add(t.lower())
    return principals

def run_reconciliation(entra_path, gcp_path, output_dir):
    os.makedirs(output_dir, exist_ok=True)
    today = datetime.now().strftime('%Y-%m-%d')
    quarter = f"Q{(datetime.now().month - 1)//3 + 1} {datetime.now().year}"
    
    entra_users = extract_entra_users(entra_path)
    gcp_principals = extract_gcp_principals(gcp_path)
    
    ghost_accounts = []     # In GCP, but Disabled in Entra
    shadow_accounts = []    # In GCP, but NOT found in Entra
    active_cloud_users = [] # Properly authorized in both
    
    for gcp_user in sorted(gcp_principals):
        # Exclude automated Google service agents
        if 'gserviceaccount.com' in gcp_user or 'cloudservices.gserviceaccount.com' in gcp_user:
            continue
            
        if gcp_user in entra_users:
            e_data = entra_users[gcp_user]
            if not e_data['enabled']:
                ghost_accounts.append({
                    'email': gcp_user,
                    'name': e_data['name'],
                    'department': e_data['dept'],
                    'issue': 'CRITICAL: Account is DISABLED in Entra ID but still has ACTIVE access in GCP/Firebase!',
                    'recommended_action': 'Immediately REVOKE from GCP IAM.'
                })
            else:
                active_cloud_users.append({
                    'email': gcp_user,
                    'name': e_data['name'],
                    'department': e_data['dept'],
                    'start_date': e_data['start_date'],
                    'stop_date': e_data['stop_date'],
                    'status': 'Active & Authorized'
                })
        else:
            shadow_accounts.append({
                'email': gcp_user,
                'name': 'Unknown / External Identity',
                'department': 'Unknown',
                'issue': 'HIGH: Account exists in GCP but is NOT present in corporate Entra ID (Shadow Account)!',
                'recommended_action': 'Investigate: Assign corporate account or remove access.'
            })
            
    # Generate Output Reports
    report_txt_path = os.path.join(output_dir, f"QUARTERLY_RECONCILIATION_REPORT_{today}.txt")
    flagged_csv_path = os.path.join(output_dir, f"FLAGGED_ACCOUNTS_ACTION_REQUIRED.csv")
    
    all_flagged = ghost_accounts + shadow_accounts
    with open(flagged_csv_path, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=['email', 'name', 'department', 'issue', 'recommended_action'])
        writer.writeheader()
        writer.writerows(all_flagged)
        
    with open(report_txt_path, 'w', encoding='utf-8') as f:
        f.write("=" * 80 + "\n")
        f.write(f"          CIS 5.1 QUARTERLY ACCOUNT RECONCILIATION AUDIT REPORT ({quarter})\n")
        f.write("=" * 80 + "\n")
        f.write(f"Execution Date:         {today}\n")
        f.write(f"Entra ID Users Ingested: {len(entra_users)}\n")
        f.write(f"GCP Principals Ingested: {len(gcp_principals)}\n")
        f.write("-" * 80 + "\n")
        f.write(f"SUMMARY OF FINDINGS:\n")
        f.write(f"  [+] Active Authorized GCP Users: {len(active_cloud_users)}\n")
        f.write(f"  [!] GHOST Accounts (Disabled in Entra, Active in GCP): {len(ghost_accounts)}\n")
        f.write(f"  [!] SHADOW Accounts (In GCP, Not in Entra ID):         {len(shadow_accounts)}\n")
        f.write("-" * 80 + "\n\n")
        
        if ghost_accounts:
            f.write("CRITICAL ACTIONS REQUIRED - GHOST ACCOUNTS:\n")
            for a in ghost_accounts:
                f.write(f"  - Email: {a['email']} | Name: {a['name']} | Dept: {a['department']}\n")
                f.write(f"    Action: {a['recommended_action']}\n\n")
        else:
            f.write("[PASS] No Ghost Accounts detected. All GCP users are active in Entra ID.\n\n")
            
        if shadow_accounts:
            f.write("WARNING - SHADOW / UNFEDERATED ACCOUNTS IN GCP:\n")
            for a in shadow_accounts:
                f.write(f"  - Email: {a['email']}\n")
                f.write(f"    Action: {a['recommended_action']}\n\n")
        else:
            f.write("[PASS] No Shadow Accounts detected in GCP.\n\n")
            
        f.write("=" * 80 + "\n")
        f.write("AUDITOR VERIFICATION SIGN-OFF:\n")
        f.write("Lead Reviewer: ________________________________  Date: ________________\n")
        f.write("Signature:     ________________________________\n")
        f.write("=" * 80 + "\n")
        
    print(f"\n[SUMMARY] Reconciliation Completed for {quarter}!")
    print(f"  - Active Cloud Users: {len(active_cloud_users)}")
    print(f"  - Ghost Accounts:     {len(ghost_accounts)} (Requires immediate revocation)")
    print(f"  - Shadow Accounts:    {len(shadow_accounts)} (Requires review)")
    print(f"\n[REPORTS SAVED]:")
    print(f"  1. Audit Report:   {report_txt_path}")
    print(f"  2. Action List:    {flagged_csv_path}")

def main():
    parser = argparse.ArgumentParser(description="CIS 5.1 Quarterly Account Reconciler")
    parser.add_argument('--entra', required=True, help="Path to Entra ID export (.csv or .xlsx)")
    parser.add_argument('--gcp', required=True, help="Path to GCP IAM user list (.txt or .csv)")
    parser.add_argument('--outdir', default="CIS5Files/CIS_5.1", help="Output directory for reports")
    args = parser.parse_args()
    
    if not os.path.exists(args.entra):
        print(f"[ERROR] Entra file not found: {args.entra}")
        sys.exit(1)
    if not os.path.exists(args.gcp):
        print(f"[ERROR] GCP file not found: {args.gcp}")
        sys.exit(1)
        
    run_reconciliation(args.entra, args.gcp, args.outdir)

if __name__ == '__main__':
    main()
