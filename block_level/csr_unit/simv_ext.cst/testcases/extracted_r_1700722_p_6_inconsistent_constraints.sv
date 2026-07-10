class c_1700722_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1700722_6;
    c_1700722_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z00x1x10zx1xx1000z1xz0x0z10z100zzzxxxxxzxzxxxzxxzzxxzzxxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
