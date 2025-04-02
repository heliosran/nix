{
  environment.etc."alloy/sayaka.alloy".text = ''
        scrape "sayaka" {
          name = "sayaka"
          targets = [
            // ohmgraphite
    			  {"__address__" = "sayaka-w:9182"},
            // wmi-exporter
    			  {"__address__" = "sayaka-w:9183"},
    		  ]
        }
  '';
}
