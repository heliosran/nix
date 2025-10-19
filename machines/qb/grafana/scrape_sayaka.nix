{
  environment.etc."alloy/sayaka.alloy".text = ''
        scrape "sayaka" {
          name = "sayaka"
          targets = [
            // LHM
    			  {"__address__" = "sayaka-w:8085"},
            // wmi-exporter
    			  {"__address__" = "sayaka-w:9183"},
    		  ]
        }
  '';
}
