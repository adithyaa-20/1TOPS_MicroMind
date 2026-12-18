#!/usr/bin/env python3
# Applies the UART RX fixes by text match (safe if line numbers moved). Writes obi_uart_rx.sv.bak first.
import re, shutil, sys
p = sys.argv[1] if len(sys.argv) > 1 else "obi_uart_rx.sv"
s = open(p).read(); shutil.copy(p, p + ".bak")

def sub(old, new, label):
    global s
    n = s.count(old)
    if n != 1:
        sys.exit(f"[{label}] expected exactly 1 match, found {n}; nothing written")
    s = s.replace(old, new); print(f"[{label}] done")

sub("reg_write_o.frame_err    = framing_err_q;", "reg_write_o.frame_err    = framing_err_d;", "FE non-FIFO")
sub("fifo_data_i     = {parity_err_q, framing_err_q, break_interrupt, rsr_q};",
    "fifo_data_i     = {parity_err_q, framing_err_d, break_interrupt, rsr_q};", "FE FIFO data")
sub("if (parity_err_q | framing_err_q | break_interrupt) begin",
    "if (parity_err_q | framing_err_d | break_interrupt) begin", "FE FIFO flag")

s, n = re.subn(r"(reg_write_o\.(?:overrun|par|frame|break)_valid\s*=\s*)1'b0;", r"\g<1>1'b1;", s)
if n != 4:
    sys.exit(f"[LSR clear] expected 4 matches, found {n}; nothing written")
print("[LSR clear] done (4 flags)")

sub("        reg_write_o.break_ind    = 1'b1;\n", "", "break_ind forced")
open(p, "w").write(s); print("written", p)
