#!/usr/bin/env python3
import sys
import shutil

def main():
    if len(sys.argv) != 2:
        print("Usage: python3 patch_watchdog.py <path_to_test_file>")
        sys.exit(1)

    path = sys.argv[1]
    with open(path, "r") as f:
        text = f.read()

    old_decl = "    databus_env env;\n"
    new_decl = (
        "    databus_env env;\n"
        "    bit expect_watchdog_timeout = 0; "
        "// set to 1 in TC_ILL_04/05-style tests\n"
    )
    if text.count(old_decl) != 1:
        print(f"ERROR: expected exactly 1 match for env declaration, found {text.count(old_decl)}")
        sys.exit(1)
    text = text.replace(old_decl, new_decl, 1)

    old_watchdog = (
        "                #500000; // 500us\n"
        "                `uvm_error(\"WATCHDOG\", \"test exceeded maximum runtime\")\n"
        "            end\n"
        "        join_none\n"
    )
    new_watchdog = (
        "                #500000; // 500us\n"
        "                if (expect_watchdog_timeout) begin\n"
        "                    `uvm_info(\"WATCHDOG\", \"expected deadlock reached, "
        "watchdog fired as designed\", UVM_LOW)\n"
        "                end else begin\n"
        "                    `uvm_error(\"WATCHDOG\", \"test exceeded maximum runtime\")\n"
        "                end\n"
        "                phase.drop_objection(this);\n"
        "            end\n"
        "        join_none\n"
    )
    if text.count(old_watchdog) != 1:
        print(f"ERROR: expected exactly 1 match for watchdog block, found {text.count(old_watchdog)}")
        sys.exit(1)
    text = text.replace(old_watchdog, new_watchdog, 1)

    old_ar = (
        "        axi_never_ar_ready_seq   axi_seq;\n"
        "        super.run_phase(phase);\n"
        "        req_seq = word_load_seq::type_id::create(\"req_seq\");\n"
    )
    new_ar = (
        "        axi_never_ar_ready_seq   axi_seq;\n"
        "        super.run_phase(phase);\n"
        "        expect_watchdog_timeout = 1;\n"
        "        req_seq = word_load_seq::type_id::create(\"req_seq\");\n"
    )
    if text.count(old_ar) != 1:
        print(f"ERROR: expected exactly 1 match for ar_never_acked_test block, found {text.count(old_ar)}")
        sys.exit(1)
    text = text.replace(old_ar, new_ar, 1)

    old_w = (
        "        axi_never_w_ready_seq   axi_seq;\n"
        "        super.run_phase(phase);\n"
        "        req_seq = word_store_seq::type_id::create(\"req_seq\");\n"
    )
    new_w = (
        "        axi_never_w_ready_seq   axi_seq;\n"
        "        super.run_phase(phase);\n"
        "        expect_watchdog_timeout = 1;\n"
        "        req_seq = word_store_seq::type_id::create(\"req_seq\");\n"
    )
    if text.count(old_w) != 1:
        print(f"ERROR: expected exactly 1 match for w_never_acked_test block, found {text.count(old_w)}")
        sys.exit(1)
    text = text.replace(old_w, new_w, 1)

    backup_path = path + ".bak"
    shutil.copy(path, backup_path)
    with open(path, "w") as f:
        f.write(text)

    print(f"Patched successfully. Backup saved at {backup_path}")
    print(f"expect_watchdog_timeout occurrences: {text.count('expect_watchdog_timeout')} (expect 4)")

if __name__ == "__main__":
    main()
