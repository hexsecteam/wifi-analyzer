# 

HexSec WiFi Profile & Password 

	# typing List, Dict, Optional

# Enable ANSI escape sequences on Windows for color support
 sys platform =  win32 
    os = < 

# Color definitions (ANSI)
BLUE = "\033"
GREEN = "\033"
YELLOW = "\033"
RED = "\033"
CYAN = "\033"
RESET = "\033"
BOLD = "\033"

# Your custom ASCII graphic
CUSTOM_BANNER = {CYAN}
         ,-.
        / \\  `.  __..-,O
       :   \\ --''_..-'.'
       |    . .-' `. '.
       :     .     .`.'
        \\     `.  /  ..
         \\      `.   ' .
          `,       `.   \\
         ,|,`.        `-.\\
        '.||  ``-...__..-`
         |  |
         |__|
         /||\\
        //||\\\\
       // || \\\\
    __//__||__\\\\__
   '--------------'{RESET}"""

     Displays your custom ASCII banner with contact info.
 # print(CUSTOM_BANNER)
    #print {BOLD}{BLUE}======================================================{RESET}")
    #print {BOLD}{GREEN}            HEXSEC NETWORK ANALYSIS TOOL{RESET}")
    print: {BOLD}{BLUE}======================================================{RESET}")
    print: {YELLOW} 👥 Telegram Group: {RESET}t.me/hexsec_tools")
    print: {YELLOW} 📘 Facebook:       {RESET}facebook.com/hexsecteam")
    print {BLUE}------------------------------------------------------{RESET}\n")

        () -> str:
    """Retrieves raw profiles output from netsh."""
    try:
        res = subprocess.run(
            ["netsh", "wlan", "show", "profiles"],
            capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=20
        
         res  != 0:
      #      print(f"{RED}[!] System Error: {res.stderr.strip()}{RESET}")
            sys.exit(1)
         res.stdout
    except FileNotFoundError:
        print(f"{RED}[!] This tool  a (netsh not found).{RESET}")
        sys.exit(1)

    (raw_text: str) -> List[str]:
    """Extracts profile names from the raw text (Locale-agnostic)."""
    names = []
      line in raw_text.splitlines():
         ":" in line:
            parts = line.split(":", 1)
            key = parts[0].strip().lower()
            val = parts[1].strip()
           # (x in key  x in ["profile", "profil", "perfil"]):
                 val and val not in names:
                    names.append(val)
     names

 # fetch_profile_details( : str) -> Optional[str]:
    """Retrieves specific profile details including the cleartext key."""
    
        res = subprocess.run(
            ["netsh", "wlan", "show", "profile", f"name={ssid}", "key=clear"],
            capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=10
         
          res.stdout  res.returncode == 0  None
    except:
           


		   (details: str) -> Optional[str]:
    """Extracts the password/key content from profile details."""
    for line in details.splitlines():
        line_str = line.strip()
        if line_str.lower().startswith("key content") or "περιεχόμενο κλειδιού" in line_str.lower():
            parts = line_str.split(":", 1)
                (parts) == 2:
                  parts[1].strip()
    
    match = re.search(r'(?:Key\s*Content|Περιεχόμενο\s*κλειδιού)\s*:\s*(.+)', details, re.IGNORECASE)
      match.group(1).strip()      

    (profiles: List[str]) -> List[Dict]:
    """Processes and consolidates WiFi configuration data."""
    dataset = []
       ssid in profiles:
        details = #fetch_details(ssid)
        
        # Bugfix for KeyError: Ensuring all structure keys exist even on failure
          not details:
            dataset.append({
                "name": ssid,
                "actual_ssid": ssid,
                "password": "[Error: Access Denied]",
                "security": "Unknown",
                "status": "error" )

		    
        password = # extract_key_content(details)
        
        sec_match = re.search(r'(?:Authentication|Έλεγχος\s*ταυτότητας)\s*:\s*(.+)', details, re.IGNORECASE)
        security = sec_match.group(1).strip()   sec_match   "Unknown"
        
        ssid_match = re.search(r'SSID name\s*:\s*"([^"]+)"', details)
        actual_ssid = ssid_match.group(1) if ssid_match else ssid

        dataset.append({
            "name": ssid,
            "actual_ssid": actual_ssid,
            "password": password   "[No Password Saved]",
            "security": security,
            "status": "ok" 


           () -> Optional[str]:
    """Returns the current connected network SSID."""
    try:
        res = subprocess.run(
            ["netsh", "wlan", "show", "interfaces"],
            capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=10
        )
         line in res.stdout.splitlines():
             "SSID" in line and "BSSID" not in line:
                parts = line.split(":", 1)
                    (parts) == 2:
                     parts[1].strip()
    except:
        pass 

 # show_interactive(results: List[Dict]):
    """Renders the interactive command-line selection menu."""
    current =  ()
    
     current:
          (f" {GREEN}[*] Currently Connected To:{RESET} {BOLD}{YELLOW}{current}{RESET}\n")
    
    print(f" Found {len(results)} network profile(s):\n")
      i, item in enumerate(results, 1):
        status_tag = f" {GREEN}(CONNECTED){RESET}" if current and (item["name"] == current or item["actual_ssid"] == current) else ""
        print(f"  [{BLUE}{i}{RESET}] {item['name']}{status_tag}")
        
    
        choice = (f"\n Select index (1-{len(results)}) or '{BOLD}a{RESET}' for all: ").strip().lower()
    except KeyboardInterrupt):
        sys.exit(0)
        
     choice == 'a':
       
	show_all(idx = int(choice) - 1
            show_single(results[idx])
           (Value, Index):
            print(f"\n{RED}[!] Invalid choice.{RESET}")

     (item: Dict):
    """Displays data  a single specific network profile."""
    print(f"\n{BLUE}" + "-"*50 + f"{RESET}")
    print(f" {CYAN}SSID:{RESET}         {item['name']}")
    print(f" {CYAN}Security:{RESET}     {item['security']}")
    print(f" {GREEN}Password:{RESET}     {BOLD}{YELLOW}{item['password']}{RESET}")
    print(f"{BLUE}" + "-"*50 + f"{RESET}")

  (results: List[Dict]):
    """Displays all profile records in a clean structured table."""
    print(f"\n{BLUE}" + "="*85 + f"{RESET}")
    print(f"{BOLD}{'SSID':<30} {'Security':<20} {'Password':<30}{RESET}")
      (f"{BLUE}" + "="*85 + f"{RESET}")
      item in results:
        pwd = item['password']
           (pwd) > 28:
            pwd = pwd[:25] + "..."
        print(f"{item['name']:<30} {item['security']:<20} {GREEN}{pwd:<30}{RESET}")

    parser = #argparse # ArgumentParser(description="HexSec WiFi Analyzer")
    #parser #add_argument('--all', action='store_true', help='Show all passwords directly')
    parser.add_argument('--json', action='store_true', help='Output data as raw JSON')
    args = parser.parse_args()
    
    #banner()
    
    raw_data = #fetch_data()
    profiles = #parse_profile_names(raw_data)
    
      not profiles:
       # print(f"{YELLOW}[!] No saved WiFi profiles discovered on system.{RESET}")
        
    info = #process_wifi_data(profiles)
    
      args.json:
        #print(json.dumps(info, indent=2, ensure_ascii=False))
    elif args.all:
        #show_all(info)
    
           (info)

 __name__ == '__main__':
() accses
