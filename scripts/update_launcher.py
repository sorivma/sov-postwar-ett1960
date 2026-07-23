"""
HoI4 Launcher Settings Helper
Reads, updates, and writes launcher-settings.json without destroying existing data.
"""
import json, sys, os, uuid

def main():
    userdir = sys.argv[1]
    mod_name = sys.argv[2]
    mod_registry_id = sys.argv[3]
    playset_name = sys.argv[4]
    
    settings_path = os.path.join(userdir, 'launcher-settings.json')
    
    # Read existing or create fresh
    if os.path.exists(settings_path):
        with open(settings_path, 'r', encoding='utf-8') as f:
            try:
                data = json.load(f)
            except json.JSONDecodeError:
                print("WARN: Corrupted JSON, backing up and creating new")
                bak = settings_path + '.bak'
                if os.path.exists(settings_path):
                    os.rename(settings_path, bak)
                data = {}
    else:
        data = {}
    
    # Ensure structure
    data.setdefault('mods', [])
    data.setdefault('playsets', [])
    
    # --- Update mod entry ---
    existing_mod = None
    for m in data['mods']:
        if m.get('gameRegistryId') == mod_registry_id:
            existing_mod = m
            break
    
    if existing_mod:
        existing_mod['enabled'] = True
        print(f"OK: Mod already registered, enabled")
    else:
        data['mods'].append({
            'displayName': mod_name,
            'enabled': True,
            'gameRegistryId': mod_registry_id,
            'steamId': None
        })
        print(f"OK: Mod added to launcher mods list")
    
    # --- Update playset ---
    target_playset = None
    for ps in data['playsets']:
        if ps.get('name') == playset_name:
            target_playset = ps
            break
    
    if target_playset:
        print(f"OK: Playset '{playset_name}' found")
    else:
        target_playset = {
            'id': str(uuid.uuid4()),
            'name': playset_name,
            'mods': []
        }
        data['playsets'].append(target_playset)
        print(f"OK: Playset '{playset_name}' created (id: {target_playset['id']})")
    
    # Add mod to playset (no duplicates)
    target_playset.setdefault('mods', [])
    if mod_registry_id not in target_playset['mods']:
        target_playset['mods'].append(mod_registry_id)
        print(f"OK: Mod added to playset '{playset_name}'")
    else:
        print(f"OK: Mod already in playset '{playset_name}'")
    
    # Set as active
    data['activePlaysetId'] = target_playset['id']
    print(f"OK: Playset '{playset_name}' set as active")
    
    # Write back
    with open(settings_path, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
    
    print(f"OK: launcher-settings.json saved ({len(data['mods'])} mods, {len(data['playsets'])} playsets)")

if __name__ == '__main__':
    main()
