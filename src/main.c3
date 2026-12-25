module ascii;
import std;
import tabulator;

const int COLS = 4;

fn void main(String[] args)
{
    mem::@pool_init(mem, 128 * 1024) {
        Allocator alloc = tmem;
        bool is_tracker = false;
        TrackingAllocator tracker;

        if (array::contains(args, "-m") || array::contains(args, "--mem-profiler")) {
            tracker.init(tmem);
            alloc = &tracker;
            is_tracker = true;
        }

        Tabulator {COLS} t;
        t.init(alloc);
        t.push_row({ "Description", "Char", "B10", "B16" });

        if (array::contains(args, "-a") || array::contains(args, "--all")) {
            tabulate_all(alloc, &t);
        } else {
            tabulate_printable(alloc, &t);
        }

        // Could've should've used streamed printing but it is what it is.
        String out = t.to_string_alloc(alloc, 4)!!;
        io::printf("%s", out);

        if (is_tracker) {
            io::eprintfn("\nAllocated %d bytes across %d allocations.", tracker.total_allocated(), tracker.total_allocation_count());
            tracker.free();
        }
    };
}

fn void tabulate_all(Allocator alloc, Tabulator{COLS}* t) {
    for (char item = 0; item < 128; item++) {
        char? char_repr = get_char_repr(item);
        String char_repr_str;
        if (catch err = char_repr) {
            char_repr_str = "<NP>";
        } else {
            char_repr_str = string::format(alloc, "%c", (char)item);
        }

        t.push_row({
            get_char_desc(item),
            char_repr_str,
            string::format(alloc, "%d", item),
            string::format(alloc, "0x%x", item),
        });
    }
}

fn void tabulate_printable(Allocator alloc, Tabulator{COLS}* t) {
    for (char item = 32; item < 128; item++) {
        char? char_repr = get_char_repr(item);
        String char_repr_str;
        if (catch err = char_repr) {
            char_repr_str = "<NP>";
        } else {
            char_repr_str = string::format(alloc, "%c", (char)item);
        }

        t.push_row({
            get_char_desc(item),
            char_repr_str,
            string::format(alloc, "%d", item),
            string::format(alloc, "0x%x", item),
        });
    }
}

faultdef NOT_PRINTABLE;
fn char? get_char_repr(char c) {
    // 127, which is not included here is techincally printable, but not visible.
    // Unlike space (32), it also removes text, so it would f up the layout.
    if (c > 31 && c < 127) {
        return c;
    }

    return NOT_PRINTABLE~;
}

fn String get_char_desc(char c) {
    switch (c) {
        case 0: return "Null";
        case 1: return "Start of heading";
        case 2: return "Start of text";
        case 3: return "End of text";
        case 4: return "End of transmission";
        case 5: return "Enquiry";
        case 6: return "Acknowledge";
        case 7: return "Bell";
        case 8: return "Backspace";
        case 9: return "Horizontal tab";
        case 10: return "Line feed";
        case 11: return "Vertical tab";
        case 12: return "Form feed";
        case 13: return "Carriage return";
        case 14: return "Shift out";
        case 15: return "Shift in";
        case 16: return "Data link escape";
        case 17: return "Device control one";
        case 18: return "Device control two";
        case 19: return "Device control three";
        case 20: return "Device control four";
        case 21: return "Negative acknowledge";
        case 22: return "Synchronous idle";
        case 23: return "End of transmission block";
        case 24: return "Cancel";
        case 25: return "End of medium";
        case 26: return "Substitute";
        case 27: return "Escape";
        case 28: return "File separator";
        case 29: return "Group separator";
        case 30: return "Record separator";
        case 31: return "Unit separator";
        case 32: return "Space";
        case 33: return "Exclamation mark";
        case 34: return "Double quotation mark";
        case 35: return "Number sign";
        case 36: return "Dollar sign";
        case 37: return "Percent sign";
        case 38: return "Ampersand";
        case 39: return "Apostrophe";
        case 40: return "Open parenthesis";
        case 41: return "Close parenthesis";
        case 42: return "Asterisk";
        case 43: return "Plus sign";
        case 44: return "Comma";
        case 45: return "Hyphen-minus";
        case 46: return "Period";
        case 47: return "Forward slash";
        case 48: return "Digit zero";
        case 49: return "Digit one";
        case 50: return "Digit two";
        case 51: return "Digit three";
        case 52: return "Digit four";
        case 53: return "Digit five";
        case 54: return "Digit six";
        case 55: return "Digit seven";
        case 56: return "Digit eight";
        case 57: return "Digit nine";
        case 58: return "Colon";
        case 59: return "Semicolon";
        case 60: return "Less-than sign";
        case 61: return "Equals sign";
        case 62: return "Greater-than sign";
        case 63: return "Question mark";
        case 64: return "At sign";
        case 65: return "Uppercase latin character A";
        case 66: return "Uppercase latin character B";
        case 67: return "Uppercase latin character C";
        case 68: return "Uppercase latin character D";
        case 69: return "Uppercase latin character E";
        case 70: return "Uppercase latin character F";
        case 71: return "Uppercase latin character G";
        case 72: return "Uppercase latin character H";
        case 73: return "Uppercase latin character I";
        case 74: return "Uppercase latin character J";
        case 75: return "Uppercase latin character K";
        case 76: return "Uppercase latin character L";
        case 77: return "Uppercase latin character M";
        case 78: return "Uppercase latin character N";
        case 79: return "Uppercase latin character O";
        case 80: return "Uppercase latin character P";
        case 81: return "Uppercase latin character Q";
        case 82: return "Uppercase latin character R";
        case 83: return "Uppercase latin character S";
        case 84: return "Uppercase latin character T";
        case 85: return "Uppercase latin character U";
        case 86: return "Uppercase latin character V";
        case 87: return "Uppercase latin character W";
        case 88: return "Uppercase latin character X";
        case 89: return "Uppercase latin character Y";
        case 90: return "Uppercase latin character Z";
        case 91: return "Open square bracket";
        case 92: return "Backslash";
        case 93: return "Close square bracket";
        case 94: return "Caret";
        case 95: return "Underscore";
        case 96: return "Backtick";
        case 97: return "Lowercase latin character a";
        case 98: return "Lowercase latin character b";
        case 99: return "Lowercase latin character c";
        case 100: return "Lowercase latin character d";
        case 101: return "Lowercase latin character e";
        case 102: return "Lowercase latin character f";
        case 103: return "Lowercase latin character g";
        case 104: return "Lowercase latin character h";
        case 105: return "Lowercase latin character i";
        case 106: return "Lowercase latin character j";
        case 107: return "Lowercase latin character k";
        case 108: return "Lowercase latin character l";
        case 109: return "Lowercase latin character m";
        case 110: return "Lowercase latin character n";
        case 111: return "Lowercase latin character o";
        case 112: return "Lowercase latin character p";
        case 113: return "Lowercase latin character q";
        case 114: return "Lowercase latin character r";
        case 115: return "Lowercase latin character s";
        case 116: return "Lowercase latin character t";
        case 117: return "Lowercase latin character u";
        case 118: return "Lowercase latin character v";
        case 119: return "Lowercase latin character w";
        case 120: return "Lowercase latin character x";
        case 121: return "Lowercase latin character y";
        case 122: return "Lowercase latin character z";
        case 123: return "Open curly brace";
        case 124: return "Vertical bar";
        case 125: return "Close curly brace";
        case 126: return "Tilde";
        case 127: return "Delete";
        default: return "<Unknown>";
    }
}
