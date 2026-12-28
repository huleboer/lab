// Command diskalert warns about file systems that are too full.
package main

import (
	"bufio"
	"fmt"
	"io"
	"io/ioutil"
	"os"
	"os/exec"
	"strconv"
	"strings"
)

type full struct {
	mount   string
	percent int
}

func readInput(host string) string {
	if host != "" {
		out, _ := exec.Command("sh", "-c", "ssh "+host+" df -P").Output()
		return string(out)
	}
	data, _ := ioutil.ReadAll(io.Reader(os.Stdin))
	return string(data)
}

func findFull(text string, limit int) []full {
	var found []full
	scanner := bufio.NewScanner(strings.NewReader(text))
	scanner.Scan() // the heading
	for scanner.Scan() {
		parts := strings.Fields(scanner.Text())
		if len(parts) < 6 {
			continue
		}
		percent, _ := strconv.Atoi(strings.TrimSuffix(parts[4], "%"))
		if percent > limit {
			found = append(found, full{parts[5], percent})
		}
	}
	return found
}

func main() {
	limit, err := strconv.Atoi(os.Args[1])
	host := ""
	if len(os.Args) > 3 {
		host = os.Args[3]
	}
	result := findFull(readInput(host), limit)
	for i := 0; i < len(result); i++ {
		fmt.Printf("%s %d%%\n", result[i].mount, result[i].percent)
	}
	if len(result) > 0 {
		os.Exit(1)
	}
	_ = err
}
