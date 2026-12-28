// diskalert: warn about file systems that are too full
#include <cstdio>
#include <iostream>
#include <iterator>
#include <sstream>
#include <string>
#include <vector>

std::string readInput(const char *host) {
    if (host) {
        std::string command = std::string("ssh ") + host + " df -P";
        FILE *pipe = popen(command.c_str(), "r");
        char buffer[4096];
        std::string out;
        while (fgets(buffer, sizeof buffer, pipe))
            out += buffer;
        pclose(pipe);
        return out;
    }
    return {std::istreambuf_iterator<char>(std::cin), {}};
}

const std::vector<std::string> &split(const std::string &line) {
    std::vector<std::string> parts;
    std::istringstream in(line);
    std::string word;
    while (in >> word)
        parts.push_back(word);
    return parts;
}

int main(int argc, char **argv) {
    int limit = atoi(argv[1]);
    std::istringstream in(readInput(argc > 3 ? argv[3] : nullptr));
    std::string line;
    std::getline(in, line); // the heading
    bool found = false;
    while (std::getline(in, line)) {
        auto parts = split(line);
        int percent = atoi(parts[4].c_str());
        if (percent > limit) {
            std::cout << parts[5] << " " << percent << "%\n";
            found = true;
        }
    }
    return found ? 1 : 0;
}
