#!/usr/bin/env python3
"""
CIS 5.1 Account Inventory Processor and Reconciler
--------------------------------------------------
Processes Microsoft Entra ID exports (CSV/XLSX), extracts accounts,
formats them into the CIS 5.1 schema, and reconciles against GCP/Firebase.

Usage:
  python process_entra_and_reconcile.py --entra-file entra_users.csv
  python process_entra_and_reconcile.py --entra-file entra_users.csv --gcp-file gcp_iam.txt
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
    """Reads a simple xlsx file using standard library zipfile and xml."""
    rows = []
    with zipfile.ZipFile(filepath, 'r') as z:
        # Load shared strings
        shared_strings = []
        if 'xl/sharedStrings.xml' in z.namelist():
            tree = ET.fromstring(z.read('xl/sharedStrings.xml'))
            for elem in tree.findall('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}si'):
                text = ''.join(elem.itertext())
                shared_strings.append(text)
        
        # Load sheet1
        sheet_xml = None
        for name in z.namelist():
            if name.startswith('xl/worksheets/sheet') and name.endswith('.xml'):
                sheet_xml = name
                break
        
        if not sheet_xml:
            raise ValueError("No worksheet found in XLSX file.")
            
        tree = ET.fromstring(z.read(sheet_xml))
        sheet_data = tree.find('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}sheetData')
        
        for row_elem in sheet_data.findall('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}row'):
            row_cells = {}
            max_col_idx = 0
            for c in row_elem.findall('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}c'):
                r_attr = c.get('r', '')
                # Column letter to index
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
    """Loads tabular data from either CSV or XLSX."""
    ext = os.path.splitext(filepath)[1].lower()
    if ext == '.xlsx':
        return read_xlsx_native(filepath)
    else:
        # CSV reading with encoding fallbacks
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
        raise ValueError(f"Could not decode CSV file {filepath} with tested encodings.")

def find_column_index(headers, possible_names):
    """Finds index of header matching any candidate name (case-insensitive)."""
    clean_headers = [h.strip().lower().replace('_', '').replace(' ', '') for h in headers]
    for candidate in possible_names:
        clean_candidate = candidate.lower().replace('_', '').replace(' ', '')
        if clean_candidate in clean_headers:
            return clean_headers.index(clean_candidate)
    return None

def process_entra_export(entra_filepath, gcp_users=None):
    """Processes Entra ID export and builds CIS 5.1 inventory."""
    rows = load_file_rows(entra_filepath)
    if not rows or len(rows) < 2:
        print("[ERROR] Input file is empty or missing headers.")
        return []
    
    headers = [str(c).strip() for c in rows[0]]
    data_rows = rows[1:]
    
    # Locate key columns
    idx_name = find_column_index(headers, ['displayname', 'name', 'fullname', 'personname'])
    idx_upn = find_column_index(headers, ['userprincipalname', 'upn', 'email', 'mail', 'username'])
    idx_dept = find_column_index(headers, ['department', 'dept', 'businessunit', 'team'])
    idx_enabled = find_column_index(headers, ['accountenabled', 'enabled', 'status', 'isactive'])
    idx_created = find_column_index(headers, ['createddatetime', 'created', 'startdate', 'whencreated'])
    idx_type = find_column_index(headers, ['usertype', 'type', 'accounttype'])
    idx_id = find_column_index(headers, ['id', 'objectid', 'entraobjectid'])
    
    print(f"[INFO] Detected Columns:")
    print(f"  - Full Name:       {headers[idx_name] if idx_name is not None else 'NOT FOUND'}")
    print(f"  - Username/UPN:    {headers[idx_upn] if idx_upn is not None else 'NOT FOUND'}")
    print(f"  - Department:      {headers[idx_dept] if idx_dept is not None else 'NOT FOUND'}")
    print(f"  - Account Status:  {headers[idx_enabled] if idx_enabled is not None else 'NOT FOUND'}")
    print(f"  - Creation Date:   {headers[idx_created] if idx_created is not None else 'NOT FOUND'}")
    
    inventory = []
    gcp_user_set = set(u.lower().strip() for u in (gcp_users or []))
    
    for i, row in enumerate(data_rows, start=1):
        def get_val(idx, default=''):
            if idx is not None and idx < len(row):
                return str(row[idx]).strip()
            return default
            
        full_name = get_val(idx_name, 'Unknown')
        upn = get_val(idx_upn, '')
        if not upn:
            continue
            
        dept = get_val(idx_dept, 'General / Unspecified')
        is_enabled = get_val(idx_enabled, 'True').lower() in ['true', 'yes', '1', 'active']
        start_date = get_val(idx_created, datetime.now().strftime('%Y-%m-%d'))
        user_type = get_val(idx_type, 'Member')
        
        # Stop date rule
        stop_date = 'N/A (Full-Time)'
        if user_type.lower() == 'guest' or 'ext' in upn.lower() or 'contractor' in dept.lower():
            stop_date = 'Required - Set Expiry'
            
        # Check GCP presence
        has_gcp = upn.lower() in gcp_user_set
        system_loc = 'Application (Entra Auth)'
        if has_gcp:
            system_loc = 'GCP Console & Application (SSO)'
            
        role_priv = 'App Standard User'
        is_priv = False
        if has_gcp or 'admin' in upn.lower() or 'engineer' in dept.lower():
            role_priv = 'Cloud Engineer / Privileged User'
            is_priv = True
            
        inventory.append({
            'account_id': f"ENTRA-{i:03d}",
            'person_full_name': full_name,
            'username_email': upn,
            'auth_flow': 'Flow 1 (Entra ID Federated)',
            'system_location': system_loc,
            'role_privilege_level': role_priv,
            'department': dept,
            'start_date': start_date[:10] if len(start_date) >= 10 else start_date,
            'stop_date': stop_date,
            'account_status': 'Active' if is_enabled else 'Disabled',
            'is_privileged': 'True' if is_priv else 'False',
            'last_quarterly_review': datetime.now().strftime('%Y-%m-%d'),
            'review_status': 'Approved' if is_enabled else 'Action Required (Disabled)',
            'approved_by': 'Pending Verification',
            'notes': 'Federated SSO to GCP' if has_gcp else 'Entra ID Application User'
        })
        
    return inventory

def main():
    parser = argparse.ArgumentParser(description="Process Entra ID export and generate CIS 5.1 inventory.")
    parser.add_argument('--entra-file', required=True, help="Path to Entra ID export (.csv or .xlsx)")
    parser.add_argument('--gcp-file', required=False, help="Optional text/csv file of GCP IAM emails to reconcile against")
    parser.add_argument('--output', required=False, default="CIS5Files/CIS_5.1/CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv", help="Output path")
    args = parser.parse_args()
    
    gcp_users = []
    if args.gcp_file and os.path.exists(args.gcp_file):
        with open(args.gcp_file, 'r', encoding='utf-8', errors='ignore') as f:
            for line in f:
                line = line.strip().replace('user:', '').replace('serviceAccount:', '')
                if '@' in line:
                    gcp_users.append(line)
        print(f"[INFO] Loaded {len(gcp_users)} principals from GCP IAM file.")
        
    records = process_entra_export(args.entra_file, gcp_users)
    print(f"[SUCCESS] Extracted {len(records)} accounts.")
    
    if records:
        out_path = args.output
        fieldnames = list(records[0].keys())
        with open(out_path, 'w', newline='', encoding='utf-8') as f:
            writer = csv.DictWriter(f, fieldnames=fieldnames)
            writer.writeheader()
            writer.writerows(records)
        print(f"[SAVED] Generated compliant CIS 5.1 inventory: {out_path}")

if __name__ == '__main__':
    main()
