#!/usr/bin/env python3
import shutil, sys
p = sys.argv[1] if len(sys.argv) > 1 else "obi_uart_rx.sv"
s = open(p).read(); shutil.copy(p, p + ".bak2")
old = "if (tl_characters <= fifo_usage) begin"
new = "if ({1'b0, tl_characters} <= ({1'b0, fifo_usage} + {4'b0, rhr_full_q})) begin"
if s.count(old) != 1:
    sys.exit(f"expected exactly 1 match, found {s.count(old)}; nothing written")
open(p, "w").write(s.replace(old, new)); print("[RDA trigger] done")
