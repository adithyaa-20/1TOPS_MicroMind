class c_1703856_6;
    bit[0:0] csr_imm_sel = 1'h0;
    bit[0:0] imm_sel = 1'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (csr_imm_sel == imm_sel);
    }
endclass

program p_1703856_6;
    c_1703856_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1100zzx1xz11xxz0xxzz0x1x1z0z1x0xxxzzxzxzzzxzxzxxzzxzxzxzzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
