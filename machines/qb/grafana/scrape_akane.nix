{
  environment.etc."alloy/akane.alloy".text = ''
        scrape "akane" {
          name = "akane"
          targets = [
            // ohmgraphite
    			  {"__address__" = "akane-w:9182"},
            // wmi-exporter
    			  {"__address__" = "akane-w:9183"},
    		  ]
        }
  '';
}
