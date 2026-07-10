class c_1702106_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1702106_6;
    c_1702106_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z000z1101z0zz0z0z111zx01xxxz1101xzxzzzzzxzzzzzzxxzxxzzzzxxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
