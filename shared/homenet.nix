{
  # allow SSDP on home network
  networking.firewall.extraInputRules = ''
    		udp sport 1900 accept;
    	'';
}
