module tabulator <COLS>;
import std;

struct Tabulator {
    List{String[COLS]} rows;
}

fn void Tabulator.init(&self, Allocator alloc) {
    self.rows.init(alloc);
}

fn void Tabulator.free(&self, Allocator alloc) {
    self.rows.free();
}

fn void Tabulator.push_row(&self, String[COLS] row) {
    self.rows.push(row);
}

fn String? Tabulator.to_string_alloc(&self, Allocator alloc, uint spacing) {
    uint[COLS] max_widths;

    foreach (row : self.rows) {
        for (uint col = 0; col < COLS; col++) {
            String item = row[col];
            max_widths[col] = math::max(max_widths[col], (uint)item.len);
        }
    }

    sz buf_size = (sz)array::@sum(max_widths, 0u) // width per column
        + (sz)spacing * (COLS - 1) // spacing
        + 1; // new-line

    buf_size *= (uint)self.rows.len(); // multiply for each row
    char[] buffer = alloc::new_array(alloc, char, buf_size);

    ByteWriter writer;
    writer.init_with_buffer(buffer);

    char[256] row_buf;
    ByteWriter row_writer;

    for (int i = 0; i < self.rows.len(); i++) {
        String[COLS] row = self.rows.get(i);
        row_writer.init_with_buffer(&row_buf);

        for (uint j = 0; j < COLS; j++) {
            String item = row[j];
            io::fprintf(&writer, "%-*s", max_widths[j], item)!!;

            if (j != COLS - 1) {
                io::fprintf(&writer, "%*c", spacing, ' ')!!;
            } else {
                writer.write_byte('\n')!!;
            }
        }

        writer.write(row_writer.array_view())!!;
    }

    return writer.str_view();
}
