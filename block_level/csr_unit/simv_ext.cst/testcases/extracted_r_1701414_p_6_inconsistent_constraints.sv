class c_1701414_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1701414_6;
    c_1701414_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01x1z00z0zzxzx01zz0010xxz1x1100zzxxzxxxxzzxzzzxxzxxzxzxzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
