// tiny: a web server that needs nothing but itself, for an image with nothing else in it.
package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
)

func main() {
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		host, _ := os.Hostname()
		fmt.Fprintf(w, "tiny on %s\n", host)
	})
	log.Println("tiny: listening on 8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
