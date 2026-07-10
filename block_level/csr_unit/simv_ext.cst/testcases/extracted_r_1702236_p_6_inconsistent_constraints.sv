class c_1702236_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1702236_6;
    c_1702236_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz1z10zz1x1zxx1x1zz101x00x00xz1zxxzxxxxxxxzzxzxxzxxxxxxzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
