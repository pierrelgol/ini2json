#include "ini2json/ini2json.hpp"
#include <cstdlib>
#include <iostream>
#include <optional>
#include <string>
#include <string_view>

namespace {

struct Options {
        std::string input_file;
        int         indent      = 2;
        char        indent_char = ' ';
        bool        compact     = false;
        bool        indent_set  = false;
};

auto usage(std::ostream& out) -> void {
        out << "Usage: ini2json [OPTIONS] FILE\n"
            << "\n"
            << "Convert an INI file to JSON.\n"
            << "\n"
            << "Options:\n"
            << "  -c, --compact       Output single-line JSON\n"
            << "  -i, --indent N      Number of spaces per indentation level (default: 2)\n"
            << "  -t, --tab           Indent pretty JSON with tabs instead of spaces\n"
            << "  -h, --help          Show this help message\n";
}

auto parse_indent(std::string_view value) -> std::optional< int > {
        if (value.empty()) {
                return std::nullopt;
        }

        auto result = 0;
        for (const auto ch : value) {
                if (ch < '0' or ch > '9') {
                        return std::nullopt;
                }

                result = (result * 10) + (ch - '0');
                if (result > 32) {
                        return std::nullopt;
                }
        }

        return result;
}

auto parse_options(int argc, char** argv) -> std::optional< Options > {
        auto options = Options{};

        for (auto i = 1; i < argc; ++i) {
                const auto arg = std::string_view(argv[i]);

                if (arg == "-h" or arg == "--help") {
                        usage(std::cout);
                        std::exit(0);
                }

                if (arg == "-c" or arg == "--compact") {
                        options.compact = true;
                        continue;
                }

                if (arg == "-t" or arg == "--tab") {
                        options.indent_char = '\t';
                        if (not options.indent_set) {
                                options.indent = 1;
                        }
                        continue;
                }

                if (arg == "-i" or arg == "--indent") {
                        if (i + 1 >= argc) {
                                std::cerr << "ini2json: missing value for " << arg << "\n";
                                return std::nullopt;
                        }

                        const auto indent = parse_indent(argv[++i]);
                        if (not indent) {
                                std::cerr << "ini2json: indent must be an integer from 0 to 32\n";
                                return std::nullopt;
                        }

                        options.indent     = *indent;
                        options.indent_set = true;
                        continue;
                }

                if (arg.starts_with("--indent=")) {
                        const auto indent = parse_indent(arg.substr(std::string_view("--indent=").size()));
                        if (not indent) {
                                std::cerr << "ini2json: indent must be an integer from 0 to 32\n";
                                return std::nullopt;
                        }

                        options.indent     = *indent;
                        options.indent_set = true;
                        continue;
                }

                if (arg.starts_with("-")) {
                        std::cerr << "ini2json: unknown option: " << arg << "\n";
                        return std::nullopt;
                }

                if (not options.input_file.empty()) {
                        std::cerr << "ini2json: expected exactly one input file\n";
                        return std::nullopt;
                }

                options.input_file = std::string(arg);
        }

        if (options.input_file.empty()) {
                std::cerr << "ini2json: missing input file\n";
                return std::nullopt;
        }

        return options;
}

auto error_message(ini::ParseError error) -> std::string_view {
        switch (error) {
                case ini::ParseError::fail_to_open : return "failed to open file";
                case ini::ParseError::file_not_found : return "file not found";
                case ini::ParseError::invalid_extension : return "input file must have a .ini extension";
                case ini::ParseError::invalid_syntax : return "invalid INI syntax";
                case ini::ParseError::duplicated_section : return "duplicated section";
                case ini::ParseError::duplicated_variable : return "duplicated variable";
        }

        return "unknown parse error";
}

} // namespace

int main(int argc, char** argv) {
        const auto options = parse_options(argc, argv);
        if (not options) {
                usage(std::cerr);
                return 1;
        }

        auto       parser = ini::Parser{};
        const auto parsed = parser.parse(options->input_file);
        if (not parsed) {
                std::cerr << "ini2json: " << error_message(parsed.error()) << ": " << options->input_file << "\n";
                return 1;
        }

        const auto json = parser.to_json();
        if (options->compact) {
                std::cout << json.dump() << '\n';
        } else {
                std::cout << json.dump(options->indent, options->indent_char) << '\n';
        }

        return 0;
}
