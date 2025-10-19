{
  environment.etc."alloy/akane.alloy".text = ''
        scrape "akane" {
          name = "akane"
          targets = [
            // LHM
    			  {"__address__" = "akane-w:8085"},
            // wmi-exporter
    			  {"__address__" = "akane-w:9183"},
    		  ]
        }
  '';
}
